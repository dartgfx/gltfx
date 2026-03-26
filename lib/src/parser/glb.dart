import 'dart:convert';
import 'dart:typed_data';

import '../model/buffer.dart';
import '../model/document.dart';
import '../types/extensions.dart';
import 'json_parser.dart';

/// GLB binary container parser.
///
/// **In-memory** (sync, one-shot):
/// ```dart
/// final doc = Glb.parse(bytes);
/// final header = Glb.parseHeader(bytes); // metadata only
/// ```
///
/// **Streaming** (async, lazy reads):
/// ```dart
/// final glb = Glb.open((offset, length) => file.read(offset, length));
/// final header = await glb.header();
/// final data = await glb.readBufferView(header.bufferViews[idx]);
/// final doc = await glb.document();
/// ```
final class Glb {
  /// From a source — reads on demand.
  Glb.open(
    Future<Uint8List> Function(int offset, int length) read, {
    List<GltfExt> extensions = const [],
  })  : _read = read,
        _extensions = extensions;

  static const _glbMagic = 0x46546C67; // 'glTF'
  static const _jsonChunkType = 0x4E4F534A; // 'JSON'
  static const _binChunkType = 0x004E4942; // 'BIN\0'

  final Future<Uint8List> Function(int offset, int length) _read;
  final List<GltfExt> _extensions;

  // Chunk layout (discovered lazily).
  var _jsonOffset = 0;
  var _jsonLength = 0;
  var _binOffset = 0;
  var _binLength = 0;
  var _layoutParsed = false;

  // Cached results.
  GlbHeader? _cachedHeader;
  Map<String, dynamic>? _cachedJson;

  // ---------------------------------------------------------------------------
  // Static (sync, in-memory)
  // ---------------------------------------------------------------------------

  /// Parses a GLB from bytes into a fully resolved [GltfDocument].
  static GltfDocument parse(
    Uint8List bytes, {
    List<GltfExt> extensions = const [],
  }) {
    final layout = _ChunkLayout.from(bytes);
    final json = _parseJsonMap(bytes, layout);
    final header = JsonParser(extensions).parse(json);
    return _resolve(header, bytes, layout);
  }

  /// Parses only the JSON structure from a GLB — no binary data.
  static GlbHeader parseHeader(
    Uint8List bytes, {
    List<GltfExt> extensions = const [],
  }) {
    final layout = _ChunkLayout.from(bytes);
    final json = _parseJsonMap(bytes, layout);
    return JsonParser(extensions).parse(json);
  }

  // ---------------------------------------------------------------------------
  // Instance (async, streaming)
  // ---------------------------------------------------------------------------

  /// Metadata — JSON structure only, no binary data.
  Future<GlbHeader> header() async {
    if (_cachedHeader != null) return _cachedHeader!;

    final json = await _readJson();
    final header = JsonParser(_extensions).parse(json);
    _cachedHeader = header;
    return header;
  }

  /// Read specific buffer view bytes from the BIN chunk.
  ///
  /// The buffer view must reference buffer 0 (the embedded GLB buffer).
  Future<Uint8List> readBufferView(GltfBufferView view) async {
    if (view.buffer.value != 0) {
      throw ArgumentError(
        'readBufferView only supports the embedded GLB buffer (index 0), '
        'got buffer ${view.buffer}',
      );
    }

    await _ensureLayout();

    if (_binLength == 0) {
      throw StateError('GLB has no BIN chunk');
    }

    return _read(_binOffset + view.byteOffset, view.byteLength);
  }

  /// Full parse — JSON + all buffer and image data resolved from the
  /// embedded BIN chunk. GLB is self-contained.
  Future<GltfDocument> document() async {
    final hdr = await header();

    final bufferData = <Uint8List>[];
    for (var i = 0; i < hdr.buffers.length; i++) {
      if (i == 0 && _binLength > 0) {
        bufferData.add(await _read(_binOffset, _binLength));
      } else {
        bufferData.add(Uint8List(0));
      }
    }

    final imageData = <Uint8List?>[];
    for (final image in hdr.images.items) {
      if (image.bufferView case final viewIdx?) {
        final view = hdr.bufferViews[viewIdx];
        final buf = bufferData[view.buffer.value];
        imageData.add(
          Uint8List.view(
            buf.buffer,
            buf.offsetInBytes + view.byteOffset,
            view.byteLength,
          ),
        );
      } else {
        imageData.add(null);
      }
    }

    return GltfDocument.fromHeader(
      hdr,
      bufferData: IndexedList(bufferData),
      imageData: IndexedList(imageData),
    );
  }

  // ---------------------------------------------------------------------------
  // Internal (async helpers)
  // ---------------------------------------------------------------------------

  Future<void> _ensureLayout() async {
    if (_layoutParsed) return;

    final headerBytes = await _read(0, 12);
    _validateHeader(headerBytes);

    final totalLength =
        ByteData.view(headerBytes.buffer, headerBytes.offsetInBytes)
            .getUint32(8, Endian.little);

    var offset = 12;
    while (offset + 8 <= totalLength) {
      final chunkHeader = await _read(offset, 8);
      final chunkData =
          ByteData.view(chunkHeader.buffer, chunkHeader.offsetInBytes);
      final chunkLength = chunkData.getUint32(0, Endian.little);
      final chunkType = chunkData.getUint32(4, Endian.little);

      switch (chunkType) {
        case _jsonChunkType:
          _jsonOffset = offset + 8;
          _jsonLength = chunkLength;
        case _binChunkType:
          _binOffset = offset + 8;
          _binLength = chunkLength;
      }

      offset += 8 + chunkLength;
    }

    if (_jsonLength == 0) {
      throw const FormatException('GLB missing JSON chunk');
    }

    _layoutParsed = true;
  }

  Future<Map<String, dynamic>> _readJson() async {
    if (_cachedJson != null) return _cachedJson!;

    await _ensureLayout();

    final jsonBytes = await _read(_jsonOffset, _jsonLength);
    final jsonStr = utf8.decode(jsonBytes);
    _cachedJson = jsonDecode(jsonStr) as Map<String, dynamic>;
    return _cachedJson!;
  }

  // ---------------------------------------------------------------------------
  // Shared helpers
  // ---------------------------------------------------------------------------

  static void _validateHeader(Uint8List bytes) {
    if (bytes.length < 12) {
      throw const FormatException('GLB file too small for header');
    }

    final data = ByteData.view(bytes.buffer, bytes.offsetInBytes);
    final magic = data.getUint32(0, Endian.little);
    if (magic != _glbMagic) {
      throw FormatException(
        'Invalid GLB magic: 0x${magic.toRadixString(16)}',
      );
    }

    final version = data.getUint32(4, Endian.little);
    if (version != 2) {
      throw FormatException('Unsupported GLB version: $version');
    }
  }

  static Map<String, dynamic> _parseJsonMap(
    Uint8List bytes,
    _ChunkLayout layout,
  ) {
    final jsonBytes = Uint8List.view(
      bytes.buffer,
      bytes.offsetInBytes + layout.jsonOffset,
      layout.jsonLength,
    );
    return jsonDecode(utf8.decode(jsonBytes)) as Map<String, dynamic>;
  }

  static GltfDocument _resolve(
    GlbHeader header,
    Uint8List bytes,
    _ChunkLayout layout,
  ) {
    final bufferData = <Uint8List>[];
    for (var i = 0; i < header.buffers.length; i++) {
      if (i == 0 && layout.binLength > 0) {
        bufferData.add(
          Uint8List.view(
            bytes.buffer,
            bytes.offsetInBytes + layout.binOffset,
            layout.binLength,
          ),
        );
      } else {
        bufferData.add(Uint8List(0));
      }
    }

    final imageData = <Uint8List?>[];
    for (final image in header.images.items) {
      if (image.bufferView case final viewIdx?) {
        final view = header.bufferViews[viewIdx];
        final buf = bufferData[view.buffer.value];
        imageData.add(
          Uint8List.view(
            buf.buffer,
            buf.offsetInBytes + view.byteOffset,
            view.byteLength,
          ),
        );
      } else {
        imageData.add(null);
      }
    }

    return GltfDocument.fromHeader(
      header,
      bufferData: IndexedList(bufferData),
      imageData: IndexedList(imageData),
    );
  }
}

/// Parsed chunk offsets within a GLB byte buffer.
final class _ChunkLayout {
  _ChunkLayout({
    required this.jsonOffset,
    required this.jsonLength,
    required this.binOffset,
    required this.binLength,
  });

  factory _ChunkLayout.from(Uint8List bytes) {
    Glb._validateHeader(bytes);

    final data = ByteData.view(bytes.buffer, bytes.offsetInBytes);
    final totalLength = data.getUint32(8, Endian.little);

    if (bytes.length < totalLength) {
      throw FormatException(
        'GLB file truncated: expected $totalLength bytes, got ${bytes.length}',
      );
    }

    var jsonOffset = 0;
    var jsonLength = 0;
    var binOffset = 0;
    var binLength = 0;

    var offset = 12;
    while (offset + 8 <= totalLength) {
      final chunkLength = data.getUint32(offset, Endian.little);
      final chunkType = data.getUint32(offset + 4, Endian.little);

      if (offset + 8 + chunkLength > totalLength) {
        throw FormatException(
          'Chunk extends beyond file: $chunkLength bytes at offset $offset',
        );
      }

      switch (chunkType) {
        case Glb._jsonChunkType:
          if (jsonLength != 0) {
            throw const FormatException('Multiple JSON chunks');
          }
          jsonOffset = offset + 8;
          jsonLength = chunkLength;
        case Glb._binChunkType:
          if (binLength != 0) {
            throw const FormatException('Multiple BIN chunks');
          }
          binOffset = offset + 8;
          binLength = chunkLength;
      }

      offset += 8 + chunkLength;
    }

    if (jsonLength == 0) {
      throw const FormatException('GLB missing JSON chunk');
    }

    return _ChunkLayout(
      jsonOffset: jsonOffset,
      jsonLength: jsonLength,
      binOffset: binOffset,
      binLength: binLength,
    );
  }

  final int jsonOffset;
  final int jsonLength;
  final int binOffset;
  final int binLength;
}

import 'dart:convert';
import 'dart:typed_data';

import '../model/document.dart';
import '../types/extensions.dart';
import 'json_parser.dart';

/// glTF JSON format parser.
///
/// **Header only** (sync, no resource loading):
/// ```dart
/// final header = Gltf.parseHeader(jsonString);
/// ```
///
/// **Full parse** (async, resolves external resources):
/// ```dart
/// final doc = await Gltf.parse(jsonString, loader: (uri) => readFile(uri));
/// ```
final class Gltf {
  Gltf._();

  /// Parses only the JSON structure — no resource loading.
  static GlbHeader parseHeader(
    String json, {
    List<GltfExt> extensions = const [],
  }) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return JsonParser(extensions).parse(map);
  }

  /// Parses glTF JSON and resolves all external buffers and images
  /// via [loader]. Data URIs are handled internally.
  static Future<GltfDocument> parse(
    String json, {
    required Future<Uint8List> Function(String uri) loader,
    List<GltfExt> extensions = const [],
  }) async {
    final map = jsonDecode(json) as Map<String, dynamic>;
    final header = JsonParser(extensions).parse(map);

    final bufferData = <Uint8List>[];
    for (final buffer in header.buffers.items) {
      if (buffer.uri != null) {
        bufferData.add(
          buffer.uri!.startsWith('data:')
              ? _decodeDataUri(buffer.uri!)
              : await loader(buffer.uri!),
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
      } else if (image.uri != null) {
        imageData.add(
          image.uri!.startsWith('data:')
              ? _decodeDataUri(image.uri!)
              : await loader(image.uri!),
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

Uint8List _decodeDataUri(String uri) {
  final commaIndex = uri.indexOf(',');
  if (commaIndex == -1) {
    throw FormatException('Invalid data URI: $uri');
  }

  final header = uri.substring(0, commaIndex);
  final data = uri.substring(commaIndex + 1);

  if (header.contains(';base64')) {
    return base64Decode(data);
  } else {
    return Uint8List.fromList(Uri.decodeComponent(data).codeUnits);
  }
}

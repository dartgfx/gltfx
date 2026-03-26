import '../types/extensions.dart';
import '../types/indices.dart';

/// Buffer metadata — byte length and optional URI.
///
/// Does not hold loaded data. Resolved buffer bytes live on
/// `GltfDocument.bufferData`.
final class GltfBuffer {
  const GltfBuffer({
    required this.byteLength,
    this.uri,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Total byte length of the buffer.
  final int byteLength;

  /// URI to external buffer data (null for embedded GLB buffer).
  final String? uri;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfBuffer(byteLength: $byteLength, uri: $uri)';
}

/// A view into a buffer representing a contiguous segment of data.
///
/// Buffer views define a slice of a buffer and optionally specify
/// how to interpret the data for GPU usage (vertex or index buffer).
final class GltfBufferView {
  const GltfBufferView({
    required this.buffer,
    required this.byteLength,
    this.byteOffset = 0,
    this.byteStride,
    this.target,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Index of the buffer this view references.
  final BufferIdx buffer;

  /// Length of this view in bytes.
  final int byteLength;

  /// Byte offset into the buffer.
  final int byteOffset;

  /// Stride in bytes between vertex attributes (for interleaved data).
  final int? byteStride;

  /// GPU buffer target hint (34962 = ARRAY_BUFFER, 34963 = ELEMENT_ARRAY_BUFFER).
  final int? target;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  /// Whether this is a vertex buffer (ARRAY_BUFFER).
  bool get isVertexBuffer => target == 34962;

  /// Whether this is an index buffer (ELEMENT_ARRAY_BUFFER).
  bool get isIndexBuffer => target == 34963;

  @override
  String toString() =>
      'GltfBufferView(buffer: $buffer, offset: $byteOffset, length: $byteLength)';
}

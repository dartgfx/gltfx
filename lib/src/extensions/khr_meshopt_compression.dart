import '../types/extensions.dart';
import '../types/indices.dart';

/// Parsed data for the KHR_meshopt_compression glTF extension.
///
/// On buffer views, provides meshoptimizer-compressed data with
/// mode-specific encoding. The consumer must supply a meshopt
/// decoder to decompress before use.
///
/// See [glTF spec: KHR_meshopt_compression](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_meshopt_compression).
class KhrMeshoptCompression {
  const KhrMeshoptCompression({
    required this.buffer,
    required this.byteLength,
    required this.byteStride,
    required this.count,
    required this.mode,
    this.byteOffset = 0,
    this.filter = 'NONE',
  });

  factory KhrMeshoptCompression.fromJson(Map<String, dynamic> json) {
    return KhrMeshoptCompression(
      buffer: BufferIdx(json['buffer'] as int),
      byteOffset: (json['byteOffset'] as int?) ?? 0,
      byteLength: json['byteLength'] as int,
      byteStride: json['byteStride'] as int,
      count: json['count'] as int,
      mode: json['mode'] as String,
      filter: (json['filter'] as String?) ?? 'NONE',
    );
  }

  final BufferIdx buffer;
  final int byteOffset;
  final int byteLength;
  final int byteStride;
  final int count;

  /// Encoding mode: "ATTRIBUTES", "TRIANGLES", or "INDICES".
  final String mode;

  /// Post-decode filter: "NONE", "OCTAHEDRAL", "QUATERNION", "EXPONENTIAL", or "COLOR".
  final String filter;
}

const khrMeshoptCompression = GltfExt<KhrMeshoptCompression>(
  'KHR_meshopt_compression',
  KhrMeshoptCompression.fromJson,
);

import '../types/extensions.dart';
import '../types/indices.dart';

/// Parsed data for the KHR_draco_mesh_compression glTF extension.
///
/// On mesh primitives, provides a Draco-compressed buffer view and
/// attribute-to-Draco-ID mapping. The consumer must supply a Draco
/// decoder to decompress the geometry.
///
/// See [glTF spec: KHR_draco_mesh_compression](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_draco_mesh_compression).
class KhrDracoMeshCompression {
  const KhrDracoMeshCompression({
    required this.bufferView,
    required this.attributes,
  });

  factory KhrDracoMeshCompression.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] as Map<String, dynamic>;
    return KhrDracoMeshCompression(
      bufferView: BufferViewIdx(json['bufferView'] as int),
      attributes: attrs.map((k, v) => MapEntry(k, v as int)),
    );
  }

  /// Buffer view containing Draco-compressed data.
  final BufferViewIdx bufferView;

  /// Maps vertex attribute names to Draco unique IDs.
  final Map<String, int> attributes;
}

const khrDracoMeshCompression = GltfExt<KhrDracoMeshCompression>(
  'KHR_draco_mesh_compression',
  KhrDracoMeshCompression.fromJson,
);

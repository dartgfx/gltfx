import '../types/extensions.dart';
import '../types/indices.dart';

/// Parsed data for the EXT_mesh_gpu_instancing glTF extension.
///
/// On nodes with a mesh, provides per-instance attribute accessors
/// (TRANSLATION, ROTATION, SCALE) for GPU-instanced drawing.
///
/// See [glTF spec: EXT_mesh_gpu_instancing](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Vendor/EXT_mesh_gpu_instancing).
class ExtMeshGpuInstancing {
  const ExtMeshGpuInstancing({required this.attributes});

  factory ExtMeshGpuInstancing.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] as Map<String, dynamic>;
    return ExtMeshGpuInstancing(
      attributes: attrs.map((k, v) => MapEntry(k, AccessorIdx(v as int))),
    );
  }

  /// Instance attributes keyed by semantic name (TRANSLATION, ROTATION, SCALE).
  final Map<String, AccessorIdx> attributes;
}

const extMeshGpuInstancing = GltfExt<ExtMeshGpuInstancing>(
  'EXT_mesh_gpu_instancing',
  ExtMeshGpuInstancing.fromJson,
);

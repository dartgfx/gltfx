import '../types/extensions.dart';

/// Parsed data for the KHR_mesh_quantization glTF extension.
///
/// Marker extension — its presence signals that mesh attributes use
/// reduced-precision component types (byte/short) for compact storage.
/// The actual data format is described by each accessor's componentType.
///
/// See [glTF spec: KHR_mesh_quantization](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_mesh_quantization).
class KhrMeshQuantization {
  const KhrMeshQuantization();

  factory KhrMeshQuantization.fromJson(Map<String, dynamic> _) =>
      const KhrMeshQuantization();
}

const khrMeshQuantization = GltfExt<KhrMeshQuantization>(
  'KHR_mesh_quantization',
  KhrMeshQuantization.fromJson,
);

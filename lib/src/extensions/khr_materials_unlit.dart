import '../types/extensions.dart';

/// Parsed data for the KHR_materials_unlit glTF extension.
///
/// Marker extension — its presence means the material should be rendered
/// without lighting (flat shading using base color only).
///
/// See [glTF spec: KHR_materials_unlit](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_unlit).
class KhrMaterialsUnlit {
  const KhrMaterialsUnlit();

  factory KhrMaterialsUnlit.fromJson(Map<String, dynamic> _) =>
      const KhrMaterialsUnlit();
}

const khrMaterialsUnlit = GltfExt<KhrMaterialsUnlit>(
  'KHR_materials_unlit',
  KhrMaterialsUnlit.fromJson,
);

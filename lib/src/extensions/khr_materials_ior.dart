import '../types/extensions.dart';

/// Parsed data for the KHR_materials_ior glTF extension.
///
/// Overrides the default index of refraction (1.5) for dielectric materials,
/// affecting Fresnel reflectance at normal incidence.
///
/// See [glTF spec: KHR_materials_ior](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_ior).
class KhrMaterialsIor {
  const KhrMaterialsIor({this.ior = 1.5});

  factory KhrMaterialsIor.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsIor(
      ior: (json['ior'] as num?)?.toDouble() ?? 1.5,
    );
  }

  final double ior;
}

const khrMaterialsIor = GltfExt<KhrMaterialsIor>(
  'KHR_materials_ior',
  KhrMaterialsIor.fromJson,
);

import '../types/extensions.dart';

/// Parsed data for the KHR_materials_dispersion glTF extension.
///
/// Adds chromatic dispersion (light splitting into spectral colors)
/// for transmissive materials like prisms and gemstones.
///
/// See [glTF spec: KHR_materials_dispersion](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_dispersion).
class KhrMaterialsDispersion {
  const KhrMaterialsDispersion({this.dispersion = 0.0});

  factory KhrMaterialsDispersion.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsDispersion(
      dispersion: (json['dispersion'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final double dispersion;
}

const khrMaterialsDispersion = GltfExt<KhrMaterialsDispersion>(
  'KHR_materials_dispersion',
  KhrMaterialsDispersion.fromJson,
);

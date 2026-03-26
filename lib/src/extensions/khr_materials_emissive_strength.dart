import '../types/extensions.dart';

/// Parsed data for the KHR_materials_emissive_strength glTF extension.
///
/// Allows emissive intensity beyond the 0–1 range of the base spec,
/// enabling HDR bloom effects.
///
/// See [glTF spec: KHR_materials_emissive_strength](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_emissive_strength).
class KhrMaterialsEmissiveStrength {
  const KhrMaterialsEmissiveStrength({this.emissiveStrength = 1.0});

  factory KhrMaterialsEmissiveStrength.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsEmissiveStrength(
      emissiveStrength:
          (json['emissiveStrength'] as num?)?.toDouble() ?? 1.0,
    );
  }

  final double emissiveStrength;
}

const khrMaterialsEmissiveStrength = GltfExt<KhrMaterialsEmissiveStrength>(
  'KHR_materials_emissive_strength',
  KhrMaterialsEmissiveStrength.fromJson,
);

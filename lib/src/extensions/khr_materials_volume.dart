import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_volume glTF extension.
///
/// Turns a transmissive surface into a refractive volume with
/// thickness-based absorption (colored glass, liquids, gemstones).
///
/// See [glTF spec: KHR_materials_volume](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_volume).
class KhrMaterialsVolume {
  const KhrMaterialsVolume({
    this.thicknessFactor = 0.0,
    this.thicknessTexture,
    this.attenuationDistance = double.infinity,
    this.attenuationColorR = 1.0,
    this.attenuationColorG = 1.0,
    this.attenuationColorB = 1.0,
  });

  factory KhrMaterialsVolume.fromJson(Map<String, dynamic> json) {
    final color = json['attenuationColor'] as List<dynamic>?;
    return KhrMaterialsVolume(
      thicknessFactor: (json['thicknessFactor'] as num?)?.toDouble() ?? 0.0,
      thicknessTexture: parseTexInfo(json['thicknessTexture']),
      attenuationDistance:
          (json['attenuationDistance'] as num?)?.toDouble() ?? double.infinity,
      attenuationColorR: color != null ? (color[0] as num).toDouble() : 1.0,
      attenuationColorG: color != null ? (color[1] as num).toDouble() : 1.0,
      attenuationColorB: color != null ? (color[2] as num).toDouble() : 1.0,
    );
  }

  final double thicknessFactor;
  final GltfTextureInfo? thicknessTexture;
  final double attenuationDistance;
  final double attenuationColorR;
  final double attenuationColorG;
  final double attenuationColorB;
}

const khrMaterialsVolume = GltfExt<KhrMaterialsVolume>(
  'KHR_materials_volume',
  KhrMaterialsVolume.fromJson,
);

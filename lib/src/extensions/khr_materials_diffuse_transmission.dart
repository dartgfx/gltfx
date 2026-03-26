import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_diffuse_transmission glTF extension.
///
/// Adds translucency where light scatters through thin surfaces
/// (leaves, paper, curtains) — diffuse transmission, not specular.
///
/// See [glTF spec: KHR_materials_diffuse_transmission](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_diffuse_transmission).
class KhrMaterialsDiffuseTransmission {
  const KhrMaterialsDiffuseTransmission({
    this.diffuseTransmissionFactor = 0.0,
    this.diffuseTransmissionTexture,
    this.diffuseTransmissionColorR = 1.0,
    this.diffuseTransmissionColorG = 1.0,
    this.diffuseTransmissionColorB = 1.0,
    this.diffuseTransmissionColorTexture,
  });

  factory KhrMaterialsDiffuseTransmission.fromJson(
    Map<String, dynamic> json,
  ) {
    final color = json['diffuseTransmissionColorFactor'] as List<dynamic>?;
    return KhrMaterialsDiffuseTransmission(
      diffuseTransmissionFactor:
          (json['diffuseTransmissionFactor'] as num?)?.toDouble() ?? 0.0,
      diffuseTransmissionTexture:
          parseTexInfo(json['diffuseTransmissionTexture']),
      diffuseTransmissionColorR:
          color != null ? (color[0] as num).toDouble() : 1.0,
      diffuseTransmissionColorG:
          color != null ? (color[1] as num).toDouble() : 1.0,
      diffuseTransmissionColorB:
          color != null ? (color[2] as num).toDouble() : 1.0,
      diffuseTransmissionColorTexture:
          parseTexInfo(json['diffuseTransmissionColorTexture']),
    );
  }

  final double diffuseTransmissionFactor;
  final GltfTextureInfo? diffuseTransmissionTexture;
  final double diffuseTransmissionColorR;
  final double diffuseTransmissionColorG;
  final double diffuseTransmissionColorB;
  final GltfTextureInfo? diffuseTransmissionColorTexture;
}

const khrMaterialsDiffuseTransmission =
    GltfExt<KhrMaterialsDiffuseTransmission>(
  'KHR_materials_diffuse_transmission',
  KhrMaterialsDiffuseTransmission.fromJson,
);

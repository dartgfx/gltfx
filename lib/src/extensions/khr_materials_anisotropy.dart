import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_anisotropy glTF extension.
///
/// Defines directional reflectance for surfaces like brushed metal,
/// hair, and carbon fiber where highlights stretch along a direction.
///
/// See [glTF spec: KHR_materials_anisotropy](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_anisotropy).
class KhrMaterialsAnisotropy {
  const KhrMaterialsAnisotropy({
    this.anisotropyStrength = 0.0,
    this.anisotropyRotation = 0.0,
    this.anisotropyTexture,
  });

  factory KhrMaterialsAnisotropy.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsAnisotropy(
      anisotropyStrength:
          (json['anisotropyStrength'] as num?)?.toDouble() ?? 0.0,
      anisotropyRotation:
          (json['anisotropyRotation'] as num?)?.toDouble() ?? 0.0,
      anisotropyTexture: parseTexInfo(json['anisotropyTexture']),
    );
  }

  final double anisotropyStrength;

  /// Rotation in radians (counter-clockwise from tangent direction).
  final double anisotropyRotation;

  final GltfTextureInfo? anisotropyTexture;
}

const khrMaterialsAnisotropy = GltfExt<KhrMaterialsAnisotropy>(
  'KHR_materials_anisotropy',
  KhrMaterialsAnisotropy.fromJson,
);

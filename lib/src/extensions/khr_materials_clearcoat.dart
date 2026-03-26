import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_clearcoat glTF extension.
///
/// Adds a clear, reflective layer on top of the base material
/// (car paint, lacquered wood, wet surfaces).
///
/// See [glTF spec: KHR_materials_clearcoat](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_clearcoat).
class KhrMaterialsClearcoat {
  const KhrMaterialsClearcoat({
    this.clearcoatFactor = 0.0,
    this.clearcoatTexture,
    this.clearcoatRoughnessFactor = 0.0,
    this.clearcoatRoughnessTexture,
    this.clearcoatNormalTexture,
  });

  factory KhrMaterialsClearcoat.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsClearcoat(
      clearcoatFactor: (json['clearcoatFactor'] as num?)?.toDouble() ?? 0.0,
      clearcoatTexture: parseTexInfo(json['clearcoatTexture']),
      clearcoatRoughnessFactor:
          (json['clearcoatRoughnessFactor'] as num?)?.toDouble() ?? 0.0,
      clearcoatRoughnessTexture:
          parseTexInfo(json['clearcoatRoughnessTexture']),
      clearcoatNormalTexture: parseTexInfo(json['clearcoatNormalTexture']),
    );
  }

  final double clearcoatFactor;
  final GltfTextureInfo? clearcoatTexture;
  final double clearcoatRoughnessFactor;
  final GltfTextureInfo? clearcoatRoughnessTexture;
  final GltfTextureInfo? clearcoatNormalTexture;
}

const khrMaterialsClearcoat = GltfExt<KhrMaterialsClearcoat>(
  'KHR_materials_clearcoat',
  KhrMaterialsClearcoat.fromJson,
);

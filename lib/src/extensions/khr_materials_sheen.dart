import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_sheen glTF extension.
///
/// Adds a soft, velvet-like sheen layer for fabrics, upholstery,
/// and similar materials with microfiber scattering.
///
/// See [glTF spec: KHR_materials_sheen](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_sheen).
class KhrMaterialsSheen {
  const KhrMaterialsSheen({
    this.sheenColorR = 0.0,
    this.sheenColorG = 0.0,
    this.sheenColorB = 0.0,
    this.sheenColorTexture,
    this.sheenRoughnessFactor = 0.0,
    this.sheenRoughnessTexture,
  });

  factory KhrMaterialsSheen.fromJson(Map<String, dynamic> json) {
    final color = json['sheenColorFactor'] as List<dynamic>?;
    return KhrMaterialsSheen(
      sheenColorR: color != null ? (color[0] as num).toDouble() : 0.0,
      sheenColorG: color != null ? (color[1] as num).toDouble() : 0.0,
      sheenColorB: color != null ? (color[2] as num).toDouble() : 0.0,
      sheenColorTexture: parseTexInfo(json['sheenColorTexture']),
      sheenRoughnessFactor:
          (json['sheenRoughnessFactor'] as num?)?.toDouble() ?? 0.0,
      sheenRoughnessTexture: parseTexInfo(json['sheenRoughnessTexture']),
    );
  }

  final double sheenColorR;
  final double sheenColorG;
  final double sheenColorB;
  final GltfTextureInfo? sheenColorTexture;
  final double sheenRoughnessFactor;
  final GltfTextureInfo? sheenRoughnessTexture;
}

const khrMaterialsSheen = GltfExt<KhrMaterialsSheen>(
  'KHR_materials_sheen',
  KhrMaterialsSheen.fromJson,
);

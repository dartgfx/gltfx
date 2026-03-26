import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_specular glTF extension.
///
/// Allows specifying the strength of the specular reflection and
/// its color, overriding the default dielectric F0.
///
/// See [glTF spec: KHR_materials_specular](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_specular).
class KhrMaterialsSpecular {
  const KhrMaterialsSpecular({
    this.specularFactor = 1.0,
    this.specularColorR = 1.0,
    this.specularColorG = 1.0,
    this.specularColorB = 1.0,
    this.specularTexture,
    this.specularColorTexture,
  });

  factory KhrMaterialsSpecular.fromJson(Map<String, dynamic> json) {
    final colorFactor = json['specularColorFactor'] as List<dynamic>?;
    return KhrMaterialsSpecular(
      specularFactor: (json['specularFactor'] as num?)?.toDouble() ?? 1.0,
      specularColorR:
          colorFactor != null ? (colorFactor[0] as num).toDouble() : 1.0,
      specularColorG:
          colorFactor != null ? (colorFactor[1] as num).toDouble() : 1.0,
      specularColorB:
          colorFactor != null ? (colorFactor[2] as num).toDouble() : 1.0,
      specularTexture: parseTexInfo(json['specularTexture']),
      specularColorTexture: parseTexInfo(json['specularColorTexture']),
    );
  }

  final double specularFactor;
  final double specularColorR;
  final double specularColorG;
  final double specularColorB;
  final GltfTextureInfo? specularTexture;
  final GltfTextureInfo? specularColorTexture;
}

/// Extension descriptor for KHR_materials_specular.
///
/// Register this when parsing to get typed [KhrMaterialsSpecular] objects:
/// ```dart
/// final doc = Glb.parse(bytes, extensions: [khrMaterialsSpecular]);
/// final spec = mat.extensions?.get(khrMaterialsSpecular);
/// ```
const khrMaterialsSpecular = GltfExt<KhrMaterialsSpecular>(
  'KHR_materials_specular',
  KhrMaterialsSpecular.fromJson,
);

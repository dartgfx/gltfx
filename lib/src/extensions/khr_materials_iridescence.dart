import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_iridescence glTF extension.
///
/// Adds thin-film interference effects (soap bubbles, oil slicks,
/// beetle shells) based on film thickness and viewing angle.
///
/// See [glTF spec: KHR_materials_iridescence](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_iridescence).
class KhrMaterialsIridescence {
  const KhrMaterialsIridescence({
    this.iridescenceFactor = 0.0,
    this.iridescenceTexture,
    this.iridescenceIor = 1.3,
    this.iridescenceThicknessMinimum = 100.0,
    this.iridescenceThicknessMaximum = 400.0,
    this.iridescenceThicknessTexture,
  });

  factory KhrMaterialsIridescence.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsIridescence(
      iridescenceFactor: (json['iridescenceFactor'] as num?)?.toDouble() ?? 0.0,
      iridescenceTexture: parseTexInfo(json['iridescenceTexture']),
      iridescenceIor: (json['iridescenceIor'] as num?)?.toDouble() ?? 1.3,
      iridescenceThicknessMinimum:
          (json['iridescenceThicknessMinimum'] as num?)?.toDouble() ?? 100.0,
      iridescenceThicknessMaximum:
          (json['iridescenceThicknessMaximum'] as num?)?.toDouble() ?? 400.0,
      iridescenceThicknessTexture:
          parseTexInfo(json['iridescenceThicknessTexture']),
    );
  }

  final double iridescenceFactor;
  final GltfTextureInfo? iridescenceTexture;
  final double iridescenceIor;

  /// Minimum film thickness in nanometers.
  final double iridescenceThicknessMinimum;

  /// Maximum film thickness in nanometers.
  final double iridescenceThicknessMaximum;

  final GltfTextureInfo? iridescenceThicknessTexture;
}

const khrMaterialsIridescence = GltfExt<KhrMaterialsIridescence>(
  'KHR_materials_iridescence',
  KhrMaterialsIridescence.fromJson,
);

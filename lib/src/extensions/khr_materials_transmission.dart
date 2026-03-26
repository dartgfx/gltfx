import '../model/material.dart';
import '../types/extensions.dart';
import 'parse_helpers.dart';

/// Parsed data for the KHR_materials_transmission glTF extension.
///
/// Makes the surface transmit light (thin-surface transparency like
/// window glass). Combine with KHR_materials_volume for thick objects.
///
/// See [glTF spec: KHR_materials_transmission](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_transmission).
class KhrMaterialsTransmission {
  const KhrMaterialsTransmission({
    this.transmissionFactor = 0.0,
    this.transmissionTexture,
  });

  factory KhrMaterialsTransmission.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsTransmission(
      transmissionFactor:
          (json['transmissionFactor'] as num?)?.toDouble() ?? 0.0,
      transmissionTexture: parseTexInfo(json['transmissionTexture']),
    );
  }

  final double transmissionFactor;
  final GltfTextureInfo? transmissionTexture;
}

const khrMaterialsTransmission = GltfExt<KhrMaterialsTransmission>(
  'KHR_materials_transmission',
  KhrMaterialsTransmission.fromJson,
);

import '../types/extensions.dart';

/// Parsed data for the KHR_texture_transform glTF extension.
///
/// Adds UV transform (offset, rotation, scale) to texture references.
/// Applied to textureInfo objects, not materials.
///
/// See [glTF spec: KHR_texture_transform](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_texture_transform).
class KhrTextureTransform {
  const KhrTextureTransform({
    this.offsetU = 0.0,
    this.offsetV = 0.0,
    this.rotation = 0.0,
    this.scaleU = 1.0,
    this.scaleV = 1.0,
    this.texCoord,
  });

  factory KhrTextureTransform.fromJson(Map<String, dynamic> json) {
    final offset = json['offset'] as List<dynamic>?;
    final scale = json['scale'] as List<dynamic>?;
    return KhrTextureTransform(
      offsetU: offset != null ? (offset[0] as num).toDouble() : 0.0,
      offsetV: offset != null ? (offset[1] as num).toDouble() : 0.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      scaleU: scale != null ? (scale[0] as num).toDouble() : 1.0,
      scaleV: scale != null ? (scale[1] as num).toDouble() : 1.0,
      texCoord: json['texCoord'] as int?,
    );
  }

  final double offsetU;
  final double offsetV;

  /// Rotation in radians (counter-clockwise around UV origin).
  final double rotation;

  final double scaleU;
  final double scaleV;

  /// Overrides the parent textureInfo's texCoord, if set.
  final int? texCoord;
}

const khrTextureTransform = GltfExt<KhrTextureTransform>(
  'KHR_texture_transform',
  KhrTextureTransform.fromJson,
);

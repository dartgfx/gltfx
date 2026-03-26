import '../model/material.dart';
import '../types/indices.dart';

/// Parses a glTF textureInfo object into a [GltfTextureInfo].
///
/// Handles the `{"index": N, "texCoord": M}` shape used by extension textures.
GltfTextureInfo? parseTexInfo(Object? json) {
  if (json case final Map<String, dynamic> texInfo?) {
    final index = texInfo['index'] as int?;
    if (index != null) {
      return GltfTextureInfo(
        index: TextureIdx(index),
        texCoord: (texInfo['texCoord'] as int?) ?? 0,
      );
    }
  }
  return null;
}

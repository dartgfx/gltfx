import 'dart:typed_data';

import '../types/alpha_mode.dart';
import '../types/extensions.dart';
import '../types/indices.dart';

/// A PBR material definition.
final class GltfMaterial {
  const GltfMaterial({
    this.pbrMetallicRoughness,
    this.normalTexture,
    this.occlusionTexture,
    this.emissiveTexture,
    this.emissiveFactor,
    this.alphaMode = const Opaque(),
    this.alphaCutoff = 0.5,
    this.doubleSided = false,
    this.name,
    this.extensions,
    this.extras,
  });

  /// PBR metallic-roughness properties.
  final GltfPbrMetallicRoughness? pbrMetallicRoughness;

  /// Normal map texture.
  final GltfNormalTextureInfo? normalTexture;

  /// Ambient occlusion texture.
  final GltfOcclusionTextureInfo? occlusionTexture;

  /// Emissive texture.
  final GltfTextureInfo? emissiveTexture;

  /// Emissive color factor [r, g, b].
  final Float32List? emissiveFactor;

  /// Alpha rendering mode.
  final AlphaMode alphaMode;

  /// Alpha cutoff threshold for MASK mode.
  final double alphaCutoff;

  /// Whether the material is double-sided.
  final bool doubleSided;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfMaterial(${name ?? 'unnamed'})';
}

/// PBR metallic-roughness material properties.
final class GltfPbrMetallicRoughness {
  const GltfPbrMetallicRoughness({
    this.baseColorFactor,
    this.baseColorTexture,
    this.metallicFactor = 1.0,
    this.roughnessFactor = 1.0,
    this.metallicRoughnessTexture,
    this.extensions,
    this.extras,
  });

  /// Base color factor [r, g, b, a]. Defaults to [1, 1, 1, 1].
  final Float32List? baseColorFactor;

  /// Base color texture.
  final GltfTextureInfo? baseColorTexture;

  /// Metallic factor [0, 1].
  final double metallicFactor;

  /// Roughness factor [0, 1].
  final double roughnessFactor;

  /// Combined metallic-roughness texture.
  final GltfTextureInfo? metallicRoughnessTexture;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

/// Basic texture reference.
final class GltfTextureInfo {
  const GltfTextureInfo({
    required this.index,
    this.texCoord = 0,
    this.extensions,
    this.extras,
  });

  /// Texture index.
  final TextureIdx index;

  /// Texture coordinate set index.
  final int texCoord;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

/// Normal map texture reference with scale.
final class GltfNormalTextureInfo {
  const GltfNormalTextureInfo({
    required this.index,
    this.texCoord = 0,
    this.scale = 1.0,
    this.extensions,
    this.extras,
  });

  /// Texture index.
  final TextureIdx index;

  /// Texture coordinate set index.
  final int texCoord;

  /// Normal map scale factor.
  final double scale;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

/// Occlusion texture reference with strength.
final class GltfOcclusionTextureInfo {
  const GltfOcclusionTextureInfo({
    required this.index,
    this.texCoord = 0,
    this.strength = 1.0,
    this.extensions,
    this.extras,
  });

  /// Texture index.
  final TextureIdx index;

  /// Texture coordinate set index.
  final int texCoord;

  /// Occlusion strength factor.
  final double strength;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

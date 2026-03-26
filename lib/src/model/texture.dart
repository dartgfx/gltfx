import '../types/extensions.dart';
import '../types/indices.dart';

/// A texture combining an image and sampler.
final class GltfTexture {
  const GltfTexture({
    this.sampler,
    this.source,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Sampler index for filtering/wrapping.
  final SamplerIdx? sampler;

  /// Image index for texture data.
  final ImageIdx? source;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfTexture(sampler: $sampler, source: $source)';
}

/// Image metadata for textures.
final class GltfImage {
  const GltfImage({
    this.uri,
    this.mimeType,
    this.bufferView,
    this.name,
    this.extensions,
    this.extras,
  });

  /// URI to external image file.
  final String? uri;

  /// MIME type of embedded image.
  final String? mimeType;

  /// Buffer view containing embedded image data.
  final BufferViewIdx? bufferView;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  /// Whether this image is embedded in the GLB.
  bool get isEmbedded => bufferView != null;

  /// Whether this image references an external file.
  bool get isExternal => uri != null && !uri!.startsWith('data:');

  /// Whether this image is a data URI.
  bool get isDataUri => uri != null && uri!.startsWith('data:');

  @override
  String toString() => 'GltfImage(uri: $uri, bufferView: $bufferView)';
}

/// Texture sampler with filtering and wrapping modes.
final class GltfSampler {
  const GltfSampler({
    this.magFilter,
    this.minFilter,
    this.wrapS = 10497,
    this.wrapT = 10497,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Magnification filter (9728 = NEAREST, 9729 = LINEAR).
  final int? magFilter;

  /// Minification filter.
  final int? minFilter;

  /// S (U) wrapping mode. Default is REPEAT (10497).
  final int wrapS;

  /// T (V) wrapping mode. Default is REPEAT (10497).
  final int wrapT;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  /// WebGL filter constants.
  static const nearest = 9728;
  static const linear = 9729;
  static const nearestMipmapNearest = 9984;
  static const linearMipmapNearest = 9985;
  static const nearestMipmapLinear = 9986;
  static const linearMipmapLinear = 9987;

  /// WebGL wrap constants.
  static const clampToEdge = 33071;
  static const mirroredRepeat = 33648;
  static const repeat = 10497;

  @override
  String toString() => 'GltfSampler(mag: $magFilter, min: $minFilter)';
}

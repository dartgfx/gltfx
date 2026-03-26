import '../types/extensions.dart';
import '../types/indices.dart';

/// Parsed data for the EXT_texture_webp glTF extension.
///
/// On texture objects, provides an alternative image source
/// using the WebP format.
///
/// See [glTF spec: EXT_texture_webp](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Vendor/EXT_texture_webp).
class ExtTextureWebp {
  const ExtTextureWebp({required this.source});

  factory ExtTextureWebp.fromJson(Map<String, dynamic> json) {
    return ExtTextureWebp(
      source: ImageIdx(json['source'] as int),
    );
  }

  /// Image index pointing to a WebP-encoded image.
  final ImageIdx source;
}

const extTextureWebp = GltfExt<ExtTextureWebp>(
  'EXT_texture_webp',
  ExtTextureWebp.fromJson,
);

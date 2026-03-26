import '../types/extensions.dart';
import '../types/indices.dart';

/// Parsed data for the KHR_texture_basisu glTF extension.
///
/// On texture objects, provides an alternative image source using
/// KTX v2 with Basis Universal supercompression. The consumer must
/// supply a KTX2 decoder to use the compressed image.
///
/// See [glTF spec: KHR_texture_basisu](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_texture_basisu).
class KhrTextureBasisu {
  const KhrTextureBasisu({required this.source});

  factory KhrTextureBasisu.fromJson(Map<String, dynamic> json) {
    return KhrTextureBasisu(
      source: ImageIdx(json['source'] as int),
    );
  }

  /// Image index pointing to a KTX2-encoded image.
  final ImageIdx source;
}

const khrTextureBasisu = GltfExt<KhrTextureBasisu>(
  'KHR_texture_basisu',
  KhrTextureBasisu.fromJson,
);

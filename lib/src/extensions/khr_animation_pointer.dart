import '../types/extensions.dart';

/// Parsed data for the KHR_animation_pointer glTF extension.
///
/// On animation channel targets, provides a JSON Pointer (RFC 6901)
/// that references any animatable property in the document.
///
/// See [glTF spec: KHR_animation_pointer](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_animation_pointer).
class KhrAnimationPointer {
  const KhrAnimationPointer({required this.pointer});

  factory KhrAnimationPointer.fromJson(Map<String, dynamic> json) {
    return KhrAnimationPointer(
      pointer: json['pointer'] as String,
    );
  }

  /// JSON Pointer path (e.g. "/materials/0/pbrMetallicRoughness/baseColorFactor").
  final String pointer;
}

const khrAnimationPointer = GltfExt<KhrAnimationPointer>(
  'KHR_animation_pointer',
  KhrAnimationPointer.fromJson,
);

import '../types/extensions.dart';

/// Parsed data for the KHR_node_visibility glTF extension.
///
/// Controls whether a node and its descendants are visible.
///
/// See [glTF spec: KHR_node_visibility](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_node_visibility).
class KhrNodeVisibility {
  const KhrNodeVisibility({this.visible = true});

  factory KhrNodeVisibility.fromJson(Map<String, dynamic> json) {
    return KhrNodeVisibility(
      visible: (json['visible'] as bool?) ?? true,
    );
  }

  final bool visible;
}

const khrNodeVisibility = GltfExt<KhrNodeVisibility>(
  'KHR_node_visibility',
  KhrNodeVisibility.fromJson,
);

import '../types/extensions.dart';
import '../types/indices.dart';
import '../types/transform.dart';

/// A node in the scene graph.
///
/// Nodes form a hierarchy and can have transforms, meshes, cameras, or skins.
final class GltfNode {
  const GltfNode({
    this.children = const [],
    this.transform = const TrsTransform.identity(),
    this.mesh,
    this.camera,
    this.skin,
    this.weights,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Child node indices.
  final List<NodeIdx> children;

  /// Node transform.
  final Transform transform;

  /// Mesh index to render at this node.
  final MeshIdx? mesh;

  /// Camera index for this node.
  final CameraIdx? camera;

  /// Skin index for skeletal animation.
  final SkinIdx? skin;

  /// Morph target weights (overrides mesh weights).
  final List<double>? weights;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() =>
      'GltfNode(${name ?? 'unnamed'}, mesh: $mesh, children: ${children.length})';
}

/// A scene containing root nodes.
final class GltfScene {
  const GltfScene({
    this.nodes = const [],
    this.name,
    this.extensions,
    this.extras,
  });

  /// Root node indices.
  final List<NodeIdx> nodes;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() =>
      'GltfScene(${name ?? 'unnamed'}, ${nodes.length} root nodes)';
}

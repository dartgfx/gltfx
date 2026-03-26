import '../types/extensions.dart';
import '../types/indices.dart';
import '../types/primitive_mode.dart';

/// A mesh consisting of one or more primitives.
///
/// Each primitive defines geometry with attributes and optional indices.
final class GltfMesh {
  const GltfMesh({
    required this.primitives,
    this.weights,
    this.name,
    this.extensions,
    this.extras,
  });

  /// The primitives that make up this mesh.
  final List<GltfPrimitive> primitives;

  /// Default morph target weights.
  final List<double>? weights;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() =>
      'GltfMesh(${name ?? 'unnamed'}, ${primitives.length} primitives)';
}

/// A single drawable primitive within a mesh.
///
/// Primitives contain vertex attributes, optional indices, and material.
final class GltfPrimitive {
  const GltfPrimitive({
    required this.attributes,
    this.indices,
    this.material,
    this.mode = const Triangles(),
    this.targets,
    this.extensions,
    this.extras,
  });

  /// Vertex attributes keyed by semantic name.
  final Map<String, AccessorIdx> attributes;

  /// Optional index accessor.
  final AccessorIdx? indices;

  /// Material index for rendering.
  final MaterialIdx? material;

  /// Primitive rendering mode.
  final PrimitiveMode mode;

  /// Morph targets (list of attribute maps).
  final List<Map<String, AccessorIdx>>? targets;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  /// Gets the POSITION attribute accessor index.
  AccessorIdx? get position => attributes['POSITION'];

  /// Gets the NORMAL attribute accessor index.
  AccessorIdx? get normal => attributes['NORMAL'];

  /// Gets the TANGENT attribute accessor index.
  AccessorIdx? get tangent => attributes['TANGENT'];

  /// Gets the first TEXCOORD attribute accessor index.
  AccessorIdx? get texcoord0 => attributes['TEXCOORD_0'];

  /// Gets the second TEXCOORD attribute accessor index.
  AccessorIdx? get texcoord1 => attributes['TEXCOORD_1'];

  /// Gets the first COLOR attribute accessor index.
  AccessorIdx? get color0 => attributes['COLOR_0'];

  /// Gets the JOINTS_0 attribute accessor index.
  AccessorIdx? get joints0 => attributes['JOINTS_0'];

  /// Gets the WEIGHTS_0 attribute accessor index.
  AccessorIdx? get weights0 => attributes['WEIGHTS_0'];

  @override
  String toString() =>
      'GltfPrimitive(${attributes.keys.join(', ')}, mode: $mode)';
}

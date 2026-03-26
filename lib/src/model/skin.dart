import '../types/extensions.dart';
import '../types/indices.dart';

/// Skeletal animation skin.
///
/// Defines a skeleton as a hierarchy of joints with inverse bind matrices.
final class GltfSkin {
  const GltfSkin({
    required this.joints,
    this.inverseBindMatrices,
    this.skeleton,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Node indices for each joint in the skeleton.
  final List<NodeIdx> joints;

  /// Accessor containing inverse bind matrices (one per joint).
  final AccessorIdx? inverseBindMatrices;

  /// Root node of the skeleton hierarchy.
  final NodeIdx? skeleton;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfSkin(${name ?? 'unnamed'}, ${joints.length} joints)';
}

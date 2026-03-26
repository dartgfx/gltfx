import '../types/extensions.dart';

/// A camera definition.
final class GltfCamera {
  const GltfCamera({
    required this.projection,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Camera projection (perspective or orthographic).
  final CameraProjection projection;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfCamera(${name ?? 'unnamed'}, $projection)';
}

/// Camera projection type.
sealed class CameraProjection {
  const CameraProjection();
}

/// Perspective camera projection.
final class PerspectiveProjection extends CameraProjection {
  const PerspectiveProjection({
    required this.yfov,
    required this.znear,
    this.aspectRatio,
    this.zfar,
    this.extensions,
    this.extras,
  });

  /// Vertical field of view in radians.
  final double yfov;

  /// Near clipping plane distance.
  final double znear;

  /// Aspect ratio (width / height).
  final double? aspectRatio;

  /// Far clipping plane distance (infinite if null).
  final double? zfar;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() =>
      'PerspectiveProjection(fov: $yfov, near: $znear, far: $zfar)';
}

/// Orthographic camera projection.
final class OrthographicProjection extends CameraProjection {
  const OrthographicProjection({
    required this.xmag,
    required this.ymag,
    required this.znear,
    required this.zfar,
    this.extensions,
    this.extras,
  });

  /// Horizontal magnification.
  final double xmag;

  /// Vertical magnification.
  final double ymag;

  /// Near clipping plane distance.
  final double znear;

  /// Far clipping plane distance.
  final double zfar;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() =>
      'OrthographicProjection(xmag: $xmag, ymag: $ymag, near: $znear, far: $zfar)';
}

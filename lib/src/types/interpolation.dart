/// Animation interpolation mode.
///
/// Defines how values are interpolated between keyframes.
sealed class Interpolation {
  const Interpolation();

  /// The glTF interpolation string.
  String get name;

  /// Parses a glTF interpolation string (defaults to linear).
  static Interpolation fromString(String? mode) =>
      switch (mode ?? 'LINEAR') {
        'LINEAR' => const Linear(),
        'STEP' => const Step(),
        'CUBICSPLINE' => const CubicSpline(),
        _ => throw ArgumentError('Unknown interpolation: $mode'),
      };
}

/// Linear interpolation between keyframes.
final class Linear extends Interpolation {
  const Linear();

  @override
  String get name => 'LINEAR';

  @override
  String toString() => 'LINEAR';
}

/// Step interpolation (no interpolation).
final class Step extends Interpolation {
  const Step();

  @override
  String get name => 'STEP';

  @override
  String toString() => 'STEP';
}

/// Cubic spline interpolation with tangents.
final class CubicSpline extends Interpolation {
  const CubicSpline();

  @override
  String get name => 'CUBICSPLINE';

  @override
  String toString() => 'CUBICSPLINE';
}

/// Animation channel target path.
///
/// Defines which property of a node the animation affects.
sealed class AnimationPath {
  const AnimationPath();

  /// The glTF path string.
  String get name;

  /// Parses a glTF animation path string.
  static AnimationPath fromString(String path) => switch (path) {
        'translation' => const Translation(),
        'rotation' => const Rotation(),
        'scale' => const Scale(),
        'weights' => const Weights(),
        _ => throw ArgumentError('Unknown animation path: $path'),
      };
}

/// Translation animation (3 floats per keyframe).
final class Translation extends AnimationPath {
  const Translation();

  @override
  String get name => 'translation';

  @override
  String toString() => 'translation';
}

/// Rotation animation (4 floats quaternion per keyframe).
final class Rotation extends AnimationPath {
  const Rotation();

  @override
  String get name => 'rotation';

  @override
  String toString() => 'rotation';
}

/// Scale animation (3 floats per keyframe).
final class Scale extends AnimationPath {
  const Scale();

  @override
  String get name => 'scale';

  @override
  String toString() => 'scale';
}

/// Morph target weights animation.
final class Weights extends AnimationPath {
  const Weights();

  @override
  String get name => 'weights';

  @override
  String toString() => 'weights';
}

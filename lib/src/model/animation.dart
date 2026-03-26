import '../types/animation_path.dart';
import '../types/extensions.dart';
import '../types/indices.dart';
import '../types/interpolation.dart';

/// An animation consisting of channels and samplers.
final class GltfAnimation {
  const GltfAnimation({
    required this.channels,
    required this.samplers,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Animation channels targeting node properties.
  final List<GltfAnimationChannel> channels;

  /// Samplers defining keyframe data.
  final List<GltfAnimationSampler> samplers;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() =>
      'GltfAnimation(${name ?? 'unnamed'}, ${channels.length} channels)';
}

/// An animation channel targeting a specific node property.
final class GltfAnimationChannel {
  const GltfAnimationChannel({
    required this.samplerIndex,
    required this.target,
    this.extensions,
    this.extras,
  });

  /// Index into the animation's samplers array.
  final int samplerIndex;

  /// Target node and property.
  final GltfAnimationTarget target;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

/// Target of an animation channel.
final class GltfAnimationTarget {
  const GltfAnimationTarget({
    required this.path,
    this.node,
    this.extensions,
    this.extras,
  });

  /// The property to animate.
  final AnimationPath path;

  /// Target node index.
  final NodeIdx? node;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

/// Keyframe sampler for animation data.
final class GltfAnimationSampler {
  const GltfAnimationSampler({
    required this.input,
    required this.output,
    this.interpolation = const Linear(),
    this.extensions,
    this.extras,
  });

  /// Accessor containing keyframe times.
  final AccessorIdx input;

  /// Accessor containing keyframe values.
  final AccessorIdx output;

  /// Interpolation mode between keyframes.
  final Interpolation interpolation;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

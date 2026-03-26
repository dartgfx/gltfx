import 'dart:typed_data';

import '../model/animation.dart';
import '../model/document.dart';
import '../parser/accessor_decoder.dart';

/// Extension methods for convenient animation data access.
extension GltfAnimationHelpers on GltfAnimation {
  /// Gets the total duration of the animation in seconds.
  double getDuration(GltfDocument doc) {
    var maxTime = 0.0;
    for (final sampler in samplers) {
      final times = AccessorDecoder.decodeAsFloat32(doc, sampler.input);
      if (times.isNotEmpty && times.last > maxTime) {
        maxTime = times.last;
      }
    }
    return maxTime;
  }
}

/// Extension methods for animation sampler data access.
extension GltfAnimationSamplerHelpers on GltfAnimationSampler {
  /// Gets keyframe times as Float32List.
  Float32List getTimes(GltfDocument doc) {
    return AccessorDecoder.decodeAsFloat32(doc, input);
  }

  /// Gets keyframe values as Float32List.
  ///
  /// For CUBICSPLINE interpolation, values include in-tangent, value, and
  /// out-tangent triplets.
  Float32List getValues(GltfDocument doc) {
    return AccessorDecoder.decodeAsFloat32(doc, output);
  }

  /// Gets the number of keyframes.
  int getKeyframeCount(GltfDocument doc) {
    return doc.accessors[input].count;
  }
}

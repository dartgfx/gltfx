import 'dart:typed_data';

/// Node transform representation.
///
/// glTF nodes can specify their transform as either a 4x4 matrix or
/// as separate translation/rotation/scale (TRS) components.
sealed class Transform {
  const Transform();

  /// Parses a transform from glTF node JSON.
  factory Transform.fromJson(Map<String, dynamic> json) {
    final matrixData = json['matrix'] as List<dynamic>?;
    if (matrixData != null) {
      final matrix = Float32List(16);
      for (var i = 0; i < 16; i++) {
        matrix[i] = (matrixData[i] as num).toDouble();
      }
      return MatrixTransform(matrix);
    }

    final translationData = json['translation'] as List<dynamic>?;
    final rotationData = json['rotation'] as List<dynamic>?;
    final scaleData = json['scale'] as List<dynamic>?;

    if (translationData == null && rotationData == null && scaleData == null) {
      return const TrsTransform.identity();
    }

    Float32List? translation;
    Float32List? rotation;
    Float32List? scale;

    if (translationData != null) {
      translation = Float32List(3);
      for (var i = 0; i < 3; i++) {
        translation[i] = (translationData[i] as num).toDouble();
      }
    }

    if (rotationData != null) {
      rotation = Float32List(4);
      for (var i = 0; i < 4; i++) {
        rotation[i] = (rotationData[i] as num).toDouble();
      }
    }

    if (scaleData != null) {
      scale = Float32List(3);
      for (var i = 0; i < 3; i++) {
        scale[i] = (scaleData[i] as num).toDouble();
      }
    }

    return TrsTransform(
      translation: translation,
      rotation: rotation,
      scale: scale,
    );
  }
}

/// Transform specified as a 4x4 column-major matrix.
final class MatrixTransform extends Transform {
  const MatrixTransform(this.matrix);

  /// 16-element column-major matrix.
  final Float32List matrix;

  @override
  String toString() => 'MatrixTransform(${matrix.sublist(0, 4)}...)';
}

/// Transform specified as translation, rotation, and scale components.
final class TrsTransform extends Transform {
  const TrsTransform({
    this.translation,
    this.rotation,
    this.scale,
  });

  const TrsTransform.identity()
      : translation = null,
        rotation = null,
        scale = null;

  /// Translation vector [x, y, z]. Defaults to [0, 0, 0].
  final Float32List? translation;

  /// Rotation quaternion [x, y, z, w]. Defaults to [0, 0, 0, 1].
  final Float32List? rotation;

  /// Scale vector [x, y, z]. Defaults to [1, 1, 1].
  final Float32List? scale;

  @override
  String toString() =>
      'TrsTransform(t: $translation, r: $rotation, s: $scale)';
}

/// Primitive rendering mode for mesh primitives.
///
/// Defines how vertex data should be interpreted when rendering.
sealed class PrimitiveMode {
  const PrimitiveMode();

  /// The glTF mode value (0-6).
  int get value;

  /// Parses a glTF primitive mode value (defaults to triangles).
  static PrimitiveMode fromValue(int? value) => switch (value ?? 4) {
        0 => const Points(),
        1 => const Lines(),
        2 => const LineLoop(),
        3 => const LineStrip(),
        4 => const Triangles(),
        5 => const TriangleStrip(),
        6 => const TriangleFan(),
        _ => throw ArgumentError('Unknown primitive mode: $value'),
      };
}

final class Points extends PrimitiveMode {
  const Points();

  @override
  int get value => 0;

  @override
  String toString() => 'POINTS';
}

final class Lines extends PrimitiveMode {
  const Lines();

  @override
  int get value => 1;

  @override
  String toString() => 'LINES';
}

final class LineLoop extends PrimitiveMode {
  const LineLoop();

  @override
  int get value => 2;

  @override
  String toString() => 'LINE_LOOP';
}

final class LineStrip extends PrimitiveMode {
  const LineStrip();

  @override
  int get value => 3;

  @override
  String toString() => 'LINE_STRIP';
}

final class Triangles extends PrimitiveMode {
  const Triangles();

  @override
  int get value => 4;

  @override
  String toString() => 'TRIANGLES';
}

final class TriangleStrip extends PrimitiveMode {
  const TriangleStrip();

  @override
  int get value => 5;

  @override
  String toString() => 'TRIANGLE_STRIP';
}

final class TriangleFan extends PrimitiveMode {
  const TriangleFan();

  @override
  int get value => 6;

  @override
  String toString() => 'TRIANGLE_FAN';
}

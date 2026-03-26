/// Material alpha rendering mode.
///
/// Determines how the alpha channel of a material should be interpreted.
sealed class AlphaMode {
  const AlphaMode();

  /// The glTF alpha mode string.
  String get name;

  /// Parses a glTF alpha mode string (defaults to opaque).
  static AlphaMode fromString(String? mode) => switch (mode ?? 'OPAQUE') {
        'OPAQUE' => const Opaque(),
        'MASK' => const Mask(),
        'BLEND' => const Blend(),
        _ => throw ArgumentError('Unknown alpha mode: $mode'),
      };
}

/// Fully opaque material, alpha is ignored.
final class Opaque extends AlphaMode {
  const Opaque();

  @override
  String get name => 'OPAQUE';

  @override
  String toString() => 'OPAQUE';
}

/// Mask mode uses alphaCutoff to determine visibility.
final class Mask extends AlphaMode {
  const Mask();

  @override
  String get name => 'MASK';

  @override
  String toString() => 'MASK';
}

/// Alpha blending for translucent materials.
final class Blend extends AlphaMode {
  const Blend();

  @override
  String get name => 'BLEND';

  @override
  String toString() => 'BLEND';
}

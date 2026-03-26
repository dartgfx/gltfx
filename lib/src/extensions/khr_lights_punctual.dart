import 'dart:math' as math;

import '../types/extensions.dart';

/// Parsed data for the KHR_lights_punctual glTF extension.
///
/// At document level, contains a [lights] array of light definitions.
/// At node level, contains a [light] index into that array.
///
/// See [glTF spec: KHR_lights_punctual](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_lights_punctual).
class KhrLightsPunctual {
  const KhrLightsPunctual({this.lights, this.light});

  factory KhrLightsPunctual.fromJson(Map<String, dynamic> json) {
    return KhrLightsPunctual(
      lights: switch (json['lights']) {
        final List<dynamic> list => list.map((e) {
            return KhrLight.fromJson(e as Map<String, dynamic>);
          }).toList(),
        _ => null,
      },
      light: json['light'] as int?,
    );
  }

  /// Light definitions (document level).
  final List<KhrLight>? lights;

  /// Index into the document-level lights array (node level).
  final int? light;
}

/// A punctual light source (directional, point, or spot).
class KhrLight {
  const KhrLight({
    required this.type,
    this.colorR = 1.0,
    this.colorG = 1.0,
    this.colorB = 1.0,
    this.intensity = 1.0,
    this.range,
    this.spot,
    this.name,
  });

  factory KhrLight.fromJson(Map<String, dynamic> json) {
    final color = json['color'] as List<dynamic>?;
    return KhrLight(
      type: json['type'] as String,
      colorR: color != null ? (color[0] as num).toDouble() : 1.0,
      colorG: color != null ? (color[1] as num).toDouble() : 1.0,
      colorB: color != null ? (color[2] as num).toDouble() : 1.0,
      intensity: (json['intensity'] as num?)?.toDouble() ?? 1.0,
      range: (json['range'] as num?)?.toDouble(),
      spot: switch (json['spot']) {
        final Map<String, dynamic> s => KhrLightSpot.fromJson(s),
        _ => null,
      },
      name: json['name'] as String?,
    );
  }

  final String type;
  final double colorR;
  final double colorG;
  final double colorB;
  final double intensity;
  final double? range;
  final KhrLightSpot? spot;
  final String? name;
}

/// Spot light cone parameters.
class KhrLightSpot {
  const KhrLightSpot({
    this.innerConeAngle = 0.0,
    this.outerConeAngle = _defaultOuterCone,
  });

  factory KhrLightSpot.fromJson(Map<String, dynamic> json) {
    return KhrLightSpot(
      innerConeAngle:
          (json['innerConeAngle'] as num?)?.toDouble() ?? 0.0,
      outerConeAngle:
          (json['outerConeAngle'] as num?)?.toDouble() ?? _defaultOuterCone,
    );
  }

  static const _defaultOuterCone = math.pi / 4;

  /// Inner cone angle in radians (fully lit region).
  final double innerConeAngle;

  /// Outer cone angle in radians (falloff boundary).
  final double outerConeAngle;
}

const khrLightsPunctual = GltfExt<KhrLightsPunctual>(
  'KHR_lights_punctual',
  KhrLightsPunctual.fromJson,
);

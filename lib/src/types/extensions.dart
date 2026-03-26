/// Descriptor that pairs an extension name with its parse function.
///
/// Register descriptors at parse time to get typed extension objects:
/// ```dart
/// final doc = Glb.parse(bytes, extensions: [khrMaterialsSpecular]);
/// final spec = mat.extensions?.get(khrMaterialsSpecular);
/// ```
class GltfExt<T> {
  const GltfExt(this.name, this.parse);

  /// The extension name as it appears in glTF JSON (e.g. 'KHR_materials_specular').
  final String name;

  /// Parses the extension's JSON object into a typed value.
  final T Function(Map<String, dynamic> json) parse;
}

/// Container for parsed extension data on a glTF object.
///
/// Provides typed access via [get] for registered extensions,
/// and raw JSON fallback via [operator []] for unregistered ones.
class GltfExtensions {
  const GltfExtensions(this._parsed, this._raw);

  final Map<String, Object> _parsed;
  final Map<String, dynamic> _raw;

  /// Gets a typed extension value, or null if not present.
  T? get<T>(GltfExt<T> ext) => _parsed[ext.name] as T?;

  /// Gets raw JSON for an extension by name.
  dynamic operator [](String key) => _raw[key];

  bool get isEmpty => _parsed.isEmpty && _raw.isEmpty;
  bool get isNotEmpty => !isEmpty;
}

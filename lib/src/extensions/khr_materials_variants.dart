import '../types/extensions.dart';
import '../types/indices.dart';

/// Parsed data for the KHR_materials_variants glTF extension.
///
/// At document level, defines named variants (e.g. "Beach", "Midnight").
/// At primitive level, maps variant indices to material indices.
///
/// See [glTF spec: KHR_materials_variants](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_variants).
class KhrMaterialsVariants {
  const KhrMaterialsVariants({this.variants, this.mappings});

  factory KhrMaterialsVariants.fromJson(Map<String, dynamic> json) {
    return KhrMaterialsVariants(
      variants: switch (json['variants']) {
        final List<dynamic> list => list.map((e) {
            final obj = e as Map<String, dynamic>;
            return obj['name'] as String;
          }).toList(),
        _ => null,
      },
      mappings: switch (json['mappings']) {
        final List<dynamic> list =>
          list
              .map(
                (e) =>
                    KhrVariantMapping.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        _ => null,
      },
    );
  }

  /// Named variant definitions (document level).
  final List<String>? variants;

  /// Variant-to-material mappings (primitive level).
  final List<KhrVariantMapping>? mappings;
}

/// Maps a set of variant indices to a material.
class KhrVariantMapping {
  const KhrVariantMapping({
    required this.material,
    required this.variants,
  });

  factory KhrVariantMapping.fromJson(Map<String, dynamic> json) {
    return KhrVariantMapping(
      material: MaterialIdx(json['material'] as int),
      variants: (json['variants'] as List<dynamic>)
          .map((e) => e as int)
          .toList(),
    );
  }

  final MaterialIdx material;
  final List<int> variants;
}

const khrMaterialsVariants = GltfExt<KhrMaterialsVariants>(
  'KHR_materials_variants',
  KhrMaterialsVariants.fromJson,
);

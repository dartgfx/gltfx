import '../types/extensions.dart';

/// Parsed data for the KHR_xmp_json_ld glTF extension.
///
/// At document level, contains XMP metadata packets (JSON-LD).
/// On any object, references a packet by index.
///
/// See [glTF spec: KHR_xmp_json_ld](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_xmp_json_ld).
class KhrXmpJsonLd {
  const KhrXmpJsonLd({this.packets, this.packet});

  factory KhrXmpJsonLd.fromJson(Map<String, dynamic> json) {
    return KhrXmpJsonLd(
      packets: switch (json['packets']) {
        final List<dynamic> list => list
            .map((e) => e as Map<String, dynamic>)
            .toList(),
        _ => null,
      },
      packet: json['packet'] as int?,
    );
  }

  /// XMP metadata packets as JSON-LD objects (document level).
  final List<Map<String, dynamic>>? packets;

  /// Index into the document-level packets array (object level).
  final int? packet;
}

const khrXmpJsonLd = GltfExt<KhrXmpJsonLd>(
  'KHR_xmp_json_ld',
  KhrXmpJsonLd.fromJson,
);

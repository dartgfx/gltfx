import 'dart:typed_data';

import 'package:gpu_types/gpu_types.dart';

import '../extensions/ext_mesh_gpu_instancing.dart';
import '../extensions/ext_texture_webp.dart';
import '../extensions/khr_animation_pointer.dart';
import '../extensions/khr_draco_mesh_compression.dart';
import '../extensions/khr_gaussian_splatting.dart';
import '../extensions/khr_lights_punctual.dart';
import '../extensions/khr_materials_anisotropy.dart';
import '../extensions/khr_materials_clearcoat.dart';
import '../extensions/khr_materials_diffuse_transmission.dart';
import '../extensions/khr_materials_dispersion.dart';
import '../extensions/khr_materials_emissive_strength.dart';
import '../extensions/khr_materials_ior.dart';
import '../extensions/khr_materials_iridescence.dart';
import '../extensions/khr_materials_sheen.dart';
import '../extensions/khr_materials_specular.dart';
import '../extensions/khr_materials_transmission.dart';
import '../extensions/khr_materials_unlit.dart';
import '../extensions/khr_materials_variants.dart';
import '../extensions/khr_materials_volume.dart';
import '../extensions/khr_mesh_quantization.dart';
import '../extensions/khr_meshopt_compression.dart';
import '../extensions/khr_node_visibility.dart';
import '../extensions/khr_texture_basisu.dart';
import '../extensions/khr_texture_transform.dart';
import '../extensions/khr_xmp_json_ld.dart';
import '../model/accessor.dart';
import '../model/animation.dart';
import '../model/buffer.dart';
import '../model/camera.dart';
import '../model/document.dart';
import '../model/material.dart';
import '../model/mesh.dart';
import '../model/node.dart';
import '../model/skin.dart';
import '../model/texture.dart';
import '../types/alpha_mode.dart';
import '../types/animation_path.dart';
import '../types/extensions.dart';
import '../types/indices.dart';
import '../types/interpolation.dart';
import '../types/primitive_mode.dart';
import '../types/transform.dart';

/// Parses glTF JSON into model objects.
///
/// All built-in extensions (KHR_, EXT_) are parsed automatically.
/// Pass additional [GltfExt] descriptors for third-party/vendor extensions.
final class JsonParser {
  JsonParser([List<GltfExt> extraExtensions = const []])
      : _lookup = {
          for (final ext in _builtIn) ext.name: ext,
          for (final ext in extraExtensions) ext.name: ext,
        };

  static const _builtIn = <GltfExt>[
    extMeshGpuInstancing,
    extTextureWebp,
    khrAnimationPointer,
    khrDracoMeshCompression,
    khrGaussianSplatting,
    khrLightsPunctual,
    khrMaterialsAnisotropy,
    khrMaterialsClearcoat,
    khrMaterialsDiffuseTransmission,
    khrMaterialsDispersion,
    khrMaterialsEmissiveStrength,
    khrMaterialsIor,
    khrMaterialsIridescence,
    khrMaterialsSheen,
    khrMaterialsSpecular,
    khrMaterialsTransmission,
    khrMaterialsUnlit,
    khrMaterialsVariants,
    khrMaterialsVolume,
    khrMeshQuantization,
    khrMeshoptCompression,
    khrNodeVisibility,
    khrTextureBasisu,
    khrTextureTransform,
    khrXmpJsonLd,
  ];

  final Map<String, GltfExt> _lookup;

  GltfExtensions? _parseExt(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final parsed = <String, Object>{};
    for (final entry in raw.entries) {
      if (_lookup[entry.key] case final ext?
          when entry.value is Map<String, dynamic>) {
        parsed[entry.key] = ext.parse(entry.value as Map<String, dynamic>);
      }
    }
    return GltfExtensions(parsed, raw);
  }

  /// Parses glTF JSON into a [GlbHeader].
  GlbHeader parse(Map<String, dynamic> json) {
    return GlbHeader(
      asset: _parseAsset(json['asset'] as Map<String, dynamic>),
      buffers: IndexedList(
        _parseBuffers(json['buffers'] as List<dynamic>?),
      ),
      bufferViews: IndexedList(
        _parseBufferViews(json['bufferViews'] as List<dynamic>?),
      ),
      accessors: IndexedList(
        _parseAccessors(json['accessors'] as List<dynamic>?),
      ),
      meshes: IndexedList(_parseMeshes(json['meshes'] as List<dynamic>?)),
      materials: IndexedList(
        _parseMaterials(json['materials'] as List<dynamic>?),
      ),
      textures: IndexedList(
        _parseTextures(json['textures'] as List<dynamic>?),
      ),
      images: IndexedList(
        _parseImages(json['images'] as List<dynamic>?),
      ),
      samplers: IndexedList(
        _parseSamplers(json['samplers'] as List<dynamic>?),
      ),
      nodes: IndexedList(_parseNodes(json['nodes'] as List<dynamic>?)),
      scenes: IndexedList(_parseScenes(json['scenes'] as List<dynamic>?)),
      skins: IndexedList(_parseSkins(json['skins'] as List<dynamic>?)),
      animations: IndexedList(
        _parseAnimations(json['animations'] as List<dynamic>?),
      ),
      cameras: IndexedList(_parseCameras(json['cameras'] as List<dynamic>?)),
      scene: json['scene'] != null ? SceneIdx(json['scene'] as int) : null,
      extensionsUsed: _parseStringList(json['extensionsUsed']),
      extensionsRequired: _parseStringList(json['extensionsRequired']),
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  GltfAsset _parseAsset(Map<String, dynamic> json) {
    return GltfAsset(
      version: json['version'] as String,
      minVersion: json['minVersion'] as String?,
      generator: json['generator'] as String?,
      copyright: json['copyright'] as String?,
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  List<GltfBuffer> _parseBuffers(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfBuffer(
        byteLength: obj['byteLength'] as int,
        uri: obj['uri'] as String?,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfBufferView> _parseBufferViews(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfBufferView(
        buffer: BufferIdx(obj['buffer'] as int),
        byteLength: obj['byteLength'] as int,
        byteOffset: (obj['byteOffset'] as int?) ?? 0,
        byteStride: obj['byteStride'] as int?,
        target: obj['target'] as int?,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfAccessor> _parseAccessors(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfAccessor(
        componentType: _parseComponentType(obj['componentType'] as int),
        count: obj['count'] as int,
        type: _parseAccessorType(obj['type'] as String),
        bufferView: obj['bufferView'] != null
            ? BufferViewIdx(obj['bufferView'] as int)
            : null,
        byteOffset: (obj['byteOffset'] as int?) ?? 0,
        normalized: (obj['normalized'] as bool?) ?? false,
        max: _parseNumList(obj['max']),
        min: _parseNumList(obj['min']),
        sparse: _parseSparse(obj['sparse'] as Map<String, dynamic>?),
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  GltfSparse? _parseSparse(Map<String, dynamic>? json) {
    if (json == null) return null;
    return GltfSparse(
      count: json['count'] as int,
      indices: _parseSparseIndices(json['indices'] as Map<String, dynamic>),
      values: _parseSparseValues(json['values'] as Map<String, dynamic>),
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  GltfSparseIndices _parseSparseIndices(Map<String, dynamic> json) {
    return GltfSparseIndices(
      bufferView: BufferViewIdx(json['bufferView'] as int),
      componentType: _parseComponentType(json['componentType'] as int),
      byteOffset: (json['byteOffset'] as int?) ?? 0,
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  GltfSparseValues _parseSparseValues(Map<String, dynamic> json) {
    return GltfSparseValues(
      bufferView: BufferViewIdx(json['bufferView'] as int),
      byteOffset: (json['byteOffset'] as int?) ?? 0,
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  List<GltfMesh> _parseMeshes(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfMesh(
        primitives: _parsePrimitives(obj['primitives'] as List<dynamic>),
        weights: _parseDoubleList(obj['weights']),
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfPrimitive> _parsePrimitives(List<dynamic> json) {
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfPrimitive(
        attributes: _parseAttributes(obj['attributes'] as Map<String, dynamic>),
        indices:
            obj['indices'] != null ? AccessorIdx(obj['indices'] as int) : null,
        material: obj['material'] != null
            ? MaterialIdx(obj['material'] as int)
            : null,
        mode: PrimitiveMode.fromValue(obj['mode'] as int?),
        targets: _parseMorphTargets(obj['targets'] as List<dynamic>?),
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfMaterial> _parseMaterials(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfMaterial(
        pbrMetallicRoughness: _parsePbrMetallicRoughness(
          obj['pbrMetallicRoughness'] as Map<String, dynamic>?,
        ),
        normalTexture: _parseNormalTextureInfo(
          obj['normalTexture'] as Map<String, dynamic>?,
        ),
        occlusionTexture: _parseOcclusionTextureInfo(
          obj['occlusionTexture'] as Map<String, dynamic>?,
        ),
        emissiveTexture: _parseTextureInfo(
          obj['emissiveTexture'] as Map<String, dynamic>?,
        ),
        emissiveFactor: _parseFloat32List3(obj['emissiveFactor']),
        alphaMode: AlphaMode.fromString(obj['alphaMode'] as String?),
        alphaCutoff: (obj['alphaCutoff'] as num?)?.toDouble() ?? 0.5,
        doubleSided: (obj['doubleSided'] as bool?) ?? false,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  GltfPbrMetallicRoughness? _parsePbrMetallicRoughness(
    Map<String, dynamic>? json,
  ) {
    if (json == null) return null;
    return GltfPbrMetallicRoughness(
      baseColorFactor: _parseFloat32List4(json['baseColorFactor']),
      baseColorTexture: _parseTextureInfo(
        json['baseColorTexture'] as Map<String, dynamic>?,
      ),
      metallicFactor: (json['metallicFactor'] as num?)?.toDouble() ?? 1.0,
      roughnessFactor: (json['roughnessFactor'] as num?)?.toDouble() ?? 1.0,
      metallicRoughnessTexture: _parseTextureInfo(
        json['metallicRoughnessTexture'] as Map<String, dynamic>?,
      ),
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  GltfTextureInfo? _parseTextureInfo(Map<String, dynamic>? json) {
    if (json == null) return null;
    return GltfTextureInfo(
      index: TextureIdx(json['index'] as int),
      texCoord: (json['texCoord'] as int?) ?? 0,
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  GltfNormalTextureInfo? _parseNormalTextureInfo(
    Map<String, dynamic>? json,
  ) {
    if (json == null) return null;
    return GltfNormalTextureInfo(
      index: TextureIdx(json['index'] as int),
      texCoord: (json['texCoord'] as int?) ?? 0,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  GltfOcclusionTextureInfo? _parseOcclusionTextureInfo(
    Map<String, dynamic>? json,
  ) {
    if (json == null) return null;
    return GltfOcclusionTextureInfo(
      index: TextureIdx(json['index'] as int),
      texCoord: (json['texCoord'] as int?) ?? 0,
      strength: (json['strength'] as num?)?.toDouble() ?? 1.0,
      extensions: _parseExt(json['extensions'] as Map<String, dynamic>?),
      extras: json['extras'],
    );
  }

  List<GltfTexture> _parseTextures(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfTexture(
        sampler:
            obj['sampler'] != null ? SamplerIdx(obj['sampler'] as int) : null,
        source: obj['source'] != null ? ImageIdx(obj['source'] as int) : null,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfImage> _parseImages(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfImage(
        uri: obj['uri'] as String?,
        mimeType: obj['mimeType'] as String?,
        bufferView: obj['bufferView'] != null
            ? BufferViewIdx(obj['bufferView'] as int)
            : null,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfSampler> _parseSamplers(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfSampler(
        magFilter: obj['magFilter'] as int?,
        minFilter: obj['minFilter'] as int?,
        wrapS: (obj['wrapS'] as int?) ?? 10497,
        wrapT: (obj['wrapT'] as int?) ?? 10497,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfNode> _parseNodes(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfNode(
        children: (obj['children'] as List<dynamic>?)
                ?.map((i) => NodeIdx(i as int))
                .toList() ??
            const [],
        transform: Transform.fromJson(obj),
        mesh: obj['mesh'] != null ? MeshIdx(obj['mesh'] as int) : null,
        camera: obj['camera'] != null ? CameraIdx(obj['camera'] as int) : null,
        skin: obj['skin'] != null ? SkinIdx(obj['skin'] as int) : null,
        weights: _parseDoubleList(obj['weights']),
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfScene> _parseScenes(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfScene(
        nodes: (obj['nodes'] as List<dynamic>?)
                ?.map((i) => NodeIdx(i as int))
                .toList() ??
            const [],
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfSkin> _parseSkins(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfSkin(
        joints: (obj['joints'] as List<dynamic>)
            .map((i) => NodeIdx(i as int))
            .toList(),
        inverseBindMatrices: obj['inverseBindMatrices'] != null
            ? AccessorIdx(obj['inverseBindMatrices'] as int)
            : null,
        skeleton:
            obj['skeleton'] != null ? NodeIdx(obj['skeleton'] as int) : null,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfAnimation> _parseAnimations(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfAnimation(
        channels: _parseAnimationChannels(obj['channels'] as List<dynamic>),
        samplers: _parseAnimationSamplers(obj['samplers'] as List<dynamic>),
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfAnimationChannel> _parseAnimationChannels(
    List<dynamic> json,
  ) {
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      final target = obj['target'] as Map<String, dynamic>;
      return GltfAnimationChannel(
        samplerIndex: obj['sampler'] as int,
        target: GltfAnimationTarget(
          path: AnimationPath.fromString(target['path'] as String),
          node: target['node'] != null ? NodeIdx(target['node'] as int) : null,
          extensions: _parseExt(target['extensions'] as Map<String, dynamic>?),
          extras: target['extras'],
        ),
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfAnimationSampler> _parseAnimationSamplers(
    List<dynamic> json,
  ) {
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      return GltfAnimationSampler(
        input: AccessorIdx(obj['input'] as int),
        output: AccessorIdx(obj['output'] as int),
        interpolation: Interpolation.fromString(
          obj['interpolation'] as String?,
        ),
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  List<GltfCamera> _parseCameras(List<dynamic>? json) {
    if (json == null) return [];
    return json.map((e) {
      final obj = e as Map<String, dynamic>;
      final type = obj['type'] as String;

      CameraProjection projection;
      switch (type) {
        case 'perspective':
          final p = obj['perspective'] as Map<String, dynamic>;
          projection = PerspectiveProjection(
            yfov: (p['yfov'] as num).toDouble(),
            znear: (p['znear'] as num).toDouble(),
            aspectRatio: (p['aspectRatio'] as num?)?.toDouble(),
            zfar: (p['zfar'] as num?)?.toDouble(),
            extensions: _parseExt(p['extensions'] as Map<String, dynamic>?),
            extras: p['extras'],
          );
        case 'orthographic':
          final o = obj['orthographic'] as Map<String, dynamic>;
          projection = OrthographicProjection(
            xmag: (o['xmag'] as num).toDouble(),
            ymag: (o['ymag'] as num).toDouble(),
            znear: (o['znear'] as num).toDouble(),
            zfar: (o['zfar'] as num).toDouble(),
            extensions: _parseExt(o['extensions'] as Map<String, dynamic>?),
            extras: o['extras'],
          );
        default:
          throw FormatException('Unknown camera type: $type');
      }

      return GltfCamera(
        projection: projection,
        name: obj['name'] as String?,
        extensions: _parseExt(obj['extensions'] as Map<String, dynamic>?),
        extras: obj['extras'],
      );
    }).toList();
  }

  // Helper methods

  static Map<String, AccessorIdx> _parseAttributes(Map<String, dynamic> json) {
    return json.map((k, v) => MapEntry(k, AccessorIdx(v as int)));
  }

  static List<Map<String, AccessorIdx>>? _parseMorphTargets(
    List<dynamic>? json,
  ) {
    if (json == null) return null;
    return json.map((e) {
      return _parseAttributes(e as Map<String, dynamic>);
    }).toList();
  }

  static List<String> _parseStringList(Object? json) {
    if (json == null) return const [];
    return (json as List<dynamic>).cast<String>();
  }

  static List<num>? _parseNumList(Object? json) {
    if (json == null) return null;
    return (json as List<dynamic>).map((e) => e as num).toList();
  }

  static List<double>? _parseDoubleList(Object? json) {
    if (json == null) return null;
    return (json as List<dynamic>).map((e) => (e as num).toDouble()).toList();
  }

  static Float32List? _parseFloat32List3(Object? json) {
    if (json == null) return null;
    final list = json as List<dynamic>;
    final result = Float32List(3);
    for (var i = 0; i < 3; i++) {
      result[i] = (list[i] as num).toDouble();
    }
    return result;
  }

  static Float32List? _parseFloat32List4(Object? json) {
    if (json == null) return null;
    final list = json as List<dynamic>;
    final result = Float32List(4);
    for (var i = 0; i < 4; i++) {
      result[i] = (list[i] as num).toDouble();
    }
    return result;
  }

  static GpuType _parseAccessorType(String type) => switch (type) {
        'SCALAR' => const GpuF32(),
        'VEC2' => const GpuVec2(),
        'VEC3' => const GpuVec3(),
        'VEC4' => const GpuVec4(),
        'MAT2' => const GpuMat2(),
        'MAT3' => const GpuMat3(),
        'MAT4' => const GpuMat4(),
        _ => throw ArgumentError('Unknown accessor type: $type'),
      };

  static GpuScalar _parseComponentType(int value) => switch (value) {
        5120 => const GpuI8(),
        5121 => const GpuU8(),
        5122 => const GpuI16(),
        5123 => const GpuU16(),
        5125 => const GpuU32(),
        5126 => const GpuF32(),
        _ => throw ArgumentError('Unknown component type: $value'),
      };
}

import 'dart:typed_data';

import '../types/extensions.dart';
import '../types/indices.dart';
import 'accessor.dart';
import 'animation.dart';
import 'buffer.dart';
import 'camera.dart';
import 'material.dart';
import 'mesh.dart';
import 'node.dart';
import 'skin.dart';
import 'texture.dart';

/// Parsed glTF structure
class GlbHeader {
  GlbHeader({
    required this.asset,
    required this.buffers,
    required this.bufferViews,
    required this.accessors,
    required this.meshes,
    required this.materials,
    required this.textures,
    required this.images,
    required this.samplers,
    required this.nodes,
    required this.scenes,
    required this.skins,
    required this.animations,
    required this.cameras,
    this.scene,
    this.extensionsUsed = const [],
    this.extensionsRequired = const [],
    this.extensions,
    this.extras,
  });

  /// Asset information (version, generator, etc.).
  final GltfAsset asset;

  /// Buffer metadata
  final IndexedList<GltfBuffer, BufferIdx> buffers;

  /// Views into buffers.
  final IndexedList<GltfBufferView, BufferViewIdx> bufferViews;

  /// Typed views into buffer data.
  final IndexedList<GltfAccessor, AccessorIdx> accessors;

  /// Mesh geometry and primitives.
  final IndexedList<GltfMesh, MeshIdx> meshes;

  /// Material definitions.
  final IndexedList<GltfMaterial, MaterialIdx> materials;

  /// Texture references.
  final IndexedList<GltfTexture, TextureIdx> textures;

  /// Image metadata.
  final IndexedList<GltfImage, ImageIdx> images;

  /// Texture samplers.
  final IndexedList<GltfSampler, SamplerIdx> samplers;

  /// Scene graph nodes.
  final IndexedList<GltfNode, NodeIdx> nodes;

  /// Scene definitions.
  final IndexedList<GltfScene, SceneIdx> scenes;

  /// Skeleton skins for animation.
  final IndexedList<GltfSkin, SkinIdx> skins;

  /// Animation definitions.
  final IndexedList<GltfAnimation, AnimationIdx> animations;

  /// Camera definitions.
  final IndexedList<GltfCamera, CameraIdx> cameras;

  /// Default scene index.
  final SceneIdx? scene;

  /// Names of glTF extensions used in this asset.
  final List<String> extensionsUsed;

  /// Names of glTF extensions required to properly load this asset.
  final List<String> extensionsRequired;

  /// Extension data (preserved as raw JSON).
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  /// Returns the default scene or the first scene if no default is specified.
  GltfScene? get defaultScene {
    if (scene != null && scene!.isValid) {
      return scenes[scene!];
    }
    return scenes.isNotEmpty ? scenes.first : null;
  }
}

/// A complete glTF document with resolved binary data.
final class GltfDocument extends GlbHeader {
  GltfDocument({
    required super.asset,
    required super.buffers,
    required super.bufferViews,
    required super.accessors,
    required super.meshes,
    required super.materials,
    required super.textures,
    required super.images,
    required super.samplers,
    required super.nodes,
    required super.scenes,
    required super.skins,
    required super.animations,
    required super.cameras,
    required this.bufferData,
    required this.imageData,
    super.scene,
    super.extensionsUsed,
    super.extensionsRequired,
    super.extensions,
    super.extras,
  });

  /// Creates a [GltfDocument] from a [GlbHeader] and resolved data.
  factory GltfDocument.fromHeader(
    GlbHeader header, {
    required IndexedList<Uint8List, BufferIdx> bufferData,
    required IndexedList<Uint8List?, ImageIdx> imageData,
  }) {
    return GltfDocument(
      asset: header.asset,
      buffers: header.buffers,
      bufferViews: header.bufferViews,
      accessors: header.accessors,
      meshes: header.meshes,
      materials: header.materials,
      textures: header.textures,
      images: header.images,
      samplers: header.samplers,
      nodes: header.nodes,
      scenes: header.scenes,
      skins: header.skins,
      animations: header.animations,
      cameras: header.cameras,
      bufferData: bufferData,
      imageData: imageData,
      scene: header.scene,
      extensionsUsed: header.extensionsUsed,
      extensionsRequired: header.extensionsRequired,
      extensions: header.extensions,
      extras: header.extras,
    );
  }

  /// Loaded buffer data, indexed by [BufferIdx].
  final IndexedList<Uint8List, BufferIdx> bufferData;

  /// Resolved image data, indexed by [ImageIdx].
  /// Null entries indicate images that could not be resolved.
  final IndexedList<Uint8List?, ImageIdx> imageData;
}

/// glTF asset metadata.
final class GltfAsset {
  const GltfAsset({
    required this.version,
    this.minVersion,
    this.generator,
    this.copyright,
    this.extensions,
    this.extras,
  });

  /// glTF version (required, e.g., "2.0").
  final String version;

  /// Minimum glTF version required.
  final String? minVersion;

  /// Tool that generated this file.
  final String? generator;

  /// Copyright information.
  final String? copyright;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfAsset(version: $version, generator: $generator)';
}

/// A typed list that can be accessed by type-safe indices.
///
/// Provides compile-time safety when accessing document arrays with
/// their corresponding index types. Extension types are erased at runtime,
/// so the index is cast to int directly.
final class IndexedList<T, I> {
  IndexedList(this._items);

  factory IndexedList.empty() => IndexedList<T, I>(const []);

  final List<T> _items;

  /// Number of items in the list.
  int get length => _items.length;

  /// Whether the list is empty.
  bool get isEmpty => _items.isEmpty;

  /// Whether the list is not empty.
  bool get isNotEmpty => _items.isNotEmpty;

  /// First item in the list.
  T get first => _items.first;

  /// Last item in the list.
  T get last => _items.last;

  /// Gets the underlying list (for iteration).
  List<T> get items => _items;

  /// Accesses an item by its typed index.
  T operator [](I index) => _items[index as int];

  /// Returns an item if the index is valid, otherwise null.
  T? getOrNull(I index) {
    final i = index as int;
    if (i < 0 || i >= _items.length) return null;
    return _items[i];
  }

  /// Iterates over all items.
  Iterable<T> get values => _items;

  /// Iterates over all items with their indices.
  Iterable<(int, T)> get indexed => _items.indexed;
}

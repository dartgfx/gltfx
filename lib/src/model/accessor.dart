import 'dart:typed_data';

import 'package:gpu_types/gpu_types.dart';

import '../types/extensions.dart';
import '../types/indices.dart';

/// A typed view into a buffer view.
///
/// Accessors define how to interpret binary data as typed arrays of
/// scalars, vectors, or matrices. They can optionally be sparse.
final class GltfAccessor {
  GltfAccessor({
    required this.componentType,
    required this.count,
    required this.type,
    this.bufferView,
    this.byteOffset = 0,
    this.normalized = false,
    this.max,
    this.min,
    this.sparse,
    this.name,
    this.extensions,
    this.extras,
  });

  /// Data type of each component.
  final GpuScalar componentType;

  /// Number of elements in this accessor.
  final int count;

  /// Type of each element (scalar, vector, matrix).
  final GpuType type;

  /// Index of the buffer view containing the data.
  final BufferViewIdx? bufferView;

  /// Byte offset into the buffer view.
  final int byteOffset;

  /// Whether integer values should be normalized to [0,1] or [-1,1].
  final bool normalized;

  /// Maximum value for each component.
  final List<num>? max;

  /// Minimum value for each component.
  final List<num>? min;

  /// Sparse storage for partially-populated accessors.
  final GltfSparse? sparse;

  /// Optional name for debugging.
  final String? name;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  /// Number of bytes per element (accounting for matrix padding if needed).
  int get elementByteSize {
    final baseSize = componentType.bytesPerElement * type.elementCount;
    if (type.columnCount == 1) return baseSize;

    // Matrices require column alignment for non-4-byte types
    if (componentType.bytesPerElement < 4) {
      final rowCount = type.elementCount ~/ type.columnCount;
      final paddedRowBytes = _alignTo4(rowCount * componentType.bytesPerElement);
      return paddedRowBytes * type.columnCount;
    }
    return baseSize;
  }

  int _alignTo4(int bytes) => (bytes + 3) & ~3;

  /// Cached decoded data.
  TypedData? cache;

  @override
  String toString() =>
      'GltfAccessor($type<$componentType> x$count, view: $bufferView)';
}

/// Sparse storage for accessor data.
///
/// Allows efficient storage when most values are zero or the same default.
final class GltfSparse {
  const GltfSparse({
    required this.count,
    required this.indices,
    required this.values,
    this.extensions,
    this.extras,
  });

  /// Number of sparse entries.
  final int count;

  /// Indices of non-default values.
  final GltfSparseIndices indices;

  /// The actual non-default values.
  final GltfSparseValues values;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;

  @override
  String toString() => 'GltfSparse(count: $count)';
}

/// Indices for sparse accessor data.
final class GltfSparseIndices {
  const GltfSparseIndices({
    required this.bufferView,
    required this.componentType,
    this.byteOffset = 0,
    this.extensions,
    this.extras,
  });

  /// Buffer view containing index data.
  final BufferViewIdx bufferView;

  /// Component type for indices (must be unsigned integer).
  final GpuScalar componentType;

  /// Byte offset into the buffer view.
  final int byteOffset;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

/// Values for sparse accessor data.
final class GltfSparseValues {
  const GltfSparseValues({
    required this.bufferView,
    this.byteOffset = 0,
    this.extensions,
    this.extras,
  });

  /// Buffer view containing value data.
  final BufferViewIdx bufferView;

  /// Byte offset into the buffer view.
  final int byteOffset;

  /// Extension data.
  final GltfExtensions? extensions;

  /// Extra application-specific data.
  final Object? extras;
}

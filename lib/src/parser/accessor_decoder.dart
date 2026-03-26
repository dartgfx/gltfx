import 'dart:typed_data';

import 'package:gpu_types/gpu_types.dart';

import '../model/accessor.dart';
import '../model/document.dart';
import '../types/indices.dart';

/// Decodes accessor data from buffers.
///
/// Handles all component types, normalization, sparse accessors,
/// interleaved data (byteStride), and matrix column alignment.
final class AccessorDecoder {
  const AccessorDecoder._();

  /// Decodes an accessor's data as a typed list.
  ///
  /// Returns the appropriate TypedData based on component type:
  /// - GpuF32: Float32List
  /// - GpuU32: Uint32List
  /// - GpuU16: Uint16List
  /// - GpuU8: Uint8List
  /// - GpuI16: Int16List
  /// - GpuI8: Int8List
  ///
  /// If `normalized` is true, integer types are converted to Float32List
  /// in the range [-1, 1] (signed) or [0, 1] (unsigned).
  static TypedData decode(GltfDocument doc, AccessorIdx accessorIdx) {
    final accessor = doc.accessors[accessorIdx];

    // Return cached data if available
    if (accessor.cache != null) {
      return accessor.cache!;
    }

    final elementCount = accessor.type.elementCount;
    final count = accessor.count;
    final totalComponents = count * elementCount;

    TypedData result;
    bool isView;

    if (accessor.bufferView == null) {
      // No buffer view - return zeros (sparse accessor with no base data)
      result = _createZeroBuffer(accessor.componentType, totalComponents);
      isView = false;
    } else {
      (result, isView) = _decodeFromBufferView(doc, accessor, totalComponents);
    }

    // Apply sparse data if present
    if (accessor.sparse != null) {
      result = _applySparse(doc, accessor, result, isView: isView);
    }

    // Normalize if needed
    if (accessor.normalized && accessor.componentType is! GpuF32) {
      result = _normalize(result, accessor.componentType);
    }

    // Cache and return
    accessor.cache = result;
    return result;
  }

  /// Decodes as Float32List, converting if necessary.
  static Float32List decodeAsFloat32(
    GltfDocument doc,
    AccessorIdx accessorIdx,
  ) {
    final data = decode(doc, accessorIdx);
    if (data is Float32List) return data;

    // Convert to float
    final accessor = doc.accessors[accessorIdx];
    final length = accessor.count * accessor.type.elementCount;
    final result = Float32List(length);

    switch (data) {
      case final Uint8List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i].toDouble();
        }
      case final Int8List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i].toDouble();
        }
      case final Uint16List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i].toDouble();
        }
      case final Int16List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i].toDouble();
        }
      case final Uint32List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i].toDouble();
        }
    }

    return result;
  }

  /// Decodes as Uint16List (for indices).
  static Uint16List decodeAsUint16(GltfDocument doc, AccessorIdx accessorIdx) {
    final data = decode(doc, accessorIdx);
    if (data is Uint16List) return data;

    final accessor = doc.accessors[accessorIdx];
    final length = accessor.count * accessor.type.elementCount;
    final result = Uint16List(length);

    switch (data) {
      case final Uint8List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i];
        }
      case final Uint32List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i];
        }
      default:
        throw StateError('Cannot convert ${data.runtimeType} to Uint16List');
    }

    return result;
  }

  /// Decodes as Uint32List (for indices).
  static Uint32List decodeAsUint32(GltfDocument doc, AccessorIdx accessorIdx) {
    final data = decode(doc, accessorIdx);
    if (data is Uint32List) return data;

    final accessor = doc.accessors[accessorIdx];
    final length = accessor.count * accessor.type.elementCount;
    final result = Uint32List(length);

    switch (data) {
      case final Uint8List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i];
        }
      case final Uint16List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i];
        }
      default:
        throw StateError('Cannot convert ${data.runtimeType} to Uint32List');
    }

    return result;
  }

  /// Returns (data, isView) — isView is true when data shares buffer memory.
  static (TypedData, bool) _decodeFromBufferView(
    GltfDocument doc,
    GltfAccessor accessor,
    int totalComponents,
  ) {
    final bufferView = doc.bufferViews[accessor.bufferView!];
    final bufferData = doc.bufferData[bufferView.buffer];

    final byteOffset = bufferView.byteOffset + accessor.byteOffset;
    final componentType = accessor.componentType;
    final componentSize = componentType.bytesPerElement;

    // Check for interleaved data or matrix alignment
    final stride = bufferView.byteStride;
    final isMatrix = accessor.type.columnCount > 1;
    final needsSpecialHandling =
        stride != null || (isMatrix && componentSize < 4);

    if (!needsSpecialHandling) {
      // Fast path: contiguous data, create view (shared memory)
      return (
        _createTypedView(
          bufferData,
          byteOffset,
          totalComponents,
          componentType,
        ),
        true
      );
    }

    // Slow path: copy with stride or matrix alignment (owned allocation)
    return (
      _decodeWithStride(
        bufferData,
        byteOffset,
        accessor.count,
        accessor.type,
        componentType,
        stride,
      ),
      false
    );
  }

  static TypedData _createTypedView(
    Uint8List buffer,
    int byteOffset,
    int count,
    GpuScalar type,
  ) {
    return switch (type) {
      GpuF32() => Float32List.view(
          buffer.buffer,
          buffer.offsetInBytes + byteOffset,
          count,
        ),
      GpuU32() => Uint32List.view(
          buffer.buffer,
          buffer.offsetInBytes + byteOffset,
          count,
        ),
      GpuU16() => Uint16List.view(
          buffer.buffer,
          buffer.offsetInBytes + byteOffset,
          count,
        ),
      GpuU8() => Uint8List.view(
          buffer.buffer,
          buffer.offsetInBytes + byteOffset,
          count,
        ),
      GpuI16() => Int16List.view(
          buffer.buffer,
          buffer.offsetInBytes + byteOffset,
          count,
        ),
      GpuI8() => Int8List.view(
          buffer.buffer,
          buffer.offsetInBytes + byteOffset,
          count,
        ),
      _ => throw StateError('Unsupported component type: $type'),
    };
  }

  static TypedData _decodeWithStride(
    Uint8List buffer,
    int byteOffset,
    int elementCount,
    GpuType accessorType,
    GpuScalar componentType,
    int? stride,
  ) {
    final componentCount = accessorType.elementCount;
    final componentSize = componentType.bytesPerElement;
    final totalComponents = elementCount * componentCount;

    final result = _createBuffer(componentType, totalComponents);
    final byteData = ByteData.view(buffer.buffer, buffer.offsetInBytes);

    // Calculate effective stride
    final columnCount = accessorType.columnCount;
    final rowCount = componentCount ~/ columnCount;

    int effectiveStride;
    if (stride != null) {
      effectiveStride = stride;
    } else if (columnCount > 1 && componentSize < 4) {
      // Matrix with non-4-byte components needs column alignment
      final paddedRowBytes = _alignTo4(rowCount * componentSize);
      effectiveStride = paddedRowBytes * columnCount;
    } else {
      effectiveStride = componentCount * componentSize;
    }

    var srcOffset = byteOffset;
    var dstIndex = 0;

    for (var element = 0; element < elementCount; element++) {
      if (columnCount == 1) {
        // Scalar or vector - read components sequentially
        for (var c = 0; c < componentCount; c++) {
          _setComponent(
            result,
            dstIndex++,
            _readComponent(
              byteData,
              srcOffset + c * componentSize,
              componentType,
            ),
            componentType,
          );
        }
      } else {
        // Matrix - handle column alignment
        final paddedRowBytes = componentSize < 4
            ? _alignTo4(rowCount * componentSize)
            : rowCount * componentSize;

        for (var col = 0; col < columnCount; col++) {
          for (var row = 0; row < rowCount; row++) {
            final componentOffset =
                srcOffset + col * paddedRowBytes + row * componentSize;
            _setComponent(
              result,
              dstIndex++,
              _readComponent(byteData, componentOffset, componentType),
              componentType,
            );
          }
        }
      }
      srcOffset += effectiveStride;
    }

    return result;
  }

  static num _readComponent(ByteData data, int offset, GpuScalar type) {
    return switch (type) {
      GpuF32() => data.getFloat32(offset, Endian.little),
      GpuU32() => data.getUint32(offset, Endian.little),
      GpuU16() => data.getUint16(offset, Endian.little),
      GpuU8() => data.getUint8(offset),
      GpuI16() => data.getInt16(offset, Endian.little),
      GpuI8() => data.getInt8(offset),
      _ => throw StateError('Unsupported component type: $type'),
    };
  }

  static void _setComponent(
    TypedData data,
    int index,
    num value,
    GpuScalar type,
  ) {
    switch (data) {
      case final Float32List list:
        list[index] = value.toDouble();
      case final Uint32List list:
        list[index] = value.toInt();
      case final Uint16List list:
        list[index] = value.toInt();
      case final Uint8List list:
        list[index] = value.toInt();
      case final Int16List list:
        list[index] = value.toInt();
      case final Int8List list:
        list[index] = value.toInt();
    }
  }

  static TypedData _createBuffer(GpuScalar type, int count) {
    return switch (type) {
      GpuF32() => Float32List(count),
      GpuU32() => Uint32List(count),
      GpuU16() => Uint16List(count),
      GpuU8() => Uint8List(count),
      GpuI16() => Int16List(count),
      GpuI8() => Int8List(count),
      _ => throw StateError('Unsupported component type: $type'),
    };
  }

  static TypedData _createZeroBuffer(GpuScalar type, int count) {
    return _createBuffer(type, count);
  }

  static TypedData _applySparse(
    GltfDocument doc,
    GltfAccessor accessor,
    TypedData baseData, {
    required bool isView,
  }) {
    final sparse = accessor.sparse!;
    final componentCount = accessor.type.elementCount;

    // Decode sparse indices
    final indicesInfo = sparse.indices;
    final indicesView = doc.bufferViews[indicesInfo.bufferView];
    final indicesBuffer = doc.bufferData[indicesView.buffer];
    final indicesOffset = indicesView.byteOffset + indicesInfo.byteOffset;
    final indicesData = ByteData.view(
      indicesBuffer.buffer,
      indicesBuffer.offsetInBytes + indicesOffset,
    );

    // Decode sparse values
    final valuesInfo = sparse.values;
    final valuesView = doc.bufferViews[valuesInfo.bufferView];
    final valuesBuffer = doc.bufferData[valuesView.buffer];
    final valuesOffset = valuesView.byteOffset + valuesInfo.byteOffset;

    // Only copy when base data is a view into shared buffer memory
    final result =
        isView ? _ensureMutable(baseData, accessor.componentType) : baseData;

    for (var i = 0; i < sparse.count; i++) {
      // Read sparse index
      final sparseIndex = switch (indicesInfo.componentType) {
        GpuU32() => indicesData.getUint32(
            i * 4,
            Endian.little,
          ),
        GpuU16() => indicesData.getUint16(
            i * 2,
            Endian.little,
          ),
        GpuU8() => indicesData.getUint8(i),
        _ => throw StateError('Invalid sparse index type'),
      };

      // Read and write sparse values
      final dstStart = sparseIndex * componentCount;
      final srcStart =
          i * componentCount * accessor.componentType.bytesPerElement;
      final valuesData = ByteData.view(
        valuesBuffer.buffer,
        valuesBuffer.offsetInBytes + valuesOffset + srcStart,
      );

      for (var c = 0; c < componentCount; c++) {
        final value = _readComponent(
          valuesData,
          c * accessor.componentType.bytesPerElement,
          accessor.componentType,
        );
        _setComponent(result, dstStart + c, value, accessor.componentType);
      }
    }

    return result;
  }

  static TypedData _ensureMutable(TypedData data, GpuScalar type) {
    // TypedList views from buffer might share memory, so copy
    return switch (data) {
      final Float32List list => Float32List.fromList(list),
      final Uint32List list => Uint32List.fromList(list),
      final Uint16List list => Uint16List.fromList(list),
      final Uint8List list => Uint8List.fromList(list),
      final Int16List list => Int16List.fromList(list),
      final Int8List list => Int8List.fromList(list),
      _ => throw StateError('Unknown typed data: ${data.runtimeType}'),
    };
  }

  static Float32List _normalize(TypedData data, GpuScalar type) {
    final length = switch (data) {
      final List list => list.length,
      _ => throw StateError('Unknown typed data'),
    };
    final result = Float32List(length);

    switch (data) {
      case final Uint8List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i] / 255.0;
        }
      case final Int8List list:
        for (var i = 0; i < length; i++) {
          // max(value / 127, -1.0)
          result[i] = (list[i] / 127.0).clamp(-1.0, 1.0);
        }
      case final Uint16List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i] / 65535.0;
        }
      case final Int16List list:
        for (var i = 0; i < length; i++) {
          // max(value / 32767, -1.0)
          result[i] = (list[i] / 32767.0).clamp(-1.0, 1.0);
        }
      case final Uint32List list:
        for (var i = 0; i < length; i++) {
          result[i] = list[i] / 4294967295.0;
        }
    }

    return result;
  }

  static int _alignTo4(int bytes) => (bytes + 3) & ~3;
}

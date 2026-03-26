import 'dart:typed_data';

import '../model/document.dart';
import '../model/mesh.dart';
import '../parser/accessor_decoder.dart';

/// Extension methods for convenient primitive data access.
extension GltfPrimitiveHelpers on GltfPrimitive {
  /// Gets position data as Float32List [x, y, z, ...].
  Float32List? getPositions(GltfDocument doc) {
    final pos = position;
    if (pos == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, pos);
  }

  /// Gets normal data as Float32List [nx, ny, nz, ...].
  Float32List? getNormals(GltfDocument doc) {
    final norm = normal;
    if (norm == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, norm);
  }

  /// Gets tangent data as Float32List [tx, ty, tz, tw, ...].
  Float32List? getTangents(GltfDocument doc) {
    final tan = tangent;
    if (tan == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, tan);
  }

  /// Gets first texture coordinate set as Float32List [u, v, ...].
  Float32List? getTexCoord0(GltfDocument doc) {
    final tc = texcoord0;
    if (tc == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, tc);
  }

  /// Gets second texture coordinate set as Float32List [u, v, ...].
  Float32List? getTexCoord1(GltfDocument doc) {
    final tc = texcoord1;
    if (tc == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, tc);
  }

  /// Gets vertex colors as Float32List [r, g, b, a, ...] or [r, g, b, ...].
  Float32List? getColors0(GltfDocument doc) {
    final col = color0;
    if (col == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, col);
  }

  /// Gets joint indices as Uint16List [j0, j1, j2, j3, ...].
  Uint16List? getJoints0(GltfDocument doc) {
    final joints = joints0;
    if (joints == null) return null;
    return AccessorDecoder.decodeAsUint16(doc, joints);
  }

  /// Gets joint weights as Float32List [w0, w1, w2, w3, ...].
  Float32List? getWeights0(GltfDocument doc) {
    final weights = weights0;
    if (weights == null) return null;
    return AccessorDecoder.decodeAsFloat32(doc, weights);
  }

  /// Gets indices as Uint16List.
  Uint16List? getIndicesAsUint16(GltfDocument doc) {
    final idx = indices;
    if (idx == null) return null;
    return AccessorDecoder.decodeAsUint16(doc, idx);
  }

  /// Gets indices as Uint32List.
  Uint32List? getIndicesAsUint32(GltfDocument doc) {
    final idx = indices;
    if (idx == null) return null;
    return AccessorDecoder.decodeAsUint32(doc, idx);
  }

  /// Gets the vertex count (from POSITION accessor).
  int? getVertexCount(GltfDocument doc) {
    final pos = position;
    if (pos == null) return null;
    return doc.accessors[pos].count;
  }

  /// Gets the index count.
  int? getIndexCount(GltfDocument doc) {
    final idx = indices;
    if (idx == null) return null;
    return doc.accessors[idx].count;
  }
}

import 'dart:typed_data';

import '../model/document.dart';
import '../model/skin.dart';
import '../parser/accessor_decoder.dart';

/// Extension methods for convenient skin data access.
extension GltfSkinHelpers on GltfSkin {
  /// Gets the inverse bind matrices as Float32List (16 floats per joint).
  ///
  /// If no inverse bind matrices are specified, returns identity matrices.
  Float32List getInverseBindMatrices(GltfDocument doc) {
    final ibm = inverseBindMatrices;
    if (ibm == null) {
      // Return identity matrices for all joints
      final result = Float32List(joints.length * 16);
      for (var i = 0; i < joints.length; i++) {
        final offset = i * 16;
        // Column-major identity matrix
        result[offset + 0] = 1.0;
        result[offset + 5] = 1.0;
        result[offset + 10] = 1.0;
        result[offset + 15] = 1.0;
      }
      return result;
    }
    return AccessorDecoder.decodeAsFloat32(doc, ibm);
  }

  /// Gets the number of joints in this skin.
  int get jointCount => joints.length;
}

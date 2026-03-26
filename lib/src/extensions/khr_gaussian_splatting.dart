import '../types/extensions.dart';

/// Parsed data for the KHR_gaussian_splatting glTF extension.
///
/// Describes gaussian splat rendering parameters for 3D gaussian
/// splatting scenes stored in glTF meshes.
///
/// See [glTF spec: KHR_gaussian_splatting](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_gaussian_splatting).
class KhrGaussianSplatting {
  const KhrGaussianSplatting({
    required this.kernel,
    required this.colorSpace,
    this.projection = 'perspective',
    this.sortingMethod = 'cameraDistance',
  });

  factory KhrGaussianSplatting.fromJson(Map<String, dynamic> json) {
    return KhrGaussianSplatting(
      kernel: json['kernel'] as String,
      colorSpace: json['colorSpace'] as String,
      projection: (json['projection'] as String?) ?? 'perspective',
      sortingMethod: (json['sortingMethod'] as String?) ?? 'cameraDistance',
    );
  }

  /// Required. Kernel type (e.g. "ellipse").
  final String kernel;

  /// Required. Color space (e.g. "srgb_rec709_display", "lin_rec709_display").
  final String colorSpace;

  final String projection;
  final String sortingMethod;
}

const khrGaussianSplatting = GltfExt<KhrGaussianSplatting>(
  'KHR_gaussian_splatting',
  KhrGaussianSplatting.fromJson,
);

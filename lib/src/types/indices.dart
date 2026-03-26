/// Type-safe indices for glTF document arrays.
///
/// Extension types provide compile-time safety without runtime overhead,
/// preventing accidental mixing of different index types.
library;

extension type const AccessorIdx(int value) {
  static const none = AccessorIdx(-1);
  bool get isValid => value >= 0;
}

extension type const BufferIdx(int value) {
  static const none = BufferIdx(-1);
  bool get isValid => value >= 0;
}

extension type const BufferViewIdx(int value) {
  static const none = BufferViewIdx(-1);
  bool get isValid => value >= 0;
}

extension type const CameraIdx(int value) {
  static const none = CameraIdx(-1);
  bool get isValid => value >= 0;
}

extension type const ImageIdx(int value) {
  static const none = ImageIdx(-1);
  bool get isValid => value >= 0;
}

extension type const MaterialIdx(int value) {
  static const none = MaterialIdx(-1);
  bool get isValid => value >= 0;
}

extension type const MeshIdx(int value) {
  static const none = MeshIdx(-1);
  bool get isValid => value >= 0;
}

extension type const NodeIdx(int value) {
  static const none = NodeIdx(-1);
  bool get isValid => value >= 0;
}

extension type const SamplerIdx(int value) {
  static const none = SamplerIdx(-1);
  bool get isValid => value >= 0;
}

extension type const SceneIdx(int value) {
  static const none = SceneIdx(-1);
  bool get isValid => value >= 0;
}

extension type const SkinIdx(int value) {
  static const none = SkinIdx(-1);
  bool get isValid => value >= 0;
}

extension type const TextureIdx(int value) {
  static const none = TextureIdx(-1);
  bool get isValid => value >= 0;
}

extension type const AnimationIdx(int value) {
  static const none = AnimationIdx(-1);
  bool get isValid => value >= 0;
}

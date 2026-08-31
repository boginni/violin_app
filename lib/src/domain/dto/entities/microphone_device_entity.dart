class MicrophoneDeviceEntity {
  const MicrophoneDeviceEntity({
    required this.id,
    required this.label,
  });

  final String id;

  final String label;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MicrophoneDeviceEntity &&
        other.id == id &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(id, label);
}

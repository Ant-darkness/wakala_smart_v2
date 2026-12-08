class OnboardingProfile {
  OnboardingProfile({
    required Map<String, dynamic> data,
    required this.isComplete,
    this.completedAt,
  }) : data = Map<String, dynamic>.unmodifiable(data);

  /// Profile fields received from or submitted to the backend.
  ///
  /// The map remains flexible until the backend profile schema is confirmed.
  final Map<String, dynamic> data;

  final bool isComplete;
  final DateTime? completedAt;

  OnboardingProfile copyWith({
    Map<String, dynamic>? data,
    bool? isComplete,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return OnboardingProfile(
      data: data ?? this.data,
      isComplete: isComplete ?? this.isComplete,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  @override
  String toString() {
    return 'OnboardingProfile('
        'isComplete: $isComplete, '
        'completedAt: $completedAt, '
        'dataKeys: ${data.keys.toList()})';
  }
}

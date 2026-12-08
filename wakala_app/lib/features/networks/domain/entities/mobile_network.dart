class MobileNetwork {
  const MobileNetwork({
    required this.id,
    required this.name,
    required this.code,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String code;
  final bool isActive;

  MobileNetwork copyWith({
    String? id,
    String? name,
    String? code,
    bool? isActive,
  }) {
    return MobileNetwork(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'MobileNetwork('
        'id: $id, '
        'name: $name, '
        'code: $code, '
        'isActive: $isActive'
        ')';
  }
}

class Category {
  final int? id;
  final String name;
  final int iconCode;
  final int colorVal;
  final bool isIncome;

  Category({
    this.id,
    required this.name,
    required this.iconCode,
    required this.colorVal,
    required this.isIncome,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_code': iconCode,
      'color_val': colorVal,
      'is_income': isIncome ? 1 : 0,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      iconCode: map['icon_code'] as int,
      colorVal: map['color_val'] as int,
      isIncome: (map['is_income'] as int) == 1,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

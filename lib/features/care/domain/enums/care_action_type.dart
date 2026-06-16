enum CareActionType {
  watered(1, 'Tưới nước'),
  fertilized(2, 'Bón phân'),
  repotted(3, 'Thay chậu'),
  pruned(4, 'Tỉa cành'),
  inspected(5, 'Kiểm tra');

  final int value;
  final String label;

  const CareActionType(this.value, this.label);

  static CareActionType fromValue(int value) {
    return CareActionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CareActionType.inspected,
    );
  }

  static CareActionType fromName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('water')) return CareActionType.watered;
    if (lower.contains('fertiliz')) return CareActionType.fertilized;
    if (lower.contains('repott')) return CareActionType.repotted;
    if (lower.contains('prun')) return CareActionType.pruned;
    return CareActionType.inspected;
  }
}

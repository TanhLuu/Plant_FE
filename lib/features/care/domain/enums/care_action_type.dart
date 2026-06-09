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
}

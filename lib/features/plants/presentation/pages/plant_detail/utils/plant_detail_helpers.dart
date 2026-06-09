import 'package:flutter/material.dart';
import 'package:plant_care_flutter/features/symptom/domain/entities/symptom_entity.dart';

String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

String formatDateTime(DateTime date) {
  return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}

Color getHealthColor(int health) {
  if (health >= 80) return Colors.green;
  if (health >= 50) return Colors.orange;
  return Colors.red;
}

String getHealthDescription(int health) {
  if (health >= 80) return 'Cây khỏe mạnh';
  if (health >= 50) return 'Cây cần được chú ý';
  return 'Cây cần chăm sóc khẩn cấp';
}

Color getSeverityColor(SeverityLevel? level) {
  switch (level) {
    case SeverityLevel.severe:
      return Colors.red;
    case SeverityLevel.moderate:
      return Colors.orange;
    case SeverityLevel.mild:
      return Colors.green;
    default:
      return Colors.grey;
  }
}

String getSeverityLabel(SeverityLevel? level) {
  switch (level) {
    case SeverityLevel.severe:
      return 'Nghiêm trọng';
    case SeverityLevel.moderate:
      return 'Trung bình';
    case SeverityLevel.mild:
      return 'Nhẹ';
    default:
      return 'Không rõ';
  }
}

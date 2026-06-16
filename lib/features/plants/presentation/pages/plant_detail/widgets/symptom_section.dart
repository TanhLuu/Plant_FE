import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plant_care_flutter/features/plants/domain/entities/plant_entity.dart';
import 'package:plant_care_flutter/features/symptom/domain/entities/symptom_entity.dart';
import 'package:plant_care_flutter/features/symptom/presentation/bloc/symptom_bloc.dart';

import '../sheets/edit_symptom_sheet.dart';
import '../utils/plant_detail_helpers.dart';

class SymptomSection extends StatelessWidget {
  final int plantId;
  const SymptomSection({super.key, required this.plantId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SymptomBloc, SymptomState>(
      listenWhen: (prev, curr) =>
          prev.updated != curr.updated ||
          prev.deleted != curr.deleted ||
          prev.recorded != curr.recorded ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.updated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã cập nhật triệu chứng!'),
              backgroundColor: Colors.green,
            ),
          );
          context.read<SymptomBloc>().add(ClearSymptomMessagesEvent());
        } else if (state.deleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã xóa triệu chứng!'),
              backgroundColor: Colors.green,
            ),
          );
          context.read<SymptomBloc>().add(ClearSymptomMessagesEvent());
        } else if (state.status == SymptomStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
          context.read<SymptomBloc>().add(ClearSymptomMessagesEvent());
        }
      },
      builder: (context, state) {
        final symptoms = state.plantSymptoms;
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.medical_services, color: Colors.orange[700]),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Triệu chứng đã ghi nhận',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '${symptoms.length}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (state.status == SymptomStatus.loading && symptoms.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (symptoms.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'Chưa có triệu chứng nào được ghi nhận',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  )
                else
                  ...symptoms.map((s) => _SymptomTile(plantId: plantId, symptom: s)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SymptomTile extends StatelessWidget {
  final int plantId;
  final PlantSymptom symptom;

  const _SymptomTile({required this.plantId, required this.symptom});

  @override
  Widget build(BuildContext context) {
    final severityColor = getSeverityColor(symptom.severityLevel);
    final severityLabel = getSeverityLabel(symptom.severityLevel);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  symptom.symptomName ?? 'Triệu chứng #${symptom.symptomId}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: severityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  severityLabel,
                  style: TextStyle(
                    color: severityColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (symptom.notes != null && symptom.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              symptom.notes!,
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                formatDateTime(symptom.recordedAt),
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                tooltip: 'Sửa',
                onPressed: () => _showEditDialog(context),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                tooltip: 'Xóa',
                onPressed: () => _confirmDelete(context),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<SymptomBloc>(),
        child: EditSymptomSheet(plantId: plantId, existing: symptom),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa triệu chứng'),
        content: Text('Bạn có chắc muốn xóa triệu chứng "${symptom.symptomName ?? ''}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<SymptomBloc>().add(
                    DeleteSymptomRecordEvent(plantId: plantId, symptomRecordId: symptom.id),
                  );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

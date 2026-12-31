import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plant_care_flutter/features/symptom/domain/entities/symptom_entity.dart';
import 'package:plant_care_flutter/features/symptom/presentation/bloc/symptom_bloc.dart';

class RecordSymptomSheet extends StatefulWidget {
  final int plantId;

  const RecordSymptomSheet({super.key, required this.plantId});

  @override
  State<RecordSymptomSheet> createState() => _RecordSymptomSheetState();
}

class _RecordSymptomSheetState extends State<RecordSymptomSheet> {
  Symptom? _selectedSymptom;
  SeverityLevel? _selectedSeverity;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SymptomBloc, SymptomState>(
      listener: (context, state) {
        if (state.recorded) {
          context.read<SymptomBloc>().add(ClearSymptomMessagesEvent());
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã ghi nhận triệu chứng!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state.status == SymptomStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Lỗi'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.medical_services, color: Colors.orange[700], size: 28),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Ghi nhận triệu chứng',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Chọn triệu chứng *', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                if (state.status == SymptomStatus.loading && state.symptoms.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else
                  DropdownButtonFormField<Symptom>(
                    initialValue: _selectedSymptom,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    hint: const Text('Chọn triệu chứng'),
                    items: state.symptoms.map((symptom) {
                      return DropdownMenuItem(
                        value: symptom,
                        child: Text(symptom.symptomName),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedSymptom = value),
                  ),
                const SizedBox(height: 16),
                const Text('Mức độ nghiêm trọng', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                DropdownButtonFormField<SeverityLevel>(
                  initialValue: _selectedSeverity,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  hint: const Text('Chọn mức độ'),
                  items: const [
                    DropdownMenuItem(value: SeverityLevel.mild, child: Text('Nhẹ')),
                    DropdownMenuItem(value: SeverityLevel.moderate, child: Text('Trung bình')),
                    DropdownMenuItem(value: SeverityLevel.severe, child: Text('Nghiêm trọng')),
                  ],
                  onChanged: (value) => setState(() => _selectedSeverity = value),
                ),
                const SizedBox(height: 16),
                const Text('Ghi chú thêm', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    hintText: 'Nhập ghi chú (tùy chọn)',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.status == SymptomStatus.loading || _selectedSymptom == null
                        ? null
                        : () {
                            context.read<SymptomBloc>().add(
                                  RecordSymptomEvent(
                                    plantId: widget.plantId,
                                    symptomId: _selectedSymptom!.id,
                                    severityLevel: _selectedSeverity,
                                    notes: _notesController.text.isNotEmpty ? _notesController.text : null,
                                  ),
                                );
                          },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: state.status == SymptomStatus.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Ghi nhận'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

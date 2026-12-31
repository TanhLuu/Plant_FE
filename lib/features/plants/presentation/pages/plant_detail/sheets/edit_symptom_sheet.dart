import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plant_care_flutter/features/symptom/data/models/symptom_models.dart';
import 'package:plant_care_flutter/features/symptom/domain/entities/symptom_entity.dart';
import 'package:plant_care_flutter/features/symptom/presentation/bloc/symptom_bloc.dart';

class EditSymptomSheet extends StatefulWidget {
  final int plantId;
  final PlantSymptom existing;

  const EditSymptomSheet({super.key, required this.plantId, required this.existing});

  @override
  State<EditSymptomSheet> createState() => _EditSymptomSheetState();
}

class _EditSymptomSheetState extends State<EditSymptomSheet> {
  Symptom? _selectedSymptom;
  SeverityLevel? _selectedSeverity;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notesController.text = widget.existing.notes ?? '';
    _selectedSeverity = widget.existing.severityLevel;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SymptomBloc, SymptomState>(
      builder: (context, state) {
        _selectedSymptom ??= state.symptoms.firstWhere(
          (s) => s.id == widget.existing.symptomId,
          orElse: () => SymptomModel(
            id: widget.existing.symptomId,
            symptomName: widget.existing.symptomName ?? 'Unknown',
          ),
        );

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
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.edit, color: Colors.blue[700], size: 28),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Sửa triệu chứng',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Chọn triệu chứng *', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                DropdownButtonFormField<Symptom>(
                  initialValue: _selectedSymptom,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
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
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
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
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                                  UpdateSymptomRecordEvent(
                                    plantId: widget.plantId,
                                    symptomRecordId: widget.existing.id,
                                    symptomId: _selectedSymptom!.id,
                                    severityLevel: _selectedSeverity,
                                    notes: _notesController.text.isNotEmpty ? _notesController.text : null,
                                  ),
                                );
                            Navigator.pop(context);
                          },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: state.status == SymptomStatus.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Cập nhật'),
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

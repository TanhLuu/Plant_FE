import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_bloc.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_event.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_state.dart';
import 'package:plant_care_flutter/features/plants/domain/entities/plant_entity.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_bloc.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_event.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_state.dart';
import 'package:plant_care_flutter/features/symptom/presentation/bloc/symptom_bloc.dart';

import '../sheets/record_symptom_sheet.dart';

class PlantActionMenu extends StatefulWidget {
  final Plant plant;
  const PlantActionMenu({super.key, required this.plant});

  @override
  State<PlantActionMenu> createState() => _PlantActionMenuState();
}

class _PlantActionMenuState extends State<PlantActionMenu> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AIAnalysisBloc, AIAnalysisState>(
      builder: (context, aiState) {
        return Stack(
          alignment: Alignment.bottomRight,
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: _menuOpen
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              BlocBuilder<PlantBloc, PlantState>(
                                builder: (context, state) => Column(
                                  children: [
                                    _MenuItem(
                                      icon: Icons.water_drop,
                                      color: Colors.blue,
                                      label: 'Tưới cây',
                                      loading: state.status == PlantStatus.watering,
                                      onTap: state.status == PlantStatus.watering
                                          ? () {}
                                          : () {
                                              setState(() => _menuOpen = false);
                                              _water(context);
                                            },
                                    ),
                                    const SizedBox(height: 10),
                                    _MenuItem(
                                      icon: Icons.eco,
                                      color: Colors.green,
                                      label: 'Bón phân',
                                      loading: state.status == PlantStatus.fertilizing,
                                      onTap: state.status == PlantStatus.fertilizing
                                          ? () {}
                                          : () {
                                              setState(() => _menuOpen = false);
                                              _fertilize(context);
                                            },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              _MenuItem(
                                icon: Icons.medical_services,
                                color: Colors.orange,
                                label: 'Ghi nhận triệu chứng',
                                onTap: () {
                                  setState(() => _menuOpen = false);
                                  _showRecordSymptom(context);
                                },
                              ),
                              const SizedBox(height: 10),
                              _MenuItem(
                                icon: Icons.psychology,
                                color: Colors.purple,
                                label: 'Phân tích AI',
                                loading: aiState.status == AIAnalysisStatus.loading,
                                onTap: aiState.status == AIAnalysisStatus.loading
                                    ? () {}
                                    : () {
                                        setState(() => _menuOpen = false);
                                        _analyze(context);
                                      },
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                FloatingActionButton(
                  heroTag: 'main-fab',
                  onPressed: () => setState(() => _menuOpen = !_menuOpen),
                  backgroundColor: _menuOpen ? Colors.grey.shade700 : Colors.blue,
                  child: AnimatedRotation(
                    duration: const Duration(milliseconds: 250),
                    turns: _menuOpen ? 0.125 : 0,
                    child: Icon(
                      _menuOpen ? Icons.close : Icons.water_drop,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _water(BuildContext context) {
    context.read<PlantBloc>().add(WaterPlantEvent(widget.plant.id));
  }

  void _fertilize(BuildContext context) {
    context.read<PlantBloc>().add(FertilizePlantEvent(widget.plant.id));
  }

  void _analyze(BuildContext context) {
    context.read<AIAnalysisBloc>().add(AnalyzePlantEvent(widget.plant.id));
  }

  void _showRecordSymptom(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) => BlocProvider.value(
        value: context.read<SymptomBloc>(),
        child: RecordSymptomSheet(plantId: widget.plant.id),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool loading;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: color,
          shape: const CircleBorder(),
          elevation: 4,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(icon, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}

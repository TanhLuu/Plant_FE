import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_bloc.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_event.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_state.dart';
import 'package:plant_care_flutter/features/plants/domain/entities/plant_entity.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_bloc.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_event.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_state.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/plant_detail/widgets/ai_analysis_section.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/plant_detail/widgets/plant_action_menu.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/plant_detail/widgets/plant_detail_app_bar.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/plant_detail/widgets/plant_info_cards.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/plant_detail/widgets/symptom_section.dart';
import 'package:plant_care_flutter/features/symptom/presentation/bloc/symptom_bloc.dart';
import 'package:plant_care_flutter/features/growth/presentation/bloc/growth_bloc.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/plant_detail/widgets/growth_section.dart';
import 'package:plant_care_flutter/injection_container.dart';

class PlantDetailPage extends StatefulWidget {
  final Plant? plant;
  final int? plantId;

  const PlantDetailPage({super.key, this.plant, this.plantId});

  @override
  State<PlantDetailPage> createState() => _PlantDetailPageState();
}

class _PlantDetailPageState extends State<PlantDetailPage> {
  @override
  void initState() {
    super.initState();
    if (widget.plant != null) {
      context.read<PlantBloc>().add(GetPlantByIdEvent(widget.plant!.id));
    } else if (widget.plantId != null) {
      context.read<PlantBloc>().add(GetPlantByIdEvent(widget.plantId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.plant?.id ?? widget.plantId ?? 0;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<AIAnalysisBloc>()..add(GetAnalysisHistoryEvent(id)),
        ),
        BlocProvider(
          create: (_) => getIt<SymptomBloc>()
            ..add(GetAllSymptomsEvent())
            ..add(GetPlantSymptomsEvent(id)),
        ),
        BlocProvider(
          create: (_) => getIt<GrowthBloc>()..add(GetGrowthHistoryEvent(id)),
        ),
      ],
      child: BlocConsumer<PlantBloc, PlantState>(
        listener: _onPlantStateChanged,
        builder: (context, state) {
          return BlocListener<AIAnalysisBloc, AIAnalysisState>(
            listener: (context, aiState) => _onAnalysisStateChanged(context, state, aiState),
            child: Builder(
              builder: (context) => _buildContent(context, state),
            ),
          );
        },
      ),
    );
  }

  void _onPlantStateChanged(BuildContext context, PlantState state) {
    if (state.status == PlantStatus.deleted) {
      context.go('/plants');
      _showSnack(context, 'Xóa cây thành công', Colors.green);
    } else if (state.status == PlantStatus.watered) {
      _showSnack(context, 'Đã ghi nhận tưới cây!', Colors.green);
    } else if (state.status == PlantStatus.fertilized) {
      _showSnack(context, 'Đã ghi nhận bón phân!', Colors.green);
    } else if (state.status == PlantStatus.error && state.errorMessage != null) {
      _showSnack(context, state.errorMessage!, Colors.red);
    }
  }

  void _onAnalysisStateChanged(BuildContext context, PlantState state, AIAnalysisState aiState) {
    if (aiState.status == AIAnalysisStatus.success && aiState.latestAnalysis != null) {
      final plantId = state.selectedPlant?.id ?? widget.plantId;
      if (plantId != null) {
        context.read<PlantBloc>().add(GetPlantByIdEvent(plantId));
      }
      showAnalysisResult(context, aiState.latestAnalysis!);
    } else if (aiState.status == AIAnalysisStatus.error) {
      _showSnack(context, aiState.errorMessage ?? 'Phân tích thất bại', Colors.red);
    }
  }

  void _showSnack(BuildContext context, String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Widget _buildContent(BuildContext context, PlantState state) {
    final plant = state.selectedPlant ?? widget.plant;
    if (plant == null) {
      if (state.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/plants'),
          ),
        ),
        body: const Center(child: Text('Không tìm thấy cây')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          PlantDetailAppBar(plant: plant, onDeleted: () {}),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlantInfoCard(plant: plant),
                  const SizedBox(height: 16),
                  PlantHealthCard(plant: plant),
                  const SizedBox(height: 16),
                  PlantCareInfoCard(plant: plant),
                  if (plant.notes != null && plant.notes!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    PlantNotesCard(notes: plant.notes!),
                  ],
                  const SizedBox(height: 16),
                  AIAnalysisSection(plantId: plant.id),
                  const SizedBox(height: 16),
                  SymptomSection(plantId: plant.id),
                  const SizedBox(height: 16),
                  GrowthSection(plantId: plant.id),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: PlantActionMenu(plant: plant),
    );
  }
}

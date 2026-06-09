import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:plant_care_flutter/features/plants/domain/entities/plant_entity.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_bloc.dart';
import 'package:plant_care_flutter/features/plants/presentation/bloc/plant_event.dart';
import 'package:plant_care_flutter/features/plants/presentation/pages/add_edit_plant_page.dart';

class PlantDetailAppBar extends StatelessWidget {
  final Plant plant;
  final VoidCallback onDeleted;

  const PlantDetailAppBar({
    super.key,
    required this.plant,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/plants');
          }
        },
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          plant.plantName,
          style: const TextStyle(
            shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
          ),
        ),
        background: plant.imageUrl != null
            ? Image.network(
                plant.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _HeaderPlaceholder(plant: plant),
              )
            : _HeaderPlaceholder(plant: plant),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'Sửa cây',
          onPressed: () => _navigateToEdit(context),
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          tooltip: 'Xóa cây',
          color: Colors.red,
          onPressed: () => _showDeleteDialog(context),
        ),
      ],
    );
  }

  void _navigateToEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PlantBloc>(),
          child: AddEditPlantPage(plant: plant),
        ),
      ),
    ).then((_) {
      if (!context.mounted) return;
      context.read<PlantBloc>().add(GetPlantByIdEvent(plant.id));
    });
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa cây'),
        content: Text('Bạn có chắc muốn xóa cây "${plant.plantName}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<PlantBloc>().add(DeletePlantEvent(plant.id));
              onDeleted();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

class _HeaderPlaceholder extends StatelessWidget {
  final Plant plant;
  const _HeaderPlaceholder({required this.plant});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.green[400]!, Colors.green[700]!],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.eco,
          size: 80,
          color: Colors.white.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

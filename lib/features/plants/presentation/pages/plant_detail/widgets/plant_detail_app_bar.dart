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
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            plant.imageUrl != null
                ? Image.network(
                    plant.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _HeaderPlaceholder(plant: plant),
                  )
                : _HeaderPlaceholder(plant: plant),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.5),
                  ],
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/plants');
                  }
                },
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 48,
              left: 20,
              right: 20,
              child: Text(
                plant.plantName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 12,
              child: Row(
                children: [
                  _ActionButton(
                    icon: Icons.edit,
                    tooltip: 'Sửa cây',
                    onPressed: () => _navigateToEdit(context),
                  ),
                  const SizedBox(width: 4),
                  _ActionButton(
                    icon: Icons.delete,
                    tooltip: 'Xóa cây',
                    color: Colors.red.shade300,
                    onPressed: () => _showDeleteDialog(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color? color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color ?? Colors.white, size: 20),
      ),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}

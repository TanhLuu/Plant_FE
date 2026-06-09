import 'package:flutter/material.dart';
import 'package:plant_care_flutter/features/plants/domain/entities/plant_entity.dart';

import '../utils/plant_detail_helpers.dart';

class PlantInfoCard extends StatelessWidget {
  final Plant plant;
  const PlantInfoCard({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin cây',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _InfoRow(
              icon: Icons.location_on,
              label: 'Vị trí',
              value: plant.location ?? 'Không có',
            ),
            _InfoRow(
              icon: Icons.calendar_today,
              label: 'Ngày nhận',
              value: plant.acquiredDate != null
                  ? formatDate(plant.acquiredDate!)
                  : 'Không có',
            ),
            _InfoRow(
              icon: Icons.access_time,
              label: 'Ngày tạo',
              value: formatDate(plant.createdAt),
            ),
          ],
        ),
      ),
    );
  }
}

class PlantHealthCard extends StatelessWidget {
  final Plant plant;
  const PlantHealthCard({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    final health = plant.currentHealthScore ?? 0;
    final color = getHealthColor(health);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sức khỏe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite, color: color, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        '$health%',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: health / 100,
                minHeight: 12,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getHealthDescription(health),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlantCareInfoCard extends StatelessWidget {
  final Plant plant;
  const PlantCareInfoCard({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lịch chăm sóc',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _CareRow(
              icon: Icons.water_drop,
              label: 'Tưới nước gần nhất',
              value: plant.lastWateredAt != null
                  ? formatDateTime(plant.lastWateredAt!)
                  : 'Chưa tưới',
              iconColor: plant.lastWateredAt != null ? Colors.blue : Colors.grey,
            ),
            _CareRow(
              icon: Icons.grass,
              label: 'Bón phân gần nhất',
              value: plant.lastFertilizedAt != null
                  ? formatDateTime(plant.lastFertilizedAt!)
                  : 'Chưa bón phân',
              iconColor: Colors.amber,
            ),
            _CareRow(
              icon: Icons.schedule,
              label: 'Tưới tiếp theo',
              value: plant.nextWateringAt != null
                  ? formatDateTime(plant.nextWateringAt!)
                  : 'Không có lịch',
              iconColor: plant.nextWateringAt != null &&
                      plant.nextWateringAt!.isBefore(DateTime.now())
                  ? Colors.red
                  : Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

class PlantNotesCard extends StatelessWidget {
  final String notes;
  const PlantNotesCard({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ghi chú',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            Text(notes, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text('$label:', style: TextStyle(color: Colors.grey[600])),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _CareRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  const _CareRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

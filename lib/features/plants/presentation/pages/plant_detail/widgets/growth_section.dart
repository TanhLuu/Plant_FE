import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plant_care_flutter/features/growth/domain/entities/growth_log_entity.dart';
import 'package:plant_care_flutter/features/growth/presentation/bloc/growth_bloc.dart';

class GrowthSection extends StatelessWidget {
  final int plantId;
  const GrowthSection({super.key, required this.plantId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GrowthBloc, GrowthState>(
      listenWhen: (prev, curr) =>
          prev.logged != curr.logged || prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.logged) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã ghi nhận sự phát triển!'),
              backgroundColor: Colors.green,
            ),
          );
          context.read<GrowthBloc>().add(ClearGrowthMessagesEvent());
        } else if (state.status == GrowthStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
          context.read<GrowthBloc>().add(ClearGrowthMessagesEvent());
        }
      },
      builder: (context, state) {
        final logs = state.growthLogs;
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
                        color: Colors.teal[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.trending_up, color: Colors.teal[700]),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Sự phát triển',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '${logs.length}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (state.status == GrowthStatus.loading && logs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (logs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.trending_flat, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(
                            'Chưa có dữ liệu phát triển',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  _buildGrowthChart(context, logs),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showLogGrowthSheet(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Ghi nhận sự phát triển'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrowthChart(BuildContext context, List<GrowthLog> logs) {
    final sortedLogs = List<GrowthLog>.from(logs)
      ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));

    final latestLog = sortedLogs.last;
    final hasHeight = sortedLogs.any((log) => log.heightCm != null);
    final hasLeafCount = sortedLogs.any((log) => log.leafCount != null);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildMetricCard(
                'Chiều cao hiện tại',
                latestLog.heightCm != null ? '${latestLog.heightCm!.toStringAsFixed(1)} cm' : '-',
                Icons.height,
                Colors.blue,
              ),
              const SizedBox(width: 12),
              _buildMetricCard(
                'Số lá hiện tại',
                latestLog.leafCount?.toString() ?? '-',
                Icons.eco,
                Colors.green,
              ),
            ],
          ),
          if (hasHeight || hasLeafCount) ...[
            const SizedBox(height: 12),
            Text(
              'Lịch sử (${sortedLogs.length} lần đo)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: sortedLogs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final log = sortedLogs[index];
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatDate(log.loggedAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (log.heightCm != null)
                          Text(
                            '${log.heightCm!.toStringAsFixed(0)}cm',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        if (log.leafCount != null)
                          Text(
                            '${log.leafCount} lá',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green[700],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  void _showLogGrowthSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<GrowthBloc>(),
        child: _LogGrowthSheet(plantId: plantId),
      ),
    );
  }
}

class _LogGrowthSheet extends StatefulWidget {
  final int plantId;
  const _LogGrowthSheet({required this.plantId});

  @override
  State<_LogGrowthSheet> createState() => _LogGrowthSheetState();
}

class _LogGrowthSheetState extends State<_LogGrowthSheet> {
  final _heightController = TextEditingController();
  final _leafCountController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _heightController.dispose();
    _leafCountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GrowthBloc, GrowthState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Form(
            key: _formKey,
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
                const SizedBox(height: 16),
                const Text(
                  'Ghi nhận sự phát triển',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _heightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Chiều cao (cm)',
                    hintText: 'VD: 25.5',
                    prefixIcon: Icon(Icons.height),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final num = double.tryParse(value);
                      if (num == null || num <= 0) {
                        return 'Chiều cao không hợp lệ';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _leafCountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Số lá',
                    hintText: 'VD: 12',
                    prefixIcon: Icon(Icons.eco),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final num = int.tryParse(value);
                      if (num == null || num < 0) {
                        return 'Số lá không hợp lệ';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú (tùy chọn)',
                    hintText: 'VD: Cây ra lá mới',
                    prefixIcon: Icon(Icons.note),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.status == GrowthStatus.loading
                        ? null
                        : _onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: state.status == GrowthStatus.loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Lưu'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onSubmit() {
    if (_formKey.currentState!.validate()) {
      final height = _heightController.text.isNotEmpty
          ? double.tryParse(_heightController.text)
          : null;
      final leafCount = _leafCountController.text.isNotEmpty
          ? int.tryParse(_leafCountController.text)
          : null;
      final notes = _notesController.text.isNotEmpty ? _notesController.text : null;

      if (height == null && leafCount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng nhập chiều cao hoặc số lá'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      context.read<GrowthBloc>().add(LogGrowthEvent(
        plantId: widget.plantId,
        heightCm: height,
        leafCount: leafCount,
        notes: notes,
      ));

      Navigator.pop(context);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plant_care_flutter/features/ai_analysis/domain/entities/ai_analysis_entity.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_bloc.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_event.dart';
import 'package:plant_care_flutter/features/ai_analysis/presentation/bloc/ai_analysis_state.dart';
import 'package:plant_care_flutter/injection_container.dart';

import '../utils/plant_detail_helpers.dart';

class AIAnalysisSection extends StatefulWidget {
  final int plantId;
  const AIAnalysisSection({super.key, required this.plantId});

  @override
  State<AIAnalysisSection> createState() => _AIAnalysisSectionState();
}

class _AIAnalysisSectionState extends State<AIAnalysisSection> {
  @override
  void initState() {
    super.initState();
    // Load history when widget is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('[UI] AIAnalysisSection initState, plantId: ${widget.plantId}');
      context.read<AIAnalysisBloc>().add(GetAnalysisHistoryEvent(widget.plantId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AIAnalysisBloc, AIAnalysisState>(
      builder: (context, state) {
        // Debug: print first item to verify data
        if (state.analysisHistory.isNotEmpty) {
          final first = state.analysisHistory.first;
          print('[UI] First item - id: ${first.id}, score: ${first.healthScore}, insight: ${first.insight?.substring(0, first.insight!.length > 20 ? 20 : first.insight!.length)}');
        }
        print('[UI] AIAnalysisSection build - status: ${state.status}, history count: ${state.analysisHistory.length}');
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purple[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.psychology, color: Colors.purple[700], size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Lịch sử phân tích AI',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (state.analysisHistory.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.purple[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${state.analysisHistory.length} lần',
                              style: TextStyle(fontSize: 12, color: Colors.purple[700]),
                            ),
                          ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.refresh, size: 20),
                          onPressed: () {
                            context.read<AIAnalysisBloc>().add(GetAnalysisHistoryEvent(widget.plantId));
                          },
                          tooltip: 'Tải lại',
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(),
                if (state.status == AIAnalysisStatus.loading && state.analysisHistory.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (state.analysisHistory.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.psychology, size: 48, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          Text(
                            'Chưa có lịch sử phân tích',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => _analyze(context),
                            icon: const Icon(Icons.play_arrow, size: 18),
                            label: const Text('Phân tích ngay'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with count
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.purple[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.history, size: 18, color: Colors.purple[700]),
                            const SizedBox(width: 8),
                            Text(
                              '${state.analysisHistory.length} lần phân tích',
                              style: TextStyle(
                                color: Colors.purple[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Mới nhất: ${state.analysisHistory.first.healthScore ?? 0}%',
                              style: TextStyle(
                                color: Colors.purple[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // History list - show only 3 items
                      ...state.analysisHistory
                          .take(3)
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) => _HistoryItem(
                                analysis: entry.value, 
                                isLatest: entry.key == 0,
                                onTap: () => showAnalysisResult(context, entry.value),
                              )),
                      if (state.analysisHistory.length > 3) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showFullHistory(context),
                            icon: const Icon(Icons.visibility, size: 18),
                            label: Text('Xem thêm (${state.analysisHistory.length - 3} lần)'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.purple,
                              side: BorderSide(color: Colors.purple[300]!),
                            ),
                          ),
                        ),
                      ],
                      if (state.analysisHistory.isNotEmpty && state.analysisHistory.length <= 3) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showFullHistory(context),
                            icon: const Icon(Icons.fullscreen, size: 18),
                            label: const Text('Xem đầy đủ'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.purple,
                              side: BorderSide(color: Colors.purple[300]!),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _analyze(BuildContext context) {
    context.read<AIAnalysisBloc>().add(AnalyzePlantEvent(widget.plantId));
  }

  void _showFullHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider(
        create: (_) => getIt<AIAnalysisBloc>()..add(GetAnalysisHistoryEvent(widget.plantId)),
        child: const _FullHistorySheet(),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final List<AIAnalysis> history;
  const _SummaryCard({required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    // Calculate average score
    final scores = history.where((h) => h.healthScore != null).map((h) => h.healthScore!).toList();
    final avgScore = scores.isNotEmpty ? scores.reduce((a, b) => a + b) ~/ scores.length : 0;
    final latestScore = history.first.healthScore ?? 0;
    final scoreChange = scores.length >= 2 ? scores.first - scores.last : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple[400]!,
            Colors.purple[600]!,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$latestScore',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Điểm mới',
                  style: TextStyle(color: Colors.white70, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TB: $avgScore',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      scoreChange >= 0 ? Icons.trending_up : Icons.trending_down,
                      color: scoreChange >= 0 ? Colors.green[200] : Colors.red[200],
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${scoreChange >= 0 ? '+' : ''}$scoreChange',
                      style: TextStyle(
                        color: scoreChange >= 0 ? Colors.green[200] : Colors.red[200],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${history.length} lần PT',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ),
          Icon(Icons.psychology, color: Colors.white.withValues(alpha: 0.3), size: 32),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final AIAnalysis analysis;
  final bool isLatest;
  final VoidCallback onTap;
  const _HistoryItem({
    required this.analysis, 
    required this.isLatest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = getHealthColor(analysis.healthScore ?? 0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isLatest ? color.withValues(alpha: 0.08) : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isLatest ? color.withValues(alpha: 0.3) : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite, color: color, size: 16),
                  Text(
                    '${analysis.healthScore ?? 0}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          analysis.insight ?? 'Không có mô tả',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (isLatest)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.purple[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Mới nhất',
                            style: TextStyle(fontSize: 10, color: Colors.purple[700]),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        formatDateTime(analysis.createdAt),
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                      if (analysis.aiModel != null) ...[
                        const SizedBox(width: 12),
                        Icon(Icons.smart_toy, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _getShortModelName(analysis.aiModel!),
                            style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (analysis.recommendation != null && analysis.recommendation!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, size: 12, color: Colors.amber[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            analysis.recommendation!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  String _getShortModelName(String model) {
    if (model.contains('ollama')) {
      return model.replaceFirst('ollama/', '');
    }
    if (model.contains('rule-based')) {
      return 'Local AI';
    }
    return model;
  }
}

class _FullHistorySheet extends StatelessWidget {
  const _FullHistorySheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => BlocBuilder<AIAnalysisBloc, AIAnalysisState>(
        builder: (context, state) {
          if (state.status == AIAnalysisStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.analysisHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('Chưa có lịch sử phân tích', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.purple[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.history, color: Colors.purple[700]),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Lịch sử phân tích',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.all(16),
                  itemCount: state.analysisHistory.length,
                  itemBuilder: (context, index) {
                    final analysis = state.analysisHistory[index];
                    final color = getHealthColor(analysis.healthScore ?? 0);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.favorite, color: color, size: 18),
                                Text(
                                  '${analysis.healthScore ?? 0}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        title: Text(
                          analysis.insight ?? 'Không có mô tả',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(formatDateTime(analysis.createdAt)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pop(context);
                          showAnalysisResult(context, analysis);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void showAnalysisResult(BuildContext context, AIAnalysis analysis) {
  final color = getHealthColor(analysis.healthScore ?? 0);
  
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => SingleChildScrollView(
        controller: controller,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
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
            
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.psychology, color: Colors.purple[700], size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kết quả phân tích AI',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(
                            formatDateTime(analysis.createdAt),
                            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Health Score Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.8),
                    color,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(Icons.favorite, color: Colors.white, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    '${analysis.healthScore ?? 0}%',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    getHealthDescription(analysis.healthScore ?? 0),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Insight Section
            if (analysis.insight != null && analysis.insight!.isNotEmpty) ...[
              const Text(
                'Phân tích chi tiết',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[100]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.analytics, color: Colors.blue[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Insight',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      analysis.insight!,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Recommendation Section
            if (analysis.recommendation != null && analysis.recommendation!.isNotEmpty) ...[
              const Text(
                'Khuyến nghị',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green[100]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.green[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Hành động',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      analysis.recommendation!,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // AI Model Info
            if (analysis.aiModel != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.smart_toy, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Model: ${_getModelDisplayName(analysis.aiModel!)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const Spacer(),
                    if (analysis.tokenUsed != null && analysis.tokenUsed! > 0)
                      Text(
                        '${analysis.tokenUsed} tokens',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Close button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Đóng'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _getModelDisplayName(String model) {
  if (model.contains('ollama')) {
    return 'Ollama (${model.replaceFirst('ollama/', '')})';
  }
  if (model.contains('rule-based')) {
    return 'Local AI';
  }
  if (model.contains('rag')) {
    return 'RAG AI';
  }
  return model;
}

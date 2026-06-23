import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/consultation_models.dart';
import '../bloc/expert_bloc.dart';
import '../bloc/expert_event.dart';
import '../bloc/expert_state.dart';

class ExpertConsultationListPage extends StatefulWidget {
  const ExpertConsultationListPage({super.key});

  @override
  State<ExpertConsultationListPage> createState() =>
      _ExpertConsultationListPageState();
}

class _ExpertConsultationListPageState extends State<ExpertConsultationListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<ExpertBloc>().add(LoadPendingConsultations());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý tư vấn'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Yêu cầu chờ', icon: Icon(Icons.pending_actions)),
            Tab(text: 'Yêu cầu của tôi', icon: Icon(Icons.assignment_ind)),
          ],
          onTap: (index) {
            if (index == 0) {
              context.read<ExpertBloc>().add(LoadPendingConsultations());
            } else {
              context.read<ExpertBloc>().add(LoadExpertConsultations());
            }
          },
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ConsultationTab(isPending: true),
          _ConsultationTab(isPending: false),
        ],
      ),
    );
  }
}

class _ConsultationTab extends StatelessWidget {
  final bool isPending;

  const _ConsultationTab({required this.isPending});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpertBloc, ExpertState>(
      builder: (context, state) {
        if (state is ExpertLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ExpertError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (isPending) {
                      context.read<ExpertBloc>().add(LoadPendingConsultations());
                    } else {
                      context.read<ExpertBloc>().add(LoadExpertConsultations());
                    }
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        if (state is ExpertConsultationsLoaded) {
          if (state.consultations.isEmpty) {
            return Center(
              child: Text(
                isPending ? 'Không có yêu cầu chờ' : 'Chưa nhận yêu cầu nào',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.consultations.length,
            itemBuilder: (context, index) {
              return _ExpertConsultationCard(
                consultation: state.consultations[index],
                isPending: isPending,
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _ExpertConsultationCard extends StatelessWidget {
  final ConsultationModel consultation;
  final bool isPending;

  const _ExpertConsultationCard({
    required this.consultation,
    required this.isPending,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Colors.red;
      case 'severe':
        return Colors.deepOrange;
      case 'moderate':
        return Colors.orange;
      case 'mild':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) =>
                  ExpertConsultationDetailPage(consultation: consultation),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(consultation.severity)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      consultation.severity,
                      style: TextStyle(
                        fontSize: 12,
                        color: _getSeverityColor(consultation.severity),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(consultation.status)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      consultation.status,
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(consultation.status),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(consultation.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                consultation.subject,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'User: ${consultation.userName}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.grass, size: 16, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    consultation.plantName,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                consultation.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              if (isPending) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        context
                            .read<ExpertBloc>()
                            .add(AssignConsultation(consultation.id));
                      },
                      icon: const Icon(Icons.assignment_ind),
                      label: const Text('Nhận yêu cầu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class ExpertConsultationDetailPage extends StatelessWidget {
  final ConsultationModel consultation;

  const ExpertConsultationDetailPage({super.key, required this.consultation});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết yêu cầu tư vấn'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and Severity
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(consultation.status)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    consultation.status,
                    style: TextStyle(
                      color: _getStatusColor(consultation.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    consultation.severity,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Subject
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tiêu đề',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(consultation.subject),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // User Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin User',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.person, 'User', consultation.userName),
                    const SizedBox(height: 8),
                    _buildInfoRow(Icons.grass, 'Cây', consultation.plantName),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.calendar_today,
                      'Ngày gửi',
                      _formatDateTime(consultation.createdAt),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mô tả vấn đề',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(consultation.description),
                  ],
                ),
              ),
            ),

            // Expert Response
            if (consultation.expertName != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.verified_user, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Phản hồi từ Expert: ${consultation.expertName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      if (consultation.expertNotes != null) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Ghi chú:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(consultation.expertNotes!),
                      ],
                      if (consultation.recommendations != null) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Khuyến nghị:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(consultation.recommendations!),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            // Response Form
            if (consultation.status == 'Pending' ||
                consultation.status == 'InProgress') ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ExpertResponseForm(consultation: consultation),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.grey[600]),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class ExpertResponseForm extends StatefulWidget {
  final ConsultationModel consultation;

  const ExpertResponseForm({super.key, required this.consultation});

  @override
  State<ExpertResponseForm> createState() => _ExpertResponseFormState();
}

class _ExpertResponseFormState extends State<ExpertResponseForm> {
  final _formKey = GlobalKey<FormState>();
  final _expertNotesController = TextEditingController();
  final _recommendationsController = TextEditingController();

  @override
  void dispose() {
    _expertNotesController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phản hồi yêu cầu',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _expertNotesController,
            decoration: const InputDecoration(
              labelText: 'Ghi chú của Expert',
              hintText: 'Phân tích và ghi chú...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập ghi chú';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _recommendationsController,
            decoration: const InputDecoration(
              labelText: 'Khuyến nghị',
              hintText: 'Hướng dẫn chăm sóc...',
              border: OutlineInputBorder(),
            ),
            maxLines: 4,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập khuyến nghị';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          BlocConsumer<ExpertBloc, ExpertState>(
            listener: (context, state) {
              if (state is ExpertConsultationResponded) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Phản hồi thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
              } else if (state is ExpertConsultationAssigned) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã nhận yêu cầu!'),
                    backgroundColor: Colors.blue,
                  ),
                );
              } else if (state is ExpertError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Lỗi: ${state.message}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is ExpertLoading;
              return Row(
                children: [
                  if (widget.consultation.status == 'Pending')
                    ElevatedButton.icon(
                      onPressed: isLoading
                          ? null
                          : () {
                              context.read<ExpertBloc>().add(
                                  AssignConsultation(widget.consultation.id));
                            },
                      icon: const Icon(Icons.assignment_ind),
                      label: const Text('Nhận yêu cầu'),
                    ),
                  if (widget.consultation.status == 'Pending')
                    const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : _submitResponse,
                    icon: const Icon(Icons.send),
                    label: const Text('Gửi phản hồi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _submitResponse() {
    if (_formKey.currentState!.validate()) {
      context.read<ExpertBloc>().add(
            RespondToConsultation(
              consultationId: widget.consultation.id,
              expertNotes: _expertNotesController.text,
              recommendations: _recommendationsController.text,
            ),
          );
    }
  }
}

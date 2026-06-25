import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../data/models/consultation_models.dart';
import '../../data/models/chat_models.dart';
import '../bloc/consultation_bloc.dart';
import '../bloc/consultation_event.dart';
import '../bloc/consultation_state.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import '../bloc/expert_profile_bloc.dart';
import '../bloc/expert_profile_event.dart';
import '../bloc/expert_profile_state.dart';
import '../../../plants/presentation/bloc/plant_bloc.dart';
import '../../../plants/presentation/bloc/plant_event.dart';
import '../../../plants/presentation/bloc/plant_state.dart';
import '../../../plants/domain/entities/plant_entity.dart';
import 'expert_chat_page.dart';

class ConsultationListPage extends StatelessWidget {
  const ConsultationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử tư vấn'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: BlocBuilder<ConsultationBloc, ConsultationState>(
        builder: (context, state) {
          if (state is ConsultationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ConsultationError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Lỗi: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ConsultationBloc>().add(LoadMyConsultations());
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          if (state is ConsultationsLoaded) {
            if (state.consultations.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có yêu cầu tư vấn nào',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ConsultationBloc>().add(LoadMyConsultations());
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.consultations.length,
                itemBuilder: (context, index) {
                  final consultation = state.consultations[index];
                  return _ConsultationCard(consultation: consultation);
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final consultationBloc = context.read<ConsultationBloc>();
          final plantBloc = context.read<PlantBloc>();
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: consultationBloc),
                  BlocProvider.value(value: plantBloc..add(const GetMyPlantsEvent())),
                  BlocProvider<ExpertProfileBloc>(
                    create: (_) => GetIt.I<ExpertProfileBloc>()..add(LoadAllExperts()),
                  ),
                ],
                child: const CreateConsultationPage(),
              ),
            ),
          );
        },
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Yêu cầu tư vấn mới'),
      ),
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  final ConsultationModel consultation;

  const _ConsultationCard({required this.consultation});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
      case 'accepted':
        return Colors.blue;
      case 'resolved':
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule;
      case 'in_progress':
      case 'accepted':
        return Icons.pending_actions;
      case 'resolved':
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      elevation: 2,
      child: InkWell(
        onTap: () {
          final consultationBloc = context.read<ConsultationBloc>();
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: consultationBloc),
                  BlocProvider<ChatBloc>(create: (_) => GetIt.I<ChatBloc>()),
                ],
                child: ConsultationDetailPage(consultation: consultation),
              ),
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
                  Expanded(
                    child: Text(
                      consultation.subject,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(consultation.status).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(consultation.status),
                          size: 14,
                          color: _getStatusColor(consultation.status),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          consultation.status,
                          style: TextStyle(
                            fontSize: 12,
                            color: _getStatusColor(consultation.status),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (consultation.expertName != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text(
                          'Expert: ${consultation.expertName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox.shrink(),
                  ],
                  Text(
                    'Ngày gửi: ${_formatDate(consultation.createdAt)}',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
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

class CreateConsultationPage extends StatefulWidget {
  final int? plantId;
  final String? plantName;

  const CreateConsultationPage({super.key, this.plantId, this.plantName});

  @override
  State<CreateConsultationPage> createState() => _CreateConsultationPageState();
}

class _CreateConsultationPageState extends State<CreateConsultationPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  int? _selectedPlantId;
  String _selectedSeverity = 'Mild';
  int? _selectedExpertId;

  final List<String> _severityOptions = [
    'Mild',
    'Moderate',
    'Severe',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPlantId = widget.plantId;
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yêu cầu tư vấn mới'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: BlocListener<ConsultationBloc, ConsultationState>(
        listener: (context, state) {
          if (state is ConsultationCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Gửi yêu cầu tư vấn thành công!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
            context.read<ConsultationBloc>().add(LoadMyConsultations());
          } else if (state is ConsultationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<PlantBloc, PlantState>(
                  builder: (context, plantState) {
                    return _buildPlantSelector(plantState.plants);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề',
                    hintText: 'VD: Cây Monstera bị vàng lá',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập tiêu đề';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả vấn đề',
                    hintText: 'Mô tả chi tiết vấn đề của cây...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng mô tả vấn đề';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedSeverity,
                  decoration: const InputDecoration(
                    labelText: 'Mức độ nghiêm trọng',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.warning_amber),
                  ),
                  items: _severityOptions.map((severity) {
                    return DropdownMenuItem(
                      value: severity,
                      child: Text(severity),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSeverity = value!;
                    });
                  },
                ),
                const SizedBox(height: 24),
                BlocBuilder<ExpertProfileBloc, ExpertProfileState>(
                  builder: (context, state) {
                    if (state is ExpertProfileLoading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (state is ExpertListLoaded) {
                      return _buildExpertSelector(state.experts);
                    }
                    if (state is ExpertProfileError) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Không tải được danh sách chuyên gia: ${state.message}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 32),
                BlocBuilder<ConsultationBloc, ConsultationState>(
                  builder: (context, state) {
                    final isLoading = state is ConsultationLoading;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Gửi yêu cầu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlantSelector(List<Plant> plants) {
    if (widget.plantId != null) {
      return Card(
        color: Colors.green.shade50,
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: const Icon(Icons.grass, color: Colors.green),
          title: const Text('Cây cần tư vấn', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(widget.plantName ?? 'ID: ${widget.plantId}'),
        ),
      );
    }

    if (plants.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.amber.shade800, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Bạn chưa có cây trồng nào. Vui lòng thêm cây trồng ở trang chủ trước khi tạo yêu cầu tư vấn.',
                style: TextStyle(color: Colors.amber.shade900, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    // Set initial plant if null
    if (_selectedPlantId == null && plants.isNotEmpty) {
      _selectedPlantId = plants.first.id;
    }

    return DropdownButtonFormField<int>(
      value: _selectedPlantId,
      decoration: const InputDecoration(
        labelText: 'Chọn cây cần tư vấn',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.grass),
      ),
      items: plants.map((plant) {
        return DropdownMenuItem(
          value: plant.id,
          child: Text(plant.plantName),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedPlantId = value;
        });
      },
      validator: (value) {
        if (value == null) {
          return 'Vui lòng chọn cây cần tư vấn';
        }
        return null;
      },
    );
  }

  Widget _buildExpertSelector(List<ExpertProfileModel> experts) {
    if (experts.isEmpty) {
      return const Text('Không có chuyên gia nào sẵn sàng.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chọn chuyên gia tư vấn',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: experts.length,
          itemBuilder: (context, index) {
            final expert = experts[index];
            final isSelected = _selectedExpertId == expert.userId;
            final hasAvatar = expert.avatarUrl != null && expert.avatarUrl!.isNotEmpty;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? Colors.green : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected ? Colors.green.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedExpertId = expert.userId;
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.green.shade50,
                        backgroundImage: hasAvatar ? NetworkImage(expert.avatarUrl!) : null,
                        child: !hasAvatar
                            ? Icon(Icons.person, size: 30, color: Colors.green.shade700)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  expert.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle, color: Colors.green, size: 22),
                              ],
                            ),
                            if (expert.specialization != null && expert.specialization!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                expert.specialization!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (expert.description != null && expert.description!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                expert.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  expert.averageRating.toStringAsFixed(1),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(${expert.ratingCount} đánh giá)',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedPlantId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng chọn cây cần tư vấn'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      final request = CreateConsultationModel(
        plantId: _selectedPlantId!,
        subject: _subjectController.text,
        description: _descriptionController.text,
        severity: _selectedSeverity,
        expertId: _selectedExpertId,
      );
      context.read<ConsultationBloc>().add(CreateConsultation(request));
    }
  }
}

class ConsultationDetailPage extends StatefulWidget {
  final ConsultationModel consultation;

  const ConsultationDetailPage({super.key, required this.consultation});

  @override
  State<ConsultationDetailPage> createState() => _ConsultationDetailPageState();
}

class _ConsultationDetailPageState extends State<ConsultationDetailPage> {
  late int _consultationId;
  ConsultationModel? _currentConsultation;

  @override
  void initState() {
    super.initState();
    _consultationId = widget.consultation.id;
    _currentConsultation = widget.consultation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConsultationBloc>().add(LoadConsultationDetail(_consultationId));
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
      case 'accepted':
        return Colors.blue;
      case 'resolved':
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  void _showRatingDialog(BuildContext context) {
    int selectedStars = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Đánh giá chuyên gia'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn hài lòng thế nào về sự hỗ trợ của chuyên gia ${_currentConsultation?.expertName ?? ""}?'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => setDialogState(() => selectedStars = i + 1),
                    child: Icon(
                      i < selectedStars ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 38,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  hintText: 'Nhận xét chi tiết (không bắt buộc)...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                context.read<ChatBloc>().add(RateExpert(
                      consultationId: _consultationId,
                      ratingScore: selectedStars,
                      comment: commentController.text.trim().isEmpty
                          ? null
                          : commentController.text.trim(),
                    ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Gửi đánh giá'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatBloc, ChatState>(
      listener: (context, chatState) {
        if (chatState is ChatRatingSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cảm ơn bạn đã đánh giá chuyên gia!'),
              backgroundColor: Colors.green,
            ),
          );
          context.read<ConsultationBloc>().add(LoadConsultationDetail(_consultationId));
        } else if (chatState is ChatRatingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi đánh giá: ${chatState.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chi tiết yêu cầu'),
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<ConsultationBloc, ConsultationState>(
          listener: (context, state) {
            if (state is ConsultationDetailLoaded) {
              setState(() {
                _currentConsultation = state.consultation;
              });
            }
          },
          builder: (context, state) {
            if (state is ConsultationLoading && _currentConsultation == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_currentConsultation == null) {
              return const Center(child: Text('Không tìm thấy cuộc tư vấn.'));
            }

            final c = _currentConsultation!;
            final statusLower = c.status.toLowerCase();
            final isCompleted = statusLower == 'completed' || statusLower == 'resolved';
            final isAccepted = statusLower == 'accepted' || statusLower == 'in_progress';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c.subject,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(c.status).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  c.status,
                                  style: TextStyle(
                                    color: _getStatusColor(c.status),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          _buildInfoRow(Icons.grass, 'Cây', c.plantName),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            Icons.warning_amber,
                            'Mức độ',
                            c.severity,
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            Icons.calendar_today,
                            'Ngày gửi',
                            _formatDate(c.createdAt),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 2,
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
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            c.description,
                            style: const TextStyle(fontSize: 14, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (c.expertName != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.blue.shade100),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person, color: Colors.blue),
                                const SizedBox(width: 8),
                                Text(
                                  'Phản hồi từ: ${c.expertName}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            if (c.expertNotes != null && c.expertNotes!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Ghi chú của Expert:',
                                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                              ),
                              const SizedBox(height: 4),
                              Text(c.expertNotes!, style: const TextStyle(color: Colors.black87)),
                            ],
                            if (c.recommendations != null && c.recommendations!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Khuyến nghị:',
                                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                              ),
                              const SizedBox(height: 4),
                              Text(c.recommendations!, style: const TextStyle(color: Colors.black87)),
                            ],
                            if (c.resolvedAt != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Đã giải quyết: ${_formatDate(c.resolvedAt!)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (isCompleted && c.ratingScore != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.amber.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.amber.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber),
                                SizedBox(width: 8),
                                Text(
                                  'Đánh giá của bạn',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  i < c.ratingScore! ? Icons.star : Icons.star_border,
                                  color: Colors.amber,
                                  size: 20,
                                ),
                              ),
                            ),
                            if (c.ratingComment != null && c.ratingComment!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                c.ratingComment!,
                                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Nút mở chat
                  if (c.expertId != null && isAccepted) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider<ChatBloc>(
                                create: (_) => GetIt.I<ChatBloc>(),
                                child: ExpertChatPage(
                                  consultationId: c.id,
                                  expertUserId: c.expertId!,
                                  expertName: c.expertName ?? 'Chuyên gia',
                                  expertSpecialty: 'Chuyên gia chăm sóc cây',
                                  expertAvatarUrl: null,
                                  readOnly: false,
                                ),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat),
                        label: const Text('Mở Chat với Chuyên gia'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (c.expertId != null && isCompleted) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider<ChatBloc>(
                                    create: (_) => GetIt.I<ChatBloc>(),
                                    child: ExpertChatPage(
                                      consultationId: c.id,
                                      expertUserId: c.expertId!,
                                      expertName: c.expertName ?? 'Chuyên gia',
                                      expertSpecialty: 'Chuyên gia chăm sóc cây',
                                      expertAvatarUrl: null,
                                      readOnly: true,
                                    ),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.history),
                            label: const Text('Lịch sử Chat'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        if (c.ratingScore == null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showRatingDialog(context),
                              icon: const Icon(Icons.star),
                              label: const Text('Đánh giá'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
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
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

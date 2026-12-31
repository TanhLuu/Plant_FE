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

// ─── Design System ──────────────────────────────────────────────────────────

const _primaryGreen = Color(0xFF2E7D32);
const _surfaceLight = Color(0xFFF5F7FA);
const _textDark = Color(0xFF1A1A2E);
const _textMuted = Color(0xFF8E99A4);

// ─── Consultation List Page ─────────────────────────────────────────────────

class ConsultationListPage extends StatefulWidget {
  const ConsultationListPage({super.key});

  @override
  State<ConsultationListPage> createState() => _ConsultationListPageState();
}

class _ConsultationListPageState extends State<ConsultationListPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConsultationBloc>().add(LoadMyConsultations());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ConsultationBloc>().add(LoadMyConsultations());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<ConsultationBloc>().add(LoadMyConsultations());
        }
      },
      child: Scaffold(
        backgroundColor: _surfaceLight,
        body: Focus(
          autofocus: true,
          onFocusChange: (hasFocus) {
            if (hasFocus) {
              context.read<ConsultationBloc>().add(LoadMyConsultations());
            }
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: const Color(0xFF43A047),
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF43A047), Color(0xFF2E7D32), Color(0xFF1B5E20)],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.support_agent_rounded,
                                      color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Lịch sử tư vấn',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: BlocBuilder<ConsultationBloc, ConsultationState>(
                  builder: (context, state) {
                    if (state is ConsultationLoading) {
                      return const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (state is ConsultationError) {
                      return _ErrorState(message: state.message);
                    }
                    if (state is ConsultationsLoaded && state.consultations.isEmpty) {
                      return _ConsultationEmptyState();
                    }
                    if (state is ConsultationsLoaded) {
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: state.consultations.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _ConsultationCard(
                            consultation: state.consultations[index],
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: _ConsultationFAB(),
      ),
    );
  }
}

class _ConsultationFAB extends StatefulWidget {
  @override
  State<_ConsultationFAB> createState() => _ConsultationFABState();
}

class _ConsultationFABState extends State<_ConsultationFAB> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        final consultationBloc = context.read<ConsultationBloc>();
        final plantBloc = context.read<PlantBloc>();
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (ctx) => MultiBlocProvider(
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.92 : 1.0,
          _isPressed ? 0.92 : 1.0,
          1.0,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E7D32).withValues(alpha: _isPressed ? 0.3 : 0.4),
              blurRadius: _isPressed ? 6 : 12,
              offset: Offset(0, _isPressed ? 3 : 6),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.add_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text(
              'Yêu cầu tư vấn',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(20),
            ),
            child:
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFE53935)),
          ),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: _textMuted)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () =>
                context.read<ConsultationBloc>().add(LoadMyConsultations()),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

class _ConsultationEmptyState extends StatelessWidget {
  const _ConsultationEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded,
                size: 48, color: _primaryGreen),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chưa có yêu cầu tư vấn nào',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bắt đầu bằng cách tạo yêu cầu tư vấn mới',
            style: TextStyle(fontSize: 13, color: _textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Consultation Card ────────────────────────────────────────────────────────

class _ConsultationCard extends StatefulWidget {
  final ConsultationModel consultation;
  const _ConsultationCard({required this.consultation});

  @override
  State<_ConsultationCard> createState() => _ConsultationCardState();
}

class _ConsultationCardState extends State<_ConsultationCard> {
  bool _isPressed = false;

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFF9800);
      case 'in_progress':
      case 'accepted':
        return const Color(0xFF2196F3);
      case 'resolved':
      case 'completed':
        return const Color(0xFF43A047);
      case 'cancelled':
        return const Color(0xFF9E9E9E);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'in_progress':
      case 'accepted':
        return Icons.pending_actions_rounded;
      case 'resolved':
      case 'completed':
        return Icons.check_circle_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Chờ xử lý';
      case 'in_progress':
        return 'Đang xử lý';
      case 'accepted':
        return 'Đã chấp nhận';
      case 'resolved':
        return 'Đã giải quyết';
      case 'completed':
        return 'Hoàn thành';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.consultation;
    final statusColor = _getStatusColor(c.status);
    final statusBg = statusColor.withValues(alpha: 0.1);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        final consultationBloc = context.read<ConsultationBloc>();
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (ctx) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: consultationBloc),
                BlocProvider<ChatBloc>(create: (_) => GetIt.I<ChatBloc>()),
              ],
              child: ConsultationDetailPage(consultation: c),
            ),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.97 : 1.0,
          _isPressed ? 0.97 : 1.0,
          1.0,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isPressed ? 0.04 : 0.06),
              blurRadius: _isPressed ? 6 : 12,
              offset: Offset(0, _isPressed ? 2 : 4),
            ),
          ],
          border: Border.all(
            color: const Color(0xFFEEEEEE).withValues(alpha: 0.6),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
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
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getStatusIcon(c.status),
                              size: 13, color: statusColor),
                          const SizedBox(width: 5),
                          Text(
                            _getStatusLabel(c.status),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.grass,
                          size: 14, color: _primaryGreen),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.plantName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: _textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (c.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    c.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _textMuted,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (c.expertName != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person,
                                size: 12, color: Color(0xFF1976D2)),
                            const SizedBox(width: 5),
                            Text(
                              c.expertName!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1976D2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.hourglass_empty,
                                size: 12, color: Color(0xFFF57C00)),
                            SizedBox(width: 5),
                            Text(
                              'Đang chờ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF57C00),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Spacer(),
                    Icon(Icons.access_time_rounded,
                        size: 12, color: _textMuted.withValues(alpha: 0.6)),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(c.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: _textMuted.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inHours < 24) return '${diff.inHours}h trước';
    if (diff.inDays < 7) return '${diff.inDays}d trước';
    return '${date.day}/${date.month}';
  }
}

// ─── Create Consultation Page ─────────────────────────────────────────────────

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

  final List<String> _severityOptions = ['Mild', 'Moderate', 'Severe'];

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
    return BlocListener<ConsultationBloc, ConsultationState>(
      listener: (context, state) {
        if (state is ConsultationCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text('Gửi yêu cầu tư vấn thành công!'),
                ],
              ),
              backgroundColor: _primaryGreen,
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
          context.read<ConsultationBloc>().add(LoadMyConsultations());
        } else if (state is ConsultationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Lỗi: ${state.message}')),
                ],
              ),
              backgroundColor: const Color(0xFFE53935),
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: _surfaceLight,
        appBar: AppBar(
          backgroundColor: const Color(0xFF43A047),
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text('Yêu cầu tư vấn mới',
              style: TextStyle(fontWeight: FontWeight.bold)),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('1', 'Chọn cây cần tư vấn'),
                const SizedBox(height: 12),
                BlocBuilder<PlantBloc, PlantState>(
                  builder: (context, plantState) =>
                      _buildPlantSelector(plantState.plants),
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('2', 'Thông tin vấn đề'),
                const SizedBox(height: 12),
                _ModernTextField(
                  controller: _subjectController,
                  label: 'Tiêu đề',
                  hint: 'VD: Cây Monstera bị vàng lá',
                  icon: Icons.title_rounded,
                ),
                const SizedBox(height: 16),
                _ModernTextField(
                  controller: _descriptionController,
                  label: 'Mô tả vấn đề',
                  hint: 'Mô tả chi tiết vấn đề của cây...',
                  icon: Icons.description_rounded,
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                _buildSeveritySelector(),
                const SizedBox(height: 24),
                _buildSectionTitle('3', 'Chọn chuyên gia'),
                const SizedBox(height: 12),
                BlocBuilder<ExpertProfileBloc, ExpertProfileState>(
                  builder: (context, state) {
                    if (state is ExpertProfileLoading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (state is ExpertListLoaded) {
                      return _buildExpertSelector(state.experts);
                    }
                    if (state is ExpertProfileError) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Color(0xFFE53935)),
                            const SizedBox(width: 10),
                            Expanded(
                              child:
                                  Text('Lỗi: ${state.message}',
                                      style: const TextStyle(
                                          color: Color(0xFFE53935))),
                            ),
                          ],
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
                    return _ModernSubmitButton(
                      label: 'Gửi yêu cầu tư vấn',
                      icon: Icons.send_rounded,
                      isLoading: isLoading,
                      onPressed: isLoading ? null : _submitForm,
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String number, String title) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildPlantSelector(List<Plant> plants) {
    if (widget.plantId != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF43A047).withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _primaryGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.grass, color: _primaryGreen),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Cây được chọn',
                      style: TextStyle(
                          fontSize: 12,
                          color: _textMuted,
                          fontWeight: FontWeight.w500)),
                  Text(widget.plantName ?? 'ID: ${widget.plantId}',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _textDark)),
                ],
              ),
            ),
            const Icon(Icons.check_circle, color: _primaryGreen, size: 22),
          ],
        ),
      );
    }

    if (plants.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFF57C00)),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Bạn chưa có cây trồng nào. Vui lòng thêm cây ở trang chủ.',
                style: TextStyle(fontSize: 13, color: Color(0xFFF57C00)),
              ),
            ),
          ],
        ),
      );
    }

    if (_selectedPlantId == null && plants.isNotEmpty) {
      _selectedPlantId = plants.first.id;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<int>(
        initialValue: _selectedPlantId,
        decoration: InputDecoration(
          prefixIcon: Container(
            padding: const EdgeInsets.all(10),
            child: const Icon(Icons.grass, color: _primaryGreen),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        items: plants.map((plant) {
          return DropdownMenuItem(value: plant.id, child: Text(plant.plantName));
        }).toList(),
        onChanged: (value) => setState(() => _selectedPlantId = value),
        validator: (value) {
          if (value == null) return 'Vui lòng chọn cây cần tư vấn';
          return null;
        },
      ),
    );
  }

  Widget _buildSeveritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mức độ nghiêm trọng',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textDark)),
        const SizedBox(height: 10),
        Row(
          children: _severityOptions.map((severity) {
            final isSelected = _selectedSeverity == severity;
            final color = severity == 'Mild'
                ? const Color(0xFF43A047)
                : (severity == 'Moderate'
                    ? const Color(0xFFFF9800)
                    : const Color(0xFFE53935));
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedSeverity = severity),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withValues(alpha: 0.12) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? color : const Color(0xFFE0E0E0),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          severity == 'Mild'
                              ? Icons.sentiment_satisfied_rounded
                              : (severity == 'Moderate'
                                  ? Icons.sentiment_neutral_rounded
                                  : Icons.sentiment_dissatisfied_rounded),
                          size: 18,
                          color: isSelected ? color : _textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          severity,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? color : _textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildExpertSelector(List<ExpertProfileModel> experts) {
    if (experts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text('Không có chuyên gia nào sẵn sàng.',
              style: TextStyle(color: _textMuted)),
        ),
      );
    }

    return Column(
      children: experts.map((expert) {
        final isSelected = _selectedExpertId == expert.userId;
        final hasAvatar =
            expert.avatarUrl != null && expert.avatarUrl!.isNotEmpty;

        return GestureDetector(
          onTap: () => setState(() => _selectedExpertId = expert.userId),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE8F5E9)
                  : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? _primaryGreen
                    : const Color(0xFFEEEEEE),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: hasAvatar
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image(
                            image: NetworkImage(expert.avatarUrl!),
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, e, st) => const Icon(
                                Icons.person, color: _primaryGreen),
                          ),
                        )
                      : const Icon(Icons.person, color: _primaryGreen),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expert.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      if (expert.specialization != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          expert.specialization!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _primaryGreen,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: Color(0xFFFFB300)),
                          const SizedBox(width: 4),
                          Text(
                            expert.averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${expert.ratingCount})',
                            style: const TextStyle(
                              fontSize: 11,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: _primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.check, color: Colors.white, size: 16),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedPlantId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('Vui lòng chọn cây cần tư vấn'),
              ],
            ),
            backgroundColor: const Color(0xFFFF9800),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

// ─── Modern Form Widgets ──────────────────────────────────────────────────────

class _ModernTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;

  const _ModernTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Container(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: _primaryGreen, size: 22),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
                const BorderSide(color: _primaryGreen, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
                const BorderSide(color: Color(0xFFE53935), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Vui lòng nhập $label';
          }
          return null;
        },
      ),
    );
  }
}

class _ModernSubmitButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _ModernSubmitButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_ModernSubmitButton> createState() => _ModernSubmitButtonState();
}

class _ModernSubmitButtonState extends State<_ModernSubmitButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.97 : 1.0,
          _isPressed ? 0.97 : 1.0,
          1.0,
        ),
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E7D32)
                  .withValues(alpha: _isPressed ? 0.3 : 0.4),
              blurRadius: _isPressed ? 6 : 12,
              offset: Offset(0, _isPressed ? 3 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(widget.icon, color: Colors.white, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          widget.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Consultation Detail Page ──────────────────────────────────────────────────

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
        return const Color(0xFFFF9800);
      case 'in_progress':
      case 'accepted':
        return const Color(0xFF2196F3);
      case 'resolved':
      case 'completed':
        return const Color(0xFF43A047);
      case 'cancelled':
        return const Color(0xFF9E9E9E);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  void _showRatingDialog(BuildContext context) {
    int selectedStars = 5;
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogCtx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 24,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: StatefulBuilder(
          builder: (stateCtx, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 28, color: Color(0xFFFFB300)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Đánh giá chuyên gia',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.close, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bạn hài lòng thế nào với chuyên gia ${_currentConsultation?.expertName ?? ""}?',
                style: const TextStyle(fontSize: 14, color: _textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () =>
                        setDialogState(() => selectedStars = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        i < selectedStars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: const Color(0xFFFFB300),
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Nhận xét chi tiết (không bắt buộc)...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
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
                    backgroundColor: _primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Gửi đánh giá',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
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
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text('Cảm ơn bạn đã đánh giá chuyên gia!'),
                ],
              ),
              backgroundColor: _primaryGreen,
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          context
              .read<ConsultationBloc>()
              .add(LoadConsultationDetail(_consultationId));
        } else if (chatState is ChatRatingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi đánh giá: ${chatState.message}'),
              backgroundColor: const Color(0xFFE53935),
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: _surfaceLight,
        body: BlocConsumer<ConsultationBloc, ConsultationState>(
          listener: (context, state) {
            if (state is ConsultationDetailLoaded) {
              setState(() => _currentConsultation = state.consultation);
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
            final isCompleted =
                statusLower == 'completed' || statusLower == 'resolved';
            final isAccepted =
                statusLower == 'accepted' || statusLower == 'in_progress';
            final statusColor = _getStatusColor(c.status);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 140,
                  floating: false,
                  pinned: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: const Color(0xFF43A047),
                  foregroundColor: Colors.white,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF43A047),
                            Color(0xFF2E7D32),
                            Color(0xFF1B5E20),
                          ],
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    icon: const Icon(Icons.arrow_back_rounded,
                                        color: Colors.white),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.description_rounded,
                                      color: Colors.white, size: 24),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Chi tiết yêu cầu',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      c.status,
                                      style: TextStyle(
                                        color: statusColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Subject & Info Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.subject,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                Icons.grass_rounded,
                                'Cây',
                                c.plantName,
                                const Color(0xFF43A047),
                              ),
                              const SizedBox(height: 12),
                              _buildDetailRow(
                                Icons.warning_amber_rounded,
                                'Mức độ',
                                c.severity,
                                const Color(0xFFFF9800),
                              ),
                              const SizedBox(height: 12),
                              _buildDetailRow(
                                Icons.calendar_today_rounded,
                                'Ngày gửi',
                                _formatDate(c.createdAt),
                                const Color(0xFF607D8B),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Description Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE3F2FD),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.info_outline_rounded,
                                        size: 18, color: Color(0xFF1976D2)),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Mô tả vấn đề',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: _textDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                c.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _textMuted,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Expert Card
                        if (c.expertName != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF1976D2).withValues(alpha: 0.1),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE3F2FD),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.person_rounded,
                                          size: 18, color: Color(0xFF1976D2)),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Phản hồi từ: ${c.expertName}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1976D2),
                                      ),
                                    ),
                                  ],
                                ),
                                if (c.expertNotes != null &&
                                    c.expertNotes!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  _buildNoteRow(
                                      'Ghi chú:', c.expertNotes!, const Color(0xFF455A64)),
                                ],
                                if (c.recommendations != null &&
                                    c.recommendations!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  _buildNoteRow('Khuyến nghị:',
                                      c.recommendations!, const Color(0xFF2E7D32)),
                                ],
                              ],
                            ),
                          ),
                        ],

                        // Rating Card
                        if (isCompleted && c.ratingScore != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFB300).withValues(alpha: 0.2),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        size: 22, color: Color(0xFFFFB300)),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Đánh giá của bạn',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFF57C00),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < c.ratingScore!
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: const Color(0xFFFFB300),
                                      size: 24,
                                    ),
                                  ),
                                ),
                                if (c.ratingComment != null &&
                                    c.ratingComment!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    '"${c.ratingComment}"',
                                    style: const TextStyle(
                                      fontStyle: FontStyle.italic,
                                      color: _textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Action Buttons
                        if (c.expertId != null && isAccepted)
                          _ActionButton(
                            label: 'Mở Chat với Chuyên gia',
                            icon: Icons.chat_rounded,
                            gradient: const [Color(0xFF43A047), Color(0xFF2E7D32)],
                            onPressed: () => _openChat(context, c),
                          ),
                        if (c.expertId != null && isCompleted) ...[
                          Row(
                            children: [
                              Expanded(
                                child: _ActionButton(
                                  label: 'Lịch sử Chat',
                                  icon: Icons.history_rounded,
                                  gradient: const [Color(0xFF1976D2), Color(0xFF1565C0)],
                                  onPressed: () => _openChat(context, c,
                                      readOnly: true),
                                ),
                              ),
                              if (c.ratingScore == null) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _ActionButton(
                                    label: 'Đánh giá',
                                    icon: Icons.star_rounded,
                                    gradient: const [
                                      Color(0xFFFF9800),
                                      Color(0xFFF57C00)
                                    ],
                                    onPressed: () => _showRatingDialog(context),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: _textMuted),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNoteRow(String title, String content, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: color.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: const TextStyle(fontSize: 13, color: _textDark, height: 1.4),
        ),
      ],
    );
  }

  void _openChat(BuildContext context, ConsultationModel c, {bool readOnly = false}) {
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
            readOnly: readOnly,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _ActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onPressed,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.96 : 1.0,
          _isPressed ? 0.96 : 1.0,
          1.0,
        ),
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: widget.gradient),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: widget.gradient.first.withValues(alpha: _isPressed ? 0.3 : 0.4),
              blurRadius: _isPressed ? 6 : 12,
              offset: Offset(0, _isPressed ? 3 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../data/models/chat_models.dart';
import '../../domain/repositories/consultation_repository.dart';
import '../bloc/expert_profile_bloc.dart';
import '../bloc/expert_profile_event.dart';
import '../bloc/expert_profile_state.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/consultation_bloc.dart';
import '../bloc/consultation_event.dart';
import 'expert_chat_page.dart';
import 'consultation_pages.dart';

/// Trang lựa chọn chuyên gia - tải dữ liệu thực từ API backend
class ExpertSelectionPage extends StatelessWidget {
  const ExpertSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExpertProfileBloc>(
      create: (_) => GetIt.I<ExpertProfileBloc>(),
      child: const ExpertSelectionPageContent(),
    );
  }
}

class ExpertSelectionPageContent extends StatefulWidget {
  const ExpertSelectionPageContent({super.key});

  @override
  State<ExpertSelectionPageContent> createState() => _ExpertSelectionPageContentState();
}

class _ExpertSelectionPageContentState extends State<ExpertSelectionPageContent> {
  final _searchController = TextEditingController();
  List<ExpertProfileModel> _filtered = [];
  List<ExpertProfileModel> _all = [];
  int? _loadingExpertId;

  @override
  void initState() {
    super.initState();
    context.read<ExpertProfileBloc>().add(LoadAllExperts());
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : _all
              .where((e) =>
                  e.name.toLowerCase().contains(q) ||
                  (e.specialization?.toLowerCase().contains(q) ?? false))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết nối chuyên gia'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Lịch sử tư vấn',
            onPressed: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider<ConsultationBloc>(
                    create: (_) => GetIt.I<ConsultationBloc>()..add(LoadMyConsultations()),
                    child: const ConsultationListPage(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<ExpertProfileBloc, ExpertProfileState>(
        listener: (context, state) {
          if (state is ExpertListLoaded) {
            setState(() {
              _all = state.experts;
              _filtered = _all;
            });
          }
        },
        builder: (context, state) {
          if (state is ExpertProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ExpertProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64, color: Colors.red.shade300),
                  const SizedBox(height: 12),
                  Text('Không tải được danh sách chuyên gia',
                      style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context
                        .read<ExpertProfileBloc>()
                        .add(LoadAllExperts()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo tên hoặc lĩnh vực...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: Colors.green.shade500, width: 1.5),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
              ),
              Expanded(
                child: _filtered.isEmpty && state is! ExpertProfileLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline,
                                size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text('Không tìm thấy chuyên gia phù hợp',
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 16)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) =>
                            _buildExpertCard(_filtered[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildExpertCard(ExpertProfileModel expert) {
    final hasAvatar = expert.avatarUrl != null && expert.avatarUrl!.isNotEmpty;
    final isLoading = _loadingExpertId == expert.userId;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: InkWell(
        onTap: _loadingExpertId != null
            ? null
            : () async {
                setState(() {
                  _loadingExpertId = expert.userId;
                });

                try {
                  final repo = GetIt.I<ConsultationRepository>();
                  final consultation = await repo.getOrCreateActiveConsultation(expert.userId);
                  
                  if (mounted) {
                    setState(() {
                      _loadingExpertId = null;
                    });
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider<ChatBloc>(
                          create: (_) => GetIt.I<ChatBloc>(),
                          child: ExpertChatPage(
                            consultationId: consultation.id,
                            expertUserId: expert.userId,
                            expertName: expert.name,
                            expertSpecialty: expert.specialization ?? 'Chuyên gia cây trồng',
                            expertAvatarUrl: expert.avatarUrl,
                          ),
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    setState(() {
                      _loadingExpertId = null;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Lỗi kết nối chuyên gia: $e')),
                    );
                  }
                }
              },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.green.shade50,
                backgroundImage:
                    hasAvatar ? NetworkImage(expert.avatarUrl!) : null,
                child: hasAvatar
                    ? null
                    : Icon(Icons.person,
                        size: 32, color: Colors.green.shade700),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expert.name,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                    if (expert.specialization != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        expert.specialization!,
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                    if (expert.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        expert.description!,
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          expert.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${expert.ratingCount} đánh giá)',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isLoading ? Colors.green.shade400 : Colors.green.shade600,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Tư vấn ngay',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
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
  }
}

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

const _primaryGreen = Color(0xFF2E7D32);
const _surfaceLight = Color(0xFFF5F7FA);
const _textDark = Color(0xFF1A1A2E);
const _textMuted = Color(0xFF8E99A4);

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
  State<ExpertSelectionPageContent> createState() =>
      _ExpertSelectionPageContentState();
}

class _ExpertSelectionPageContentState
    extends State<ExpertSelectionPageContent> {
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
      backgroundColor: _surfaceLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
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
                    colors: [
                      Color(0xFFFF7043),
                      Color(0xFFFF5722),
                    ],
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
                              'Kết nối chuyên gia',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Chọn chuyên gia phù hợp để được tư vấn',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider<ConsultationBloc>(
                        create: (_) =>
                            GetIt.I<ConsultationBloc>()..add(LoadMyConsultations()),
                        child: const ConsultationListPage(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.history_rounded),
                tooltip: 'Lịch sử tư vấn',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _ModernSearchBar(controller: _searchController),
            ),
          ),
          BlocConsumer<ExpertProfileBloc, ExpertProfileState>(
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
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is ExpertProfileError) {
                return SliverFillRemaining(
                  child: _ExpertErrorState(message: state.message),
                );
              }
              if (_filtered.isEmpty) {
                return SliverFillRemaining(
                  child: _ExpertEmptyState(query: _searchController.text),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _ExpertCard(
                      expert: _filtered[i],
                      isLoading: _loadingExpertId == _filtered[i].userId,
                      onTap: () => _connectToExpert(_filtered[i]),
                    ),
                    childCount: _filtered.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _connectToExpert(ExpertProfileModel expert) async {
    setState(() => _loadingExpertId = expert.userId);
    try {
      final repo = GetIt.I<ConsultationRepository>();
      final consultation =
          await repo.getOrCreateActiveConsultation(expert.userId);

      if (!mounted) return;
      setState(() => _loadingExpertId = null);
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider<ChatBloc>(
            create: (_) => GetIt.I<ChatBloc>(),
            child: ExpertChatPage(
              consultationId: consultation.id,
              expertUserId: expert.userId,
              expertName: expert.name,
              expertSpecialty:
                  expert.specialization ?? 'Chuyên gia cây trồng',
              expertAvatarUrl: expert.avatarUrl,
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _loadingExpertId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text('Lỗi: $e')),
              ],
            ),
            backgroundColor: const Color(0xFFE53935),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }
}

class _ModernSearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _ModernSearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm theo tên hoặc lĩnh vực...',
          hintStyle: const TextStyle(color: _textMuted),
          prefixIcon: Container(
            padding: const EdgeInsets.all(12),
            child: const Icon(Icons.search_rounded, color: _primaryGreen),
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: _textMuted),
                  onPressed: () => controller.clear(),
                )
              : null,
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
            borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

class _ExpertErrorState extends StatelessWidget {
  final String message;
  const _ExpertErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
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
              child: const Icon(Icons.error_outline_rounded,
                  size: 48, color: Color(0xFFE53935)),
            ),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: _textMuted)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () =>
                  context.read<ExpertProfileBloc>().add(LoadAllExperts()),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpertEmptyState extends StatelessWidget {
  final String query;
  const _ExpertEmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.search_off_rounded,
                  size: 48, color: _textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              query.isEmpty
                  ? 'Không có chuyên gia nào'
                  : 'Không tìm thấy "$query"',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Thử tìm kiếm với từ khóa khác',
              style: TextStyle(fontSize: 13, color: _textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpertCard extends StatefulWidget {
  final ExpertProfileModel expert;
  final bool isLoading;
  final VoidCallback onTap;

  const _ExpertCard({
    required this.expert,
    required this.isLoading,
    required this.onTap,
  });

  @override
  State<_ExpertCard> createState() => _ExpertCardState();
}

class _ExpertCardState extends State<_ExpertCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final hasAvatar =
        widget.expert.avatarUrl != null && widget.expert.avatarUrl!.isNotEmpty;
    final ratingColor = widget.expert.averageRating >= 4.0
        ? const Color(0xFF43A047)
        : (widget.expert.averageRating >= 3.0
            ? const Color(0xFFFF9800)
            : const Color(0xFFE53935));

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.isLoading ? null : widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.98 : 1.0,
          _isPressed ? 0.98 : 1.0,
          1.0,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isPressed ? 0.04 : 0.06),
              blurRadius: _isPressed ? 8 : 16,
              offset: Offset(0, _isPressed ? 2 : 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2E7D32).withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: hasAvatar
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image(
                            image: NetworkImage(widget.expert.avatarUrl!),
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, e, st) => const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        )
                      : const Icon(Icons.person, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.expert.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      if (widget.expert.specialization != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.expert.specialization!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: _primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (widget.expert.description != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          widget.expert.description!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _textMuted,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: ratingColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 14, color: Color(0xFFFFB300)),
                                const SizedBox(width: 4),
                                Text(
                                  widget.expert.averageRating
                                      .toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: ratingColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '(${widget.expert.ratingCount} đánh giá)',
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
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: widget.isLoading
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
                          ),
                    color: widget.isLoading
                        ? const Color(0xFFE0E0E0)
                        : null,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: widget.isLoading
                        ? null
                        : [
                            BoxShadow(
                              color: const Color(0x40FF5722),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                  ),
                  child: widget.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_rounded,
                                color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Tư vấn',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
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
    );
  }
}

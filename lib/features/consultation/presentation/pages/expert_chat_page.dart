import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/models/chat_models.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';

const _tokenKey = 'access_token';

/// Trang chat thời gian thực giữa người dùng và chuyên gia
/// Sử dụng SignalR WebSocket kết nối đến ChatHub của backend
class ExpertChatPage extends StatefulWidget {
  final int consultationId;
  final int expertUserId;
  final String expertName;
  final String expertSpecialty;
  final String? expertAvatarUrl;
  final bool readOnly;

  const ExpertChatPage({
    super.key,
    required this.consultationId,
    required this.expertUserId,
    required this.expertName,
    required this.expertSpecialty,
    this.expertAvatarUrl,
    this.readOnly = false,
  });

  @override
  State<ExpertChatPage> createState() => _ExpertChatPageState();
}

class _ExpertChatPageState extends State<ExpertChatPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // Current user's ID to differentiate "my" messages from expert's
  int _currentUserId = 0;
  int _currentPage = 1;
  final bool _hasMoreMessages = true;
  late ChatBloc _chatBloc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatBloc = context.read<ChatBloc>();
  }

  @override
  void initState() {
    super.initState();
    _initChat();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _chatBloc.add(DisconnectChat(consultationId: widget.consultationId));
    super.dispose();
  }

  Future<void> _initChat() async {
    final token = await _secureStorage.read(key: _tokenKey) ?? '';
    final userIdStr = await _secureStorage.read(key: 'user_id') ?? '0';
    setState(() {
      _currentUserId = int.tryParse(userIdStr) ?? 0;
    });

    if (!mounted) return;
    _chatBloc.add(InitChatConnection(
          consultationId: widget.consultationId,
          token: token,
        ));
  }

  void _onScroll() {
    if (_scrollController.position.pixels <= 50 &&
        _hasMoreMessages &&
        _chatBloc.state is ChatConnected) {
      final current = _chatBloc.state as ChatConnected;
      if (!current.isLoadingHistory) {
        _currentPage++;
        _chatBloc.add(LoadChatHistory(
              consultationId: widget.consultationId,
              page: _currentPage,
            ));
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendTextMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    _chatBloc.add(SendChatMessage(
      consultationId: widget.consultationId,
      content: text,
      senderUserId: _currentUserId,
    ));
    _scrollToBottom();
  }

  Future<void> _pickAndSendImage() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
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
              const Text(
                'Chọn ảnh đính kèm',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ImageSourceOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Thư viện',
                      color: const Color(0xFF1976D2),
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ImageSourceOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Máy ảnh',
                      color: const Color(0xFF43A047),
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      final file = await picker.pickImage(
          source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 75);
      if (file != null && mounted) {
        final bytes = await file.readAsBytes();
        final extension = file.path.split('.').last.toLowerCase();
        final format = extension == 'png' ? 'png' : 'jpeg';
        final base64String =
            'data:image/$format;base64,${base64Encode(bytes)}';

        _chatBloc.add(SendChatMessage(
          consultationId: widget.consultationId,
          content: 'Đã gửi một ảnh',
          attachmentUrl: base64String,
          senderUserId: _currentUserId,
        ));
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi chọn ảnh: $e')));
      }
    }
  }

  void _showRatingDialog(BuildContext context) {
    int selectedStars = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: const Text('Đánh giá chuyên gia'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'Phiên tư vấn với ${widget.expertName} đã kết thúc. Bạn hài lòng thế nào?'),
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
                      size: 36,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  hintText: 'Nhận xét (không bắt buộc)...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Bỏ qua'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                _chatBloc.add(RateExpert(
                      consultationId: widget.consultationId,
                      ratingScore: selectedStars,
                      comment: commentController.text.trim().isEmpty
                          ? null
                          : commentController.text.trim(),
                    ));
              },
              child: const Text('Gửi đánh giá'),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider _resolveImage(String path) {
    if (path.startsWith('http')) return NetworkImage(path);
    if (path.startsWith('data:image/') && path.contains(';base64,')) {
      return MemoryImage(base64Decode(path.split(';base64,').last));
    }
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is ChatConnected) {
          _scrollToBottom();
        }
        if (state is ChatRatingSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cảm ơn bạn đã đánh giá chuyên gia!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        if (state is ChatRatingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi đánh giá: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        if (state is ChatError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            if (state is ChatConnecting || state is ChatInitial) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Đang kết nối đến phòng chat...'),
                  ],
                ),
              );
            }

            if (state is ChatError && state is! ChatConnected) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off, size: 64, color: Colors.red.shade300),
                    const SizedBox(height: 12),
                    Text(state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade700)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _initChat,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Kết nối lại'),
                    ),
                  ],
                ),
              );
            }

            final messages =
                state is ChatConnected ? state.messages : <ChatMessageModel>[];
            final isSending =
                state is ChatConnected ? state.isSending : false;
            final isLoadingHistory =
                state is ChatConnected ? state.isLoadingHistory : false;

            return Column(
              children: [
                // Loading thêm tin nhắn cũ
                if (isLoadingHistory)
                  LinearProgressIndicator(
                      color: Colors.green.shade400, minHeight: 2),

                // Danh sách tin nhắn
                Expanded(
                  child: messages.isEmpty
                      ? Center(
                          child: Text(
                            'Bắt đầu cuộc trò chuyện với ${widget.expertName}!',
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: messages.length,
                          itemBuilder: (ctx, i) {
                            final msg = messages[i];
                            final isMe = msg.senderId == _currentUserId;
                            return _buildMessageBubble(msg, isMe);
                          },
                        ),
                ),

                // Thanh nhập liệu hoặc banner thông báo readOnly
                widget.readOnly
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          border: Border(top: BorderSide(color: Colors.grey.shade200)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Phiên tư vấn đã đóng. Bạn chỉ có thể xem lịch sử chat.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : _buildInputBar(isSending),
              ],
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final hasAvatar = widget.expertAvatarUrl != null &&
        widget.expertAvatarUrl!.isNotEmpty;
    return AppBar(
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.green.shade50,
            backgroundImage:
                hasAvatar ? NetworkImage(widget.expertAvatarUrl!) : null,
            child: hasAvatar
                ? null
                : Icon(Icons.person, color: Colors.green.shade700),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.expertName,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
                Text(widget.expertSpecialty,
                    style: TextStyle(
                        fontSize: 10, color: Colors.green.shade100),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.green.shade700,
      foregroundColor: Colors.white,
      elevation: 1,
      actions: [
        BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            // Hiển thị nút rating khi có consultationId hợp lệ và không ở chế độ readOnly
            if (widget.consultationId > 0 && !widget.readOnly) {
              return IconButton(
                icon: const Icon(Icons.star_border),
                tooltip: 'Đánh giá chuyên gia',
                onPressed: () => _showRatingDialog(context),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildMessageBubble(ChatMessageModel message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? Colors.green.shade700 : Colors.grey.shade100,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft:
                isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight:
                isMe ? Radius.zero : const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tên người gửi (chỉ hiển thị cho tin của đối phương)
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  message.senderName,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700),
                ),
              ),

            // Nội dung văn bản
            if (message.content != null)
              Text(
                message.content!,
                style: TextStyle(
                    color: isMe ? Colors.white : Colors.black87,
                    fontSize: 15),
              ),

            // Ảnh đính kèm
            if (message.attachmentUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image(
                  image: _resolveImage(message.attachmentUrl!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 180,
                ),
              ),

            const SizedBox(height: 4),

            // Timestamp + trạng thái đọc
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Spacer(),
                Text(
                  DateFormat('HH:mm').format(message.createdAt.toLocal()),
                  style: TextStyle(
                      color: isMe ? Colors.white70 : Colors.grey.shade500,
                      fontSize: 10),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 12,
                    color: message.isRead ? Colors.lightBlueAccent : Colors.white60,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(bool isSending) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.image, color: Colors.green.shade700),
              onPressed: _pickAndSendImage,
            ),
            Expanded(
              child: TextField(
                controller: _textController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Nhập tin nhắn tư vấn...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onSubmitted: (_) => _sendTextMessage(),
              ),
            ),
            isSending
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: Icon(Icons.send, color: Colors.green.shade700),
                    onPressed: _sendTextMessage,
                  ),
          ],
        ),
      ),
    );
  }
}

class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ImageSourceOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

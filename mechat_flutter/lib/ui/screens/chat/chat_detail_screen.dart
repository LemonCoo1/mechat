import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../components/common/avatar.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../services/api_service.dart';
import '../../../services/websocket_service.dart';
import '../../../repositories/auth_repository.dart';
import '../../../models/api_models.dart';
import '../../../models/websocket_models.dart';

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String chatType;
  final int? targetUserId;
  final String? targetName;
  final String? targetAvatar;

  const ChatDetailScreen({
    required this.chatId,
    this.chatType = 'single',
    this.targetUserId,
    this.targetName,
    this.targetAvatar,
    super.key,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];

  int? _currentUserId;
  int? _toUserId;
  StreamSubscription? _messageSubscription;
  StreamSubscription? _connectionSubscription;
  StreamSubscription? _typingSubscription;

  bool _isLoading = true;
  bool _isConnected = false;
  bool _isTyping = false;
  String _typingUser = '';

  @override
  void initState() {
    super.initState();
    _initData();
    _setupWebSocket();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _connectionSubscription?.cancel();
    _typingSubscription?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final userId = await AuthRepository().getUserId();
    setState(() => _currentUserId = userId);

    // 如果已经通过参数传递了目标用户ID，直接使用
    if (widget.targetUserId != null) {
      setState(() => _toUserId = widget.targetUserId);
    } else {
      // Parse toUserId from chatId
      // 格式1: "fromId_toId" (旧格式)
      // 格式2: "1_minId_maxId" (新格式 - 与后端一致)
      final ids = widget.chatId.split('_');
      if (ids.length == 3) {
        // 新格式: "1_minId_maxId"
        final id1 = int.tryParse(ids[1]);
        final id2 = int.tryParse(ids[2]);
        if (id1 != null && id2 != null) {
          // 找出对方的ID
          setState(() => _toUserId = id1 == userId ? id2 : id1);
        }
      } else if (ids.length == 2) {
        // 旧格式: "fromId_toId"
        final otherId = int.tryParse(ids.first);
        final myId = int.tryParse(ids.last);
        if (otherId != null && myId != null && myId == userId) {
          setState(() => _toUserId = otherId);
        } else {
          setState(() => _toUserId = int.tryParse(ids.last));
        }
      }
    }

    await _loadMessages();
  }

  void _setupWebSocket() {
    // Listen for connection status
    _connectionSubscription = WebSocketService().connectionStream.listen((
      isConnected,
    ) {
      setState(() => _isConnected = isConnected);
    });

    // Listen for typing events
    _typingSubscription = WebSocketService().typingStream.listen((typingEvent) {
      if (typingEvent.conversationId == widget.chatId) {
        setState(() {
          _isTyping = typingEvent.isTyping;
          _typingUser = typingEvent.userId;
        });
      }
    });

    // Listen for incoming messages
    _messageSubscription = WebSocketService().messageStream.listen((
      messageData,
    ) {
      print('==================== 收到消息事件 ====================');
      print('消息数据类型: ${messageData.runtimeType}');
      print('消息数据: $messageData');

      if (messageData is ChatMessageEvent) {
        final event = messageData;
        print('ChatMessageEvent - conversationId: ${event.conversationId}');
        print('ChatMessageEvent - message content: ${event.message.content}');
        print('当前页面 chatId: ${widget.chatId}');
        print('会话ID比较结果: ${event.conversationId.toString()} == ${widget.chatId.toString()} => ${event.conversationId.toString() == widget.chatId.toString()}');

        // 使用字符串比较，避免类型不一致问题
        if (event.conversationId.toString() == widget.chatId.toString()) {
          print('✓ 会话ID匹配，添加消息到列表');
          setState(() {
            _messages.add(
              Message(
                id: event.message.id,
                content: event.message.content,
                timestamp: event.message.timestamp,
                isSelf: event.message.isSelf,
                senderName: event.message.senderName,
              ),
            );
          });
          _scrollToBottom();
        } else {
          print('✗ 会话ID不匹配，消息不显示在当前页面');
        }
      }
      print('====================================================');
    });
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    try {
      final response = await ApiService().getChatHistory(
        widget.chatId,
        page: 1,
        size: 50,
      );

      if (response.success && response.data != null) {
        final chatMessages = response.data!;
        setState(() {
          _messages.clear();
          // 后端返回的消息是倒序的（最新在前），需要反转为正序（最旧在前）
          // 这样 ListView 中最新消息会显示在底部
          final reversedMessages = chatMessages.reversed.toList();
          for (var msg in reversedMessages) {
            final uiMessage = msg.toUiMessage(_currentUserId ?? 0);
            _messages.add(
              Message(
                id: uiMessage.id,
                content: uiMessage.content,
                timestamp: uiMessage.timestamp,
                isSelf: uiMessage.isSelf,
                senderName: uiMessage.senderName,
              ),
            );
          }
        });
        _scrollToBottom();
      }
    } catch (e) {
      print('Load messages error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: AppAnimations.normal,
            curve: AppAnimations.easeOutCubic,
          );
        }
      });
    }
  }

  void _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _toUserId == null) return;

    // Add message locally for immediate feedback
    final tempMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      timestamp: DateTime.now(),
      isSelf: true,
    );

    setState(() {
      _messages.add(tempMessage);
    });

    _messageController.clear();
    _scrollToBottom();

    // Send via WebSocket (will auto-reconnect if disconnected)
    await WebSocketService().sendChatMessage(_toUserId!, content);
  }

  void _handleMessageTap(Message message) {
    // 显示消息选项
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _MessageOptionsSheet(
        message: message,
        onCopy: () {
          Clipboard.setData(ClipboardData(text: message.content));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已复制'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        onDelete: () {
          setState(() => _messages.remove(message));
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.surface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.onSurface),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.targetName ?? '聊天', style: AppTextStyles.titleLarge),
          if (_isTyping)
            Text(
              '$_typingUser 正在输入...',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.primary,
              ),
            )
          else
            Text(
              '在线',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.onlineIndicator,
              ),
            ),
        ],
      ),
      leadingWidth: 60,
      actions: [
        IconButton(
          icon: const Icon(Icons.phone_outlined, color: AppColors.primary),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.videocam_outlined, color: AppColors.primary),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.onSurface),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.md,
      ),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final showTimestamp =
            index == 0 ||
            _messages[index - 1].timestamp.day != message.timestamp.day;

        return Column(
          children: [
            if (showTimestamp)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusSmall,
                      ),
                    ),
                    child: Text(
                      _formatDate(message.timestamp),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            _MessageBubble(
              message: message,
              onTap: () => _handleMessageTap(message),
              targetAvatar: widget.targetAvatar,
            ),
          ],
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppSpacing.shadowMd,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.mic_outlined),
              color: AppColors.iconSecondary,
              onPressed: () {},
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: '输入消息...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.sentiment_satisfied_outlined),
                      color: AppColors.iconSecondary,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              color: AppColors.iconSecondary,
              onPressed: () {},
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return '今天 ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.month}月${date.day}日';
    }
  }
}

class Message {
  final String id;
  final String content;
  final DateTime timestamp;
  final bool isSelf;
  final String? senderName;
  final String? avatarUrl;

  Message({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.isSelf,
    this.senderName,
    this.avatarUrl,
  });
}

class _MessageBubble extends StatefulWidget {
  final Message message;
  final VoidCallback onTap;
  final String? targetAvatar;

  const _MessageBubble({
    required this.message,
    required this.onTap,
    this.targetAvatar,
  });

  @override
  State<_MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSelf = widget.message.isSelf;

    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Align(
          alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            constraints: const BoxConstraints(maxWidth: 280),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: isSelf
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                if (!isSelf) ...[
                  AppAvatar(
                    name: widget.message.senderName ?? '',
                    url: widget.targetAvatar,
                    size: AppSpacing.avatarSizeMedium,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelf ? AppColors.primaryGradient : null,
                      color: isSelf ? null : AppColors.bubbleOther,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isSelf ? 16 : 4),
                        bottomRight: Radius.circular(isSelf ? 4 : 16),
                      ),
                      boxShadow: isSelf ? AppSpacing.shadowSm : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.message.content,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: isSelf
                                ? AppColors.bubbleSelfText
                                : AppColors.bubbleOtherText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _formatTime(widget.message.timestamp),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isSelf
                                ? Colors.white70
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class _MessageOptionsSheet extends StatelessWidget {
  final Message message;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const _MessageOptionsSheet({
    required this.message,
    required this.onCopy,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy, color: AppColors.primary),
              title: const Text('复制'),
              onTap: onCopy,
            ),
            ListTile(
              leading: const Icon(Icons.forward, color: AppColors.primary),
              title: const Text('转发'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现转发
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.bookmark_border,
                color: AppColors.primary,
              ),
              title: const Text('收藏'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现收藏
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text('删除', style: TextStyle(color: AppColors.error)),
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

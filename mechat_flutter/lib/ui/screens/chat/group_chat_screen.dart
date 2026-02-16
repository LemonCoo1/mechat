import 'package:flutter/material.dart';
import 'dart:async';
import '../../components/common/avatar.dart';
import '../../components/chat/chat_input_bar.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../services/api_service.dart';
import '../../../services/websocket_service.dart';
import '../../../repositories/auth_repository.dart';
import '../../../models/api_models.dart';
import '../../../models/websocket_models.dart';

class UiGroupMessage {
  final String id;
  final String content;
  final DateTime timestamp;
  final String senderName;
  final bool isSelf;
  final String? avatarUrl;

  UiGroupMessage({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.senderName,
    required this.isSelf,
    this.avatarUrl,
  });
}

class GroupChatScreen extends StatefulWidget {
  final String groupId;

  const GroupChatScreen({required this.groupId, super.key});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<UiGroupMessage> _messages = [];

  int? _currentUserId;
  int? _groupId;
  StreamSubscription? _messageSubscription;

  bool _isLoading = true;
  String _groupName = '群聊';
  int _memberCount = 0;

  @override
  void initState() {
    super.initState();
    _initData();
    _setupWebSocket();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _scrollController.dispose();
    if (_groupId != null) {
      WebSocketService().leaveGroup(_groupId!);
    }
    super.dispose();
  }

  Future<void> _initData() async {
    final userId = await AuthRepository().getUserId();
    final groupIdInt = int.tryParse(widget.groupId);
    setState(() {
      _currentUserId = userId;
      _groupId = groupIdInt;
    });

    if (groupIdInt != null) {
      await _loadGroupInfo(groupIdInt);
      WebSocketService().joinGroup(groupIdInt);
    }

    await _loadMessages();
  }

  Future<void> _loadGroupInfo(int groupId) async {
    try {
      final response = await ApiService().getGroupInfo(groupId);
      if (response.success && response.data != null) {
        setState(() {
          _groupName = response.data!.name;
          _memberCount = response.data!.memberCount ?? 0;
        });
      }
    } catch (e) {
      print('Load group info error: $e');
    }
  }

  void _setupWebSocket() {
    _messageSubscription = WebSocketService().messageStream.listen((
      messageData,
    ) {
      if (messageData is GroupMessageEvent) {
        final event = messageData;
        if (event.groupId == widget.groupId) {
          // 如果是自己发送的消息，跳过（本地已经添加过了）
          if (event.message.isSelf) {
            return;
          }
          setState(() {
            _messages.add(
              UiGroupMessage(
                id: event.message.id,
                content: event.message.content,
                timestamp: event.message.timestamp,
                senderName: event.message.senderName,
                isSelf: event.message.isSelf,
              ),
            );
          });
          _scrollToBottom();
        }
      }
    });
  }

  Future<void> _loadMessages() async {
    if (_groupId == null) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiService().getGroupChatHistory(
        _groupId!,
        page: 1,
        size: 50,
      );

      if (response.success && response.data != null) {
        final groupMessages = response.data!;
        setState(() {
          _messages.clear();
          for (var msg in groupMessages) {
            final uiMessage = msg.toUiMessage(_currentUserId.toString());
            _messages.add(
              UiGroupMessage(
                id: uiMessage.id,
                content: uiMessage.content,
                timestamp: uiMessage.timestamp,
                senderName: uiMessage.senderName,
                isSelf: uiMessage.isSelf,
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

  void _sendMessage(String content) {
    if (_groupId == null) return;

    final tempMessage = UiGroupMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      timestamp: DateTime.now(),
      senderName: '我',
      isSelf: true,
    );

    setState(() {
      _messages.add(tempMessage);
    });
    _scrollToBottom();

    WebSocketService().sendGroupChatMessage(_groupId!, content);
  }

  void _handleMessageTap(UiGroupMessage message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _GroupMessageOptionsSheet(
        message: message,
        onCopy: () {
          Navigator.pop(context);
        },
        onReply: () {
          Navigator.pop(context);
        },
        onAt: () {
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
          ChatInputBar(onSend: _sendMessage, hintText: '输入消息...'),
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
          Text(_groupName, style: AppTextStyles.titleLarge),
          Text(
            '$_memberCount 名成员',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.onSurfaceVariant,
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
          icon: const Icon(Icons.group_outlined, color: AppColors.primary),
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
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_messages.isEmpty) {
      return Center(
        child: Text(
          '暂无消息',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      );
    }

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
            _GroupMessageBubble(
              message: message,
              onTap: () => _handleMessageTap(message),
            ),
          ],
        );
      },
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

class _GroupMessageBubble extends StatelessWidget {
  final UiGroupMessage message;
  final VoidCallback onTap;

  const _GroupMessageBubble({required this.message, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelf = message.isSelf;

    return GestureDetector(
      onTap: onTap,
      child: Align(
        alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          constraints: const BoxConstraints(maxWidth: 280),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isSelf) ...[
                AppAvatar(
                  name: message.senderName,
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isSelf) ...[
                        Text(
                          message.senderName,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                      ],
                      Text(
                        message.content,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isSelf
                              ? AppColors.bubbleSelfText
                              : AppColors.bubbleOtherText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _formatTime(message.timestamp),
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
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class _GroupMessageOptionsSheet extends StatelessWidget {
  final UiGroupMessage message;
  final VoidCallback onCopy;
  final VoidCallback onReply;
  final VoidCallback onAt;

  const _GroupMessageOptionsSheet({
    required this.message,
    required this.onCopy,
    required this.onReply,
    required this.onAt,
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
              leading: const Icon(Icons.reply, color: AppColors.primary),
              title: const Text('回复'),
              onTap: onReply,
            ),
            ListTile(
              leading: const Icon(
                Icons.alternate_email,
                color: AppColors.primary,
              ),
              title: const Text('@Ta'),
              onTap: onAt,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.bookmark_border,
                color: AppColors.primary,
              ),
              title: const Text('收藏'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.forward, color: AppColors.primary),
              title: const Text('转发'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

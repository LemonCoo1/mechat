import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/api_models.dart';
import '../../../models/websocket_models.dart';
import '../../../services/api_service.dart';
import '../../../services/websocket_service.dart';
import '../../../routes/app_routes.dart';
import '../../components/common/avatar.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';

/// 会话列表页面
///
/// 展示用户的所有会话，支持：
/// - 按置顶和更新时间排序
/// - 显示未读消息数
/// - 显示最后消息预览
/// - 点击进入聊天详情
/// - 长按显示操作菜单（置顶、免打扰、删除）
/// - 实时接收新消息并更新列表
class ChatListScreen extends StatefulWidget {
  final bool embedded;
  final Function(Conversation)? onConversationSelected;
  final String? selectedChatId;

  const ChatListScreen({
    super.key,
    this.embedded = false,
    this.onConversationSelected,
    this.selectedChatId,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ApiService _apiService = ApiService();

  List<Conversation> conversations = [];
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  StreamSubscription? _messageSubscription;

  @override
  void initState() {
    super.initState();
    _loadConversations();
    _setupWebSocketListener();
  }

  /// 设置 WebSocket 消息监听
  void _setupWebSocketListener() {
    _messageSubscription = WebSocketService().messageStream.listen((
      messageData,
    ) {
      if (messageData is ChatMessageEvent) {
        _onReceiveNewMessage(messageData);
      } else if (messageData is GroupMessageEvent) {
        _onReceiveGroupMessage(messageData);
      }
    });
  }

  /// 接收到新消息时更新会话列表
  void _onReceiveNewMessage(ChatMessageEvent event) {
    final conversationId = event.conversationId;

    // 查找对应的会话
    final index = conversations.indexWhere(
      (c) => c.conversationId == conversationId,
    );

    setState(() {
      if (index != -1) {
        // 会话已存在，更新最后消息和未读数
        final conv = conversations[index];
        conversations[index] = Conversation(
          id: conv.id,
          conversationId: conv.conversationId,
          conversationType: conv.conversationType,
          targetId: conv.targetId,
          targetName: conv.targetName,
          targetAvatar: conv.targetAvatar,
          unreadCount: conv.unreadCount + 1,
          isTop: conv.isTop,
          isMute: conv.isMute,
          lastMessage: LastMessage(
            msgId:
                int.tryParse(event.message.id) ??
                DateTime.now().millisecondsSinceEpoch,
            content: event.message.content,
            msgType: event.message.msgType ?? 1,
            sendTime: event.message.timestamp,
            senderId: null,
            senderName: event.message.senderName,
          ),
          updatedAt: DateTime.now(),
        );

        // 重新排序：置顶的在前，然后按更新时间排序
        conversations.sort((a, b) {
          if (a.isTop != b.isTop) {
            return a.isTop ? -1 : 1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
        });
      } else {
        // 会话不存在，重新加载会话列表
        _loadConversations();
      }
    });
  }

  /// 接收到群聊消息时更新会话列表
  void _onReceiveGroupMessage(GroupMessageEvent event) {
    // 群聊会话ID格式: "2_groupId"
    final conversationId = '2_${event.groupId}';

    // 查找对应的会话
    final index = conversations.indexWhere(
      (c) => c.conversationId == conversationId,
    );

    setState(() {
      if (index != -1) {
        // 会话已存在，更新最后消息和未读数
        final conv = conversations[index];
        conversations[index] = Conversation(
          id: conv.id,
          conversationId: conv.conversationId,
          conversationType: conv.conversationType,
          targetId: conv.targetId,
          targetName: conv.targetName,
          targetAvatar: conv.targetAvatar,
          unreadCount: conv.unreadCount + 1,
          isTop: conv.isTop,
          isMute: conv.isMute,
          lastMessage: LastMessage(
            msgId:
                int.tryParse(event.message.id) ??
                DateTime.now().millisecondsSinceEpoch,
            content: event.message.content,
            msgType: event.message.msgType ?? 1,
            sendTime: event.message.timestamp,
            senderId: null,
            senderName: event.message.senderName,
          ),
          updatedAt: DateTime.now(),
        );

        // 重新排序
        conversations.sort((a, b) {
          if (a.isTop != b.isTop) {
            return a.isTop ? -1 : 1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
        });
      } else {
        // 会话不存在，重新加载会话列表
        _loadConversations();
      }
    });
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    super.dispose();
  }

  /// 加载会话列表
  Future<void> _loadConversations() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getConversationList();

      if (response.success && response.data != null) {
        setState(() {
          conversations = response.data!;
          _isLoading = false;
        });
        print('✓ 会话列表加载成功: ${conversations.length} 个会话');
      } else {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = response.message ?? '加载失败';
        });
        print('✗ 会话列表加载失败: ${response.message}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = '网络错误';
      });
      print('✗ 会话列表加载异常: $e');
    }
  }

  /// 清除未读消息
  Future<void> _clearUnread(Conversation conversation) async {
    try {
      final response = await _apiService.clearUnreadCount(
        conversation.conversationId,
      );
      if (response.success) {
        // 更新本地数据
        setState(() {
          final index = conversations.indexWhere(
            (c) => c.id == conversation.id,
          );
          if (index != -1) {
            conversations[index] = Conversation(
              id: conversation.id,
              conversationId: conversation.conversationId,
              conversationType: conversation.conversationType,
              targetId: conversation.targetId,
              targetName: conversation.targetName,
              targetAvatar: conversation.targetAvatar,
              unreadCount: 0, // 清除未读
              isTop: conversation.isTop,
              isMute: conversation.isMute,
              lastMessage: conversation.lastMessage,
              updatedAt: conversation.updatedAt,
            );
          }
        });
        print('✓ 清除未读成功: ${conversation.conversationId}');
      }
    } catch (e) {
      print('✗ 清除未读失败: $e');
    }
  }

  /// 设置置顶
  Future<void> _setTop(Conversation conversation, bool isTop) async {
    try {
      final response = await _apiService.setConversationTop(
        conversation.conversationId,
        isTop,
      );

      if (response.success) {
        // 更新本地数据并重新排序
        setState(() {
          final index = conversations.indexWhere(
            (c) => c.id == conversation.id,
          );
          if (index != -1) {
            conversations[index] = Conversation(
              id: conversation.id,
              conversationId: conversation.conversationId,
              conversationType: conversation.conversationType,
              targetId: conversation.targetId,
              targetName: conversation.targetName,
              targetAvatar: conversation.targetAvatar,
              unreadCount: conversation.unreadCount,
              isTop: isTop,
              isMute: conversation.isMute,
              lastMessage: conversation.lastMessage,
              updatedAt: DateTime.now(),
            );
          }
          // 重新排序
          conversations.sort((a, b) {
            if (a.isTop != b.isTop) {
              return a.isTop ? -1 : 1;
            }
            return b.updatedAt.compareTo(a.updatedAt);
          });
        });
        print('✓ 设置置顶成功: ${conversation.conversationId}, isTop=$isTop');
      }
    } catch (e) {
      print('✗ 设置置顶失败: $e');
    }
  }

  /// 删除会话
  Future<void> _deleteConversation(Conversation conversation) async {
    try {
      final response = await _apiService.deleteConversation(
        conversation.conversationId,
      );

      if (response.success) {
        // 从列表中移除
        setState(() {
          conversations.removeWhere((c) => c.id == conversation.id);
        });
        print('✓ 删除会话成功: ${conversation.conversationId}');
      }
    } catch (e) {
      print('✗ 删除会话失败: $e');
    }
  }

  /// 显示会话操作菜单
  void _showConversationMenu(Conversation conversation, int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                conversation.isTop ? Icons.push_pin : Icons.push_pin_outlined,
                color: AppColors.primary,
              ),
              title: Text(conversation.isTop ? '取消置顶' : '置顶会话'),
              onTap: () {
                Navigator.pop(context);
                _setTop(conversation, !conversation.isTop);
              },
            ),
            ListTile(
              leading: Icon(
                conversation.isMute
                    ? Icons.notifications_off
                    : Icons.notifications,
                color: AppColors.primary,
              ),
              title: Text(conversation.isMute ? '取消免打扰' : '消息免打扰'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现免打扰功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('删除会话', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(conversation);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 确认删除会话
  void _confirmDelete(Conversation conversation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除会话'),
        content: Text('确定要删除与 ${conversation.targetName ?? "用户"} 的会话吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteConversation(conversation);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// 格式化时间显示
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays == 0) {
      // 今天：显示时间
      return DateFormat('HH:mm').format(time);
    } else if (difference.inDays == 1) {
      // 昨天
      return '昨天';
    } else if (difference.inDays < 7) {
      // 一周内：显示星期几
      final weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      return weekdays[time.weekday - 1];
    } else {
      // 一周前：显示日期
      return DateFormat('MM-dd').format(time);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: CustomScrollView(
        slivers: [
          if (!widget.embedded) _buildAppBar(),
          if (widget.embedded) _buildDesktopHeader(),
          _buildConversationList(),
        ],
      ),
    );

    if (widget.embedded) {
      return Container(color: AppColors.surface, child: content);
    }

    return Scaffold(backgroundColor: AppColors.background, body: content);
  }

  Widget _buildDesktopHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: AppSpacing.searchBarHeight,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXXLarge),
                  boxShadow: AppSpacing.shadowSm,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      size: 22,
                      color: AppColors.iconSecondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '搜索消息',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _HeaderIconButton(icon: Icons.add_rounded, onPressed: () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          '消息',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        titlePadding: const EdgeInsets.only(
          left: AppSpacing.screenPadding,
          bottom: AppSpacing.md,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          color: AppColors.primary,
          iconSize: 24,
          onPressed: _loadConversations,
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.primary,
          iconSize: 28,
          onPressed: () {
            // TODO: 创建新会话
          },
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }

  Widget _buildConversationList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasError) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.iconSecondary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                _errorMessage ?? '加载失败',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: _loadConversations,
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      );
    }

    if (conversations.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 64,
                color: AppColors.iconSecondary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '暂无会话',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '点击右下角按钮开始聊天',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final conv = conversations[index];
          return _ConversationItem(
            conversation: conv,
            index: index,
            isSelected: widget.selectedChatId == conv.conversationId,
            onTap: () {
              _clearUnread(conv);
              if (widget.embedded && widget.onConversationSelected != null) {
                widget.onConversationSelected!(conv);
              } else {
                _navigateToChat(conv);
              }
            },
            onLongPress: () => _showConversationMenu(conv, index),
            formatTime: _formatTime,
          );
        }, childCount: conversations.length),
      ),
    );
  }

  /// 跳转到聊天详情页
  void _navigateToChat(Conversation conv) {
    // 根据会话类型决定跳转目标
    if (conv.conversationType == 1) {
      // 单聊
      AppRoutes.navigateToChat(
        context,
        chatId: conv.conversationId,
        chatType: 'single',
        arguments: {
          'targetUserId': conv.targetId,
          'targetName': conv.targetName,
          'targetAvatar': conv.targetAvatar,
        },
      );
    } else if (conv.conversationType == 2) {
      // 群聊
      AppRoutes.navigateToGroupChat(context, groupId: conv.targetId.toString());
    }
  }
}

/// 会话列表项组件
class _ConversationItem extends StatefulWidget {
  final Conversation conversation;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final String Function(DateTime) formatTime;
  final bool isSelected;

  const _ConversationItem({
    required this.conversation,
    required this.index,
    required this.onTap,
    required this.onLongPress,
    required this.formatTime,
    this.isSelected = false,
  });

  @override
  State<_ConversationItem> createState() => _ConversationItemState();
}

class _ConversationItemState extends State<_ConversationItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: AppAnimations.easeOutCubic,
          ),
        );

    // 延迟动画
    Future.delayed(
      Duration(
        milliseconds: widget.index * AppAnimations.staggerDelay.inMilliseconds,
      ),
      () => _controller.forward(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conv = widget.conversation;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Material(
            color: widget.isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            child: InkWell(
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    // 头像
                    Stack(
                      children: [
                        AppAvatar(
                          name: conv.targetName ?? '',
                          url: conv.targetAvatar,
                          size: AppSpacing.avatarSizeMedium,
                          showOnline: conv.hasUnread,
                        ),
                        // 置顶标识
                        if (conv.isTop)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: widget.isSelected
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : AppColors.surface,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(width: AppSpacing.md),

                    // 会话内容
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 第一行：名称 + 时间
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  conv.targetName ?? '未知用户',
                                  style: AppTextStyles.titleMedium.copyWith(
                                    fontWeight: conv.hasUnread
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                conv.lastMessage != null
                                    ? widget.formatTime(
                                        conv.lastMessage!.sendTime!,
                                      )
                                    : '',
                                style: AppTextStyles.chatTime.copyWith(
                                  color: conv.hasUnread
                                      ? AppColors.primary
                                      : null,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.xs),

                          // 第二行：最后消息 + 未读数
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  conv.lastMessage?.previewText ?? '暂无消息',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: conv.hasUnread
                                        ? AppColors.onSurface
                                        : AppColors.onSurfaceVariant,
                                    fontWeight: conv.hasUnread
                                        ? FontWeight.w500
                                        : FontWeight.normal,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              // 未读消息数
                              if (conv.hasUnread) ...[
                                const SizedBox(width: AppSpacing.sm),
                                _UnreadBadge(count: conv.unreadCount),
                              ],
                            ],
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
    );
  }
}

/// 未读消息徽章
class _UnreadBadge extends StatelessWidget {
  final int count;

  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: count > 99 ? 6 : (count > 9 ? 8 : 10),
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      constraints: const BoxConstraints(minWidth: 20),
      child: Text(
        count > 99 ? '99+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _HeaderIconButton({required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Icon(icon, size: 20, color: AppColors.iconSecondary),
        ),
      ),
    );
  }
}

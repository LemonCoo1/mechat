import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../components/layout/desktop_layout.dart';
import '../../components/common/avatar.dart';
import '../../../models/api_models.dart';
import '../../../models/websocket_models.dart';
import '../../../services/api_service.dart';
import '../../../services/websocket_service.dart';
import '../../../repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';
import 'chat_list_screen.dart';
import 'contacts_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _friendRequestCount = 0;
  StreamSubscription? _friendRequestSubscription;
  User? _currentUser;

  String? _selectedChatId;
  String? _selectedChatName;
  String? _selectedChatAvatar;
  int? _selectedTargetUserId;
  String? _selectedChatType;

  String? _selectedContactId;
  String? _selectedContactName;
  String? _selectedContactAvatar;
  int? _selectedContactUserId;

  bool get _isDesktop {
    if (kIsWeb) return true;
    switch (defaultTargetPlatform) {
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return true;
      default:
        return false;
    }
  }

  @override
  void initState() {
    super.initState();
    final wsConnected = WebSocketService().isConnected;
    debugPrint('WebSocket connected: $wsConnected');

    _friendRequestSubscription = WebSocketService().friendRequestStream.listen((
      event,
    ) {
      debugPrint('Friend request event: $event');
      setState(() => _friendRequestCount++);
    });

    WebSocketService().connectionStream.listen((isConnected) {
      debugPrint('WebSocket connection changed: $isConnected');
    });

    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await AuthRepository().getUserInfo();
    if (user != null) {
      setState(() => _currentUser = user);
    }
  }

  @override
  void dispose() {
    _friendRequestSubscription?.cancel();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      if (index != 0) {
        _selectedChatId = null;
      }
    });
  }

  void _onConversationSelected(Conversation conv) {
    setState(() {
      _selectedChatId = conv.conversationId;
      _selectedChatName = conv.targetName;
      _selectedChatAvatar = conv.targetAvatar;
      _selectedTargetUserId = conv.targetId;
      _selectedChatType = conv.conversationType == 1 ? 'single' : 'group';

      _selectedContactId = null;
      _selectedContactName = null;
      _selectedContactAvatar = null;
      _selectedContactUserId = null;
    });
  }

  void _onContactSelected(Conversation conv) {
    print('========== _onContactSelected called ==========');
    print('Conversation: ${conv.conversationId}, ${conv.targetName}');
    setState(() {
      _selectedContactId = conv.conversationId;
      _selectedContactName = conv.targetName;
      _selectedContactAvatar = conv.targetAvatar;
      _selectedContactUserId = conv.targetId;

      _selectedChatId = null;
      _selectedChatName = null;
      _selectedChatAvatar = null;
      _selectedTargetUserId = null;
      _selectedChatType = null;
    });
    print('Selected contact: $_selectedContactId, $_selectedContactName');
  }

  Future<void> _onContactSendMessage() async {
    print('========== _onContactSendMessage called ==========');
    print('Selected contact: $_selectedContactId, $_selectedContactName');

    if (_selectedContactUserId == null) {
      print('No contact selected, returning');
      return;
    }

    print('Switching to messages tab (index 0)');
    setState(() {
      _onPageChanged(0);

      _selectedChatId = _selectedContactId;
      _selectedChatName = _selectedContactName;
      _selectedChatAvatar = _selectedContactAvatar;
      _selectedTargetUserId = _selectedContactUserId;
      _selectedChatType = 'single';

      _selectedContactId = null;
      _selectedContactName = null;
      _selectedContactAvatar = null;
      _selectedContactUserId = null;
    });
    print('Switched to chat: $_selectedChatId, $_selectedChatName');
  }

  void _onClearChatSelection() {
    setState(() {
      _selectedChatId = null;
      _selectedChatName = null;
      _selectedChatAvatar = null;
      _selectedTargetUserId = null;
      _selectedChatType = null;

      _selectedContactId = null;
      _selectedContactName = null;
      _selectedContactAvatar = null;
      _selectedContactUserId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isDesktop) {
      return _buildDesktopLayout();
    }
    return _buildMobileLayout();
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      body: DesktopLayout(
        selectedIndex: _currentIndex,
        onNavChanged: _onPageChanged,
        friendRequestCount: _friendRequestCount,
        userAvatar: _currentUser?.avatar,
        userName: _currentUser?.nickname,
        onSettingsTap: () => AppRoutes.navigateToSettings(context),
        onAvatarTap: () => setState(() => _currentIndex = 4),
        listPanel: _buildListContent(),
        detailPanel: _buildDetailContent(),
      ),
    );
  }

  Widget _buildListContent() {
    switch (_currentIndex) {
      case 0:
        return ChatListScreen(
          embedded: true,
          onConversationSelected: _onConversationSelected,
          selectedChatId: _selectedChatId,
        );
      case 1:
        return ContactsScreen(
          embedded: true,
          onContactSelected: _onContactSelected,
        );
      case 2:
      case 4:
        return ProfileScreen(embedded: true, showAppBar: false);
      case 3:
        return const DesktopEmptyState(title: '收藏');
      default:
        return const ChatListScreen(embedded: true);
    }
  }

  Widget? _buildDetailContent() {
    if (_currentIndex == 0 && _selectedChatId != null) {
      return _ChatDetailPanel(
        chatId: _selectedChatId!,
        chatType: _selectedChatType ?? 'single',
        targetName: _selectedChatName,
        targetAvatar: _selectedChatAvatar,
        targetUserId: _selectedTargetUserId,
        onClose: _onClearChatSelection,
      );
    } else if (_currentIndex == 1 && _selectedContactUserId != null) {
      return _ContactDetailPanel(
        contactId: _selectedContactId!,
        contactName: _selectedContactName!,
        contactAvatar: _selectedContactAvatar,
        onSendMessage: _onContactSendMessage,
        onClose: _onClearChatSelection,
      );
    } else if (_currentIndex == 1) {
      return const DesktopEmptyState(
        title: '选择联系人',
        subtitle: '从左侧列表中选择联系人查看详情',
        icon: Icons.person_outline_rounded,
      );
    }
    return null;
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [ChatListScreen(), ContactsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: _buildMobileNavBar(),
    );
  }

  Widget _buildMobileNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MobileNavItem(
                icon: Icons.chat_bubble_outline_rounded,
                activeIcon: Icons.chat_bubble_rounded,
                label: '消息',
                isActive: _currentIndex == 0,
                onTap: () => _onPageChanged(0),
              ),
              _MobileNavItem(
                icon: Icons.people_outline_rounded,
                activeIcon: Icons.people_rounded,
                label: '通讯录',
                isActive: _currentIndex == 1,
                badge: _friendRequestCount,
                onTap: () => _onPageChanged(1),
              ),
              _MobileNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: '我的',
                isActive: _currentIndex == 2,
                onTap: () => _onPageChanged(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final int? badge;
  final VoidCallback onTap;

  const _MobileNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? AppColors.primary : AppColors.tabUnselected,
                  size: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: isActive
                        ? AppColors.primary
                        : AppColors.tabUnselected,
                    fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ),
            if (badge != null && badge! > 0)
              Positioned(
                right: 8,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.badge,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    badge! > 99 ? '99+' : badge.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ComingSoonPanel extends StatelessWidget {
  final String title;

  const _ComingSoonPanel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: 48,
            color: AppColors.textHint,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '$title功能即将上线',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 联系人详情面板
///
/// 桌面端通讯录页面选中联系人后显示详情面板
class _ContactDetailPanel extends StatelessWidget {
  final String contactId;
  final String contactName;
  final String? contactAvatar;
  final VoidCallback onSendMessage;
  final VoidCallback onClose;

  const _ContactDetailPanel({
    required this.contactId,
    required this.contactName,
    this.contactAvatar,
    required this.onSendMessage,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        const Spacer(),
        Container(
          color: AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lg,
            ),
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: onSendMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.send_rounded, size: 20),
                    const SizedBox(width: 8),
                    const Text('发消息'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.md),
          AppAvatar(name: contactName, url: contactAvatar, size: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              contactName,
              style: AppTextStyles.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            color: AppColors.iconSecondary,
            padding: const EdgeInsets.all(8),
            onPressed: onClose,
            tooltip: '关闭',
          ),
        ],
      ),
    );
  }
}

class _ChatDetailPanel extends StatefulWidget {
  final String chatId;
  final String chatType;
  final String? targetName;
  final String? targetAvatar;
  final int? targetUserId;
  final VoidCallback? onClose;

  const _ChatDetailPanel({
    required this.chatId,
    required this.chatType,
    this.targetName,
    this.targetAvatar,
    this.targetUserId,
    this.onClose,
  });

  @override
  State<_ChatDetailPanel> createState() => _ChatDetailPanelState();
}

class _ChatDetailPanelState extends State<_ChatDetailPanel> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];

  int? _currentUserId;
  int? _toUserId;
  int? _groupId;
  int? _groupMemberCount;
  StreamSubscription? _messageSubscription;
  StreamSubscription? _connectionSubscription;
  StreamSubscription? _typingSubscription;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMoreMessages = true;
  bool _isConnected = false;
  bool _isTyping = false;
  String _typingUser = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _initData();
    _setupWebSocket();
  }

  @override
  void didUpdateWidget(_ChatDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatId == null || oldWidget.chatId != widget.chatId) {
      _messages.clear();
      _hasMoreMessages = true;
      _messageController.clear();
      _initData();
    }
  }

  void _scrollListener() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      if (currentScroll >= maxScroll - 100 &&
          !_isLoadingMore &&
          _hasMoreMessages &&
          !_isLoading) {
        _loadMoreMessages();
      }
    }
  }

  Future<void> _loadMoreMessages() async {
    if (_messages.isEmpty) return;

    setState(() => _isLoadingMore = true);

    try {
      final oldestMessage = _messages.last;
      final response = widget.chatType == 'group' && _groupId != null
          ? await ApiService().getGroupChatHistoryBefore(
              _groupId!,
              oldestMessage.timestamp,
              limit: 20,
            )
          : await ApiService().getChatHistoryBefore(
              widget.chatId,
              oldestMessage.timestamp,
              limit: 20,
            );

      if (response.success && response.data != null) {
        final newMessages = response.data!;
        if (newMessages.isEmpty) {
          setState(() => _hasMoreMessages = false);
        } else {
          setState(() {
            for (var msg in newMessages) {
              final uiMessage = widget.chatType == 'group'
                  ? (msg as dynamic).toUiMessage(_currentUserId.toString())
                  : (msg as dynamic).toUiMessage(_currentUserId ?? 0);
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
        }
      } else {
        setState(() => _hasMoreMessages = false);
      }
    } catch (e) {
      print('Load more messages error: $e');
      setState(() => _hasMoreMessages = false);
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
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

    if (widget.chatType == 'group') {
      setState(() => _toUserId = null);
      final ids = widget.chatId.split('_');
      if (ids.length == 2) {
        final groupId = int.tryParse(ids[1]);
        if (groupId != null) {
          setState(() => _groupId = groupId);
          await _loadGroupInfo(groupId);
        }
      }
    } else {
      if (widget.targetUserId != null) {
        setState(() => _toUserId = widget.targetUserId);
      } else {
        final ids = widget.chatId.split('_');
        if (ids.length == 3) {
          final id1 = int.tryParse(ids[1]);
          final id2 = int.tryParse(ids[2]);
          if (id1 != null && id2 != null) {
            setState(() => _toUserId = id1 == userId ? id2 : id1);
          }
        } else if (ids.length == 2) {
          final otherId = int.tryParse(ids.first);
          final myId = int.tryParse(ids.last);
          if (otherId != null && myId != null && myId == userId) {
            setState(() => _toUserId = otherId);
          } else {
            setState(() => _toUserId = int.tryParse(ids.last));
          }
        }
      }
    }

    await _loadMessages();
  }

  Future<void> _loadGroupInfo(int groupId) async {
    try {
      final response = await ApiService().getGroupInfo(groupId);
      if (response.success && response.data != null) {
        setState(() => _groupMemberCount = response.data!.memberCount);
      }
    } catch (e) {
      print('Load group info error: $e');
    }
  }

  void _setupWebSocket() {
    _connectionSubscription = WebSocketService().connectionStream.listen((
      isConnected,
    ) {
      setState(() => _isConnected = isConnected);
    });

    _typingSubscription = WebSocketService().typingStream.listen((typingEvent) {
      if (typingEvent.conversationId == widget.chatId) {
        setState(() {
          _isTyping = typingEvent.isTyping;
          _typingUser = typingEvent.userId.toString();
        });
      }
    });

    _messageSubscription = WebSocketService().messageStream.listen((
      messageData,
    ) {
      if (widget.chatType == 'group' && messageData is GroupMessageEvent) {
        if (messageData.groupId == _groupId.toString()) {
          setState(() {
            _messages.add(
              Message(
                id: messageData.message.id,
                content: messageData.message.content,
                timestamp: messageData.message.timestamp,
                isSelf: messageData.message.isSelf,
                senderName: messageData.message.senderName,
              ),
            );
          });
        }
      } else if (messageData is ChatMessageEvent) {
        if (messageData.conversationId.toString() == widget.chatId.toString()) {
          setState(() {
            _messages.add(
              Message(
                id: messageData.message.id,
                content: messageData.message.content,
                timestamp: messageData.message.timestamp,
                isSelf: messageData.message.isSelf,
                senderName: messageData.message.senderName,
              ),
            );
          });
        }
      }
    });
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    try {
      if (widget.chatType == 'group' && _groupId != null) {
        final response = await ApiService().getGroupChatHistory(
          _groupId!,
          size: 20,
        );

        if (response.success && response.data != null) {
          final groupMessages = response.data!;
          setState(() {
            _messages.clear();
            for (var msg in groupMessages) {
              final uiMessage = msg.toUiMessage(_currentUserId.toString());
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
        }
      } else {
        final response = await ApiService().getChatHistory(
          widget.chatId,
          size: 20,
        );

        if (response.success && response.data != null) {
          final chatMessages = response.data!;
          setState(() {
            _messages.clear();
            for (var msg in chatMessages) {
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
        }
      }
    } catch (e) {
      print('Load messages error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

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

    if (widget.chatType == 'group' && _groupId != null) {
      await WebSocketService().sendGroupChatMessage(_groupId!, content);
    } else if (_toUserId != null) {
      await WebSocketService().sendChatMessage(_toUserId!, content);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(child: _buildMessageList()),
        _buildInputBar(),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.targetName ?? '聊天', style: AppTextStyles.titleMedium),
              if (widget.chatType == 'group' && _groupMemberCount != null)
                Text(
                  '$_groupMemberCount人',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded),
            onPressed: () {},
            color: AppColors.iconSecondary,
            padding: const EdgeInsets.all(8),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: 12),
            Text(
              '加载中...',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      );
    }

    final showLoadingMore = _isLoadingMore || _hasMoreMessages;
    final itemCount = showLoadingMore ? _messages.length + 1 : _messages.length;

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.md,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= _messages.length) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: _isLoadingMore
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      '没有更多历史消息',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
            ),
          );
        }

        final message = _messages[index];
        final showTimestamp =
            index == _messages.length - 1 ||
            _messages[index + 1].timestamp.day != message.timestamp.day;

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
            _MessageBubble(message: message, targetAvatar: widget.targetAvatar),
          ],
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _buildToolbarButton(
                      Icons.sentiment_satisfied_outlined,
                      '表情',
                    ),
                    const SizedBox(width: 12),
                    _buildToolbarButton(Icons.folder_outlined, '文件'),
                    const SizedBox(width: 12),
                    _buildToolbarButton(Icons.screenshot_outlined, '截图'),
                    const SizedBox(width: 12),
                    _buildToolbarButton(Icons.history_outlined, '聊天记录'),
                    const Spacer(),
                    SizedBox(
                      height: 32,
                      child: TextButton(
                        onPressed: _messageController.text.trim().isEmpty
                            ? null
                            : _sendMessage,
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFF07C160),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFE5E5E5),
                          disabledForegroundColor: const Color(0xFF999999),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          minimumSize: const Size(80, 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text('发送(S)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 150),
                  child: TextField(
                    controller: _messageController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          color: AppColors.divider,
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          color: AppColors.divider,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      isDense: true,
                    ),
                    maxLines: null,
                    minLines: 1,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton(IconData icon, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(
          width: 24,
          height: 24,
          child: Icon(icon, color: AppColors.iconSecondary, size: 18),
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

  Message({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.isSelf,
    this.senderName,
  });
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final String? targetAvatar;

  const _MessageBubble({required this.message, this.targetAvatar});

  @override
  Widget build(BuildContext context) {
    final isSelf = message.isSelf;

    return Align(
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
              Container(
                width: AppSpacing.avatarSizeMedium,
                height: AppSpacing.avatarSizeMedium,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  color: AppColors.surfaceVariant,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  child: targetAvatar != null && targetAvatar!.isNotEmpty
                      ? Image.network(
                          targetAvatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                        )
                      : _buildDefaultAvatar(),
                ),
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
                  boxShadow: isSelf
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: AppColors.primary,
      child: Center(
        child: Text(
          (message.senderName ?? 'U')[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}

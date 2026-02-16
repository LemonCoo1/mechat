library contacts_screen;

import 'package:flutter/material.dart';
import 'package:lpinyin/lpinyin.dart';
import 'dart:async';
import '../../components/common/avatar.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../../services/api_service.dart';
import '../../../models/api_models.dart';
import '../../../routes/app_routes.dart';
import '../../../repositories/auth_repository.dart';

class ContactsScreen extends StatefulWidget {
  final bool embedded;
  final Function(Conversation)? onContactSelected;

  const ContactsScreen({
    super.key,
    this.embedded = false,
    this.onContactSelected,
  });

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Friend> friends = [];
  Map<String, List<Friend>> friendsByInitial = {};
  List<FriendRequest> friendRequests = [];
  List<ChatGroup> groups = [];
  bool _isLoading = true;

  bool _isNewFriendsExpanded = false;
  bool _isGroupsExpanded = false;
  bool _isContactsExpanded = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    await Future.wait([_loadFriends(), _loadFriendRequests(), _loadGroups()]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadFriends() async {
    try {
      final response = await ApiService().getFriendList();
      if (response.success && response.data != null) {
        setState(() {
          friends = response.data!;
          _groupFriendsByInitial();
        });
      }
    } catch (e) {
      print('Load friends error: $e');
    }
  }

  Future<void> _loadFriendRequests() async {
    try {
      final response = await ApiService().getFriendRequests();
      if (response.success && response.data != null) {
        setState(() {
          friendRequests = response.data!;
        });
      }
    } catch (e) {
      print('Load friend requests error: $e');
    }
  }

  int get _pendingRequestCount =>
      friendRequests.where((req) => req.status == 0).length;

  Future<void> _loadGroups() async {
    try {
      final userId = await AuthRepository().getUserId();
      if (userId == null) return;
      final response = await ApiService().getUserGroups(userId);
      if (response.success && response.data != null) {
        setState(() {
          groups = response.data!;
        });
      }
    } catch (e) {
      print('Load groups error: $e');
    }
  }

  void _groupFriendsByInitial() {
    friendsByInitial.clear();
    for (var friend in friends) {
      if (friend.user?.nickname != null) {
        final initial = _getInitial(friend.user!.nickname!);
        if (!friendsByInitial.containsKey(initial)) {
          friendsByInitial[initial] = [];
        }
        friendsByInitial[initial]!.add(friend);
      }
    }
  }

  String _getInitial(String name) {
    if (name.isEmpty) return '#';
    final firstChar = name[0];
    final firstCharCode = firstChar.codeUnitAt(0);

    if (firstCharCode >= 65 && firstCharCode <= 90) {
      return firstChar.toUpperCase();
    }

    if (firstCharCode >= 97 && firstCharCode <= 122) {
      return firstChar.toUpperCase();
    }

    if (firstCharCode >= 0x4E00 && firstCharCode <= 0x9FFF) {
      try {
        final pinyin = PinyinHelper.getPinyinE(name);
        if (pinyin.isNotEmpty) {
          return pinyin[0].substring(0, 1).toUpperCase();
        }
      } catch (e) {
        print('Get pinyin error: $e');
      }
    }

    return '#';
  }

  Future<void> _acceptRequest(FriendRequest request) async {
    try {
      final response = await ApiService().acceptFriendRequest(request.id);
      if (response.success) {
        if (mounted) {
          setState(() {
            final index = friendRequests.indexWhere((r) => r.id == request.id);
            if (index != -1) {
              friendRequests[index] = FriendRequest(
                id: request.id,
                fromUser: request.fromUser,
                message: request.message,
                status: 1,
                createdAt: request.createdAt,
              );
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已接受好友请求'),
              backgroundColor: AppColors.primary,
            ),
          );
          _loadFriends();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? '操作失败'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Accept friend request error: $e');
    }
  }

  Future<void> _rejectRequest(FriendRequest request) async {
    try {
      final response = await ApiService().rejectFriendRequest(request.id);
      if (response.success) {
        if (mounted) {
          setState(() {
            final index = friendRequests.indexWhere((r) => r.id == request.id);
            if (index != -1) {
              friendRequests[index] = FriendRequest(
                id: request.id,
                fromUser: request.fromUser,
                message: request.message,
                status: 2,
                createdAt: request.createdAt,
              );
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已拒绝好友请求'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? '操作失败'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Reject friend request error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      );
    }

    final content = CustomScrollView(
      slivers: [
        if (!widget.embedded) _buildAppBar(),
        if (widget.embedded) _buildDesktopHeader(),
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: AppSpacing.sm),
              _CollapsibleSection(
                title: '新朋友',
                icon: Icons.person_add_outlined,
                count: friendRequests.length,
                badgeCount: _pendingRequestCount,
                isExpanded: _isNewFriendsExpanded,
                onToggle: () => setState(
                  () => _isNewFriendsExpanded = !_isNewFriendsExpanded,
                ),
                onTitleTap: () =>
                    Navigator.pushNamed(context, AppRoutes.friendRequests),
                child: friendRequests.isEmpty
                    ? _buildEmptyItem('暂无好友请求')
                    : Column(
                        children: friendRequests
                            .map(
                              (request) => _FriendRequestItem(
                                request: request,
                                onAccept: () => _acceptRequest(request),
                                onReject: () => _rejectRequest(request),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _CollapsibleSection(
                title: '群聊',
                icon: Icons.group_outlined,
                count: groups.length,
                isExpanded: _isGroupsExpanded,
                onToggle: () =>
                    setState(() => _isGroupsExpanded = !_isGroupsExpanded),
                onTitleTap: () =>
                    Navigator.pushNamed(context, AppRoutes.groupList),
                child: groups.isEmpty
                    ? _buildEmptyItem('暂无群聊')
                    : Column(
                        children: groups
                            .map(
                              (group) => _GroupItem(
                                group: group,
                                onContactSelected: widget.onContactSelected,
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _CollapsibleSection(
                title: '联系人',
                icon: Icons.contacts_outlined,
                count: friends.length,
                isExpanded: _isContactsExpanded,
                onToggle: () =>
                    setState(() => _isContactsExpanded = !_isContactsExpanded),
                child: friends.isEmpty
                    ? _buildEmptyItem('暂无联系人')
                    : _buildContactsList(),
              ),
              const SizedBox(height: AppSpacing.lg),
            ]),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return Container(color: AppColors.surface, child: content);
    }

    return Scaffold(backgroundColor: AppColors.background, body: content);
  }

  Widget _buildEmptyItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: Text(
          text,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
        ),
      ),
    );
  }

  Widget _buildContactsList() {
    final sortedInitials = friendsByInitial.keys.toList()..sort();
    List<Widget> items = [];

    for (var initial in sortedInitials) {
      items.add(
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.sm,
            top: AppSpacing.sm,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            initial,
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

      for (var friend in friendsByInitial[initial]!) {
        items.add(
          _ContactItem(
            friend: friend,
            onContactSelected: widget.onContactSelected,
          ),
        );
      }
    }

    return Column(children: items);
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
                        '搜索',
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
            _HeaderIconButton(
              icon: Icons.person_add_rounded,
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.searchUser),
            ),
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
          '通讯录',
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
          icon: const Icon(Icons.person_add),
          color: AppColors.primary,
          iconSize: 24,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.searchUser),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}

class _CollapsibleSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final int count;
  final int badgeCount;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback? onTitleTap;
  final Widget child;

  const _CollapsibleSection({
    required this.title,
    required this.icon,
    required this.count,
    this.badgeCount = 0,
    required this.isExpanded,
    required this.onToggle,
    this.onTitleTap,
    required this.child,
  });

  @override
  State<_CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<_CollapsibleSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _iconTurn;
  late Animation<double> _heightFactor;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _iconTurn = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _heightFactor = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_CollapsibleSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: AppSpacing.shadowSm,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: widget.onToggle,
            onDoubleTap: widget.onTitleTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusSmall,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(widget.icon, size: 20, color: AppColors.primary),
                        if (widget.badgeCount > 0)
                          Positioned(
                            right: -6,
                            top: -6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: const BoxConstraints(minWidth: 16),
                              child: Text(
                                widget.badgeCount > 99
                                    ? '99+'
                                    : widget.badgeCount.toString(),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.count}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  RotationTransition(
                    turns: _iconTurn,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.iconSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Align(
                  heightFactor: _heightFactor.value,
                  alignment: Alignment.topCenter,
                  child: child,
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.sm,
                ),
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendRequestItem extends StatelessWidget {
  final FriendRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _FriendRequestItem({
    required this.request,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        children: [
          AppAvatar(
            name:
                request.fromUser?.nickname ?? request.fromUser?.username ?? 'U',
            url: request.fromUser?.avatar,
            size: 40,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.fromUser?.nickname ??
                      request.fromUser?.username ??
                      'Unknown',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (request.message != null && request.message!.isNotEmpty)
                  Text(
                    request.message!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          _buildStatusWidget(),
        ],
      ),
    );
  }

  Widget _buildStatusWidget() {
    switch (request.status) {
      case 0:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MiniButton(
              icon: Icons.close,
              color: AppColors.error,
              onPressed: onReject,
            ),
            const SizedBox(width: AppSpacing.xs),
            _MiniButton(
              icon: Icons.check,
              color: AppColors.primary,
              onPressed: onAccept,
            ),
          ],
        );
      case 1:
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
          ),
          child: Text(
            '已通过',
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
          ),
        );
      case 2:
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.textHint.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
          ),
          child: Text(
            '已拒绝',
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textHint),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _MiniButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _MiniButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

class _GroupItem extends StatefulWidget {
  final ChatGroup group;
  final Function(Conversation)? onContactSelected;

  const _GroupItem({required this.group, this.onContactSelected});

  @override
  State<_GroupItem> createState() => _GroupItemState();
}

class _GroupItemState extends State<_GroupItem> {
  void _onTap() {
    final conversation = Conversation(
      id: DateTime.now().millisecondsSinceEpoch,
      conversationId: '2_${widget.group.id}',
      conversationType: 2,
      targetId: widget.group.id,
      targetName: widget.group.name,
      targetAvatar: widget.group.avatar,
      unreadCount: 0,
      isTop: false,
      isMute: false,
      lastMessage: null,
      updatedAt: DateTime.now(),
    );

    if (widget.onContactSelected != null) {
      widget.onContactSelected!(conversation);
    } else {
      AppRoutes.navigateToChat(
        context,
        chatId: '2_${widget.group.id}',
        chatType: 'group',
        arguments: {
          'groupId': widget.group.id,
          'groupName': widget.group.name,
          'groupAvatar': widget.group.avatar,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        child: Row(
          children: [
            AppAvatar(
              name: widget.group.name,
              url: widget.group.avatar,
              size: 40,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.group.name,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${widget.group.memberCount ?? 0}人',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.iconSecondary, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ContactItem extends StatefulWidget {
  final Friend friend;
  final Function(Conversation)? onContactSelected;

  const _ContactItem({required this.friend, this.onContactSelected});

  @override
  State<_ContactItem> createState() => _ContactItemState();
}

class _ContactItemState extends State<_ContactItem> {
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    final userId = await AuthRepository().getUserId();
    if (mounted) {
      setState(() => _currentUserId = userId);
    }
  }

  String _generateConversationId(int targetUserId) {
    final minId = _currentUserId! < targetUserId
        ? _currentUserId!
        : targetUserId;
    final maxId = _currentUserId! > targetUserId
        ? _currentUserId!
        : targetUserId;
    return '1_${minId}_$maxId';
  }

  void _onTapContact() {
    if (_currentUserId == null) return;

    final targetUserId = widget.friend.user?.id;
    if (targetUserId == null) return;

    final conversationId = _generateConversationId(targetUserId);

    final conversation = Conversation(
      id: DateTime.now().millisecondsSinceEpoch,
      conversationId: conversationId,
      conversationType: 1,
      targetId: targetUserId,
      targetName:
          widget.friend.user?.nickname ??
          widget.friend.user?.username ??
          'Unknown',
      targetAvatar: widget.friend.user?.avatar,
      unreadCount: 0,
      isTop: false,
      isMute: false,
      lastMessage: null,
      updatedAt: DateTime.now(),
    );

    if (widget.onContactSelected != null) {
      widget.onContactSelected!(conversation);
    } else {
      AppRoutes.navigateToChat(
        context,
        chatId: conversationId,
        chatType: 'single',
        arguments: {
          'targetUserId': targetUserId,
          'targetName':
              widget.friend.user?.nickname ??
              widget.friend.user?.username ??
              'Unknown',
          'targetAvatar': widget.friend.user?.avatar,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _onTapContact,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        child: Row(
          children: [
            AppAvatar(
              name:
                  widget.friend.user?.nickname ??
                  widget.friend.user?.username ??
                  'Unknown',
              url: widget.friend.user?.avatar,
              size: 40,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                widget.friend.user?.nickname ??
                    widget.friend.user?.username ??
                    'Unknown',
                style: AppTextStyles.bodyMedium,
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.iconSecondary, size: 18),
          ],
        ),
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

import 'package:flutter/material.dart';
import '../../components/common/avatar.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../../services/api_service.dart';
import '../../../models/api_models.dart';
import '../../../repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController _groupNameController = TextEditingController();
  final Set<int> _selectedFriendIds = {};
  List<Friend> _friends = [];
  bool _isLoading = true;
  bool _isCreating = false;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final userId = await AuthRepository().getUserId();
    setState(() {
      _currentUserId = userId;
    });

    try {
      final response = await ApiService().getFriendList();
      if (response.success && response.data != null) {
        setState(() {
          _friends = response.data!;
        });
      }
    } catch (e) {
      print('Load friends error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleFriendSelection(int friendId) {
    setState(() {
      if (_selectedFriendIds.contains(friendId)) {
        _selectedFriendIds.remove(friendId);
      } else {
        _selectedFriendIds.add(friendId);
      }
    });
  }

  Future<void> _createGroup() async {
    final groupName = _groupNameController.text.trim();
    if (groupName.isEmpty) {
      _showSnackBar('请输入群名称');
      return;
    }

    if (_selectedFriendIds.isEmpty) {
      _showSnackBar('请至少选择一位好友');
      return;
    }

    setState(() => _isCreating = true);

    try {
      final response = await ApiService().createGroupWithMembers(
        name: groupName,
        memberIds: _selectedFriendIds.toList(),
      );

      if (response.success && response.data != null) {
        _showSnackBar('群聊创建成功');
        Navigator.pop(context, true);
        AppRoutes.navigateToGroupChat(
          context,
          groupId: response.data!.id.toString(),
        );
      } else {
        _showSnackBar(response.message ?? '创建失败');
      }
    } catch (e) {
      print('Create group error: $e');
      _showSnackBar('创建群聊失败');
    } finally {
      setState(() => _isCreating = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('创建群聊', style: AppTextStyles.titleLarge),
        actions: [
          TextButton(
            onPressed: _isCreating ? null : _createGroup,
            child: _isCreating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : Text(
                    '创建',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return Column(
      children: [
        _buildGroupNameInput(),
        _buildSelectedCount(),
        Expanded(child: _buildFriendList()),
      ],
    );
  }

  Widget _buildGroupNameInput() {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.screenPadding),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: AppSpacing.shadowSm,
      ),
      child: TextField(
        controller: _groupNameController,
        decoration: InputDecoration(
          hintText: '输入群名称',
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textHint,
          ),
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.group, color: AppColors.iconSecondary),
        ),
        style: AppTextStyles.bodyMedium,
      ),
    );
  }

  Widget _buildSelectedCount() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Text(
            '已选择 ${_selectedFriendIds.length} 位好友',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (_selectedFriendIds.isNotEmpty) ...[
            const Spacer(),
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFriendIds.clear();
                });
              },
              child: Text(
                '清空',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFriendList() {
    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: AppColors.iconSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '暂无好友',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      itemCount: _friends.length,
      itemBuilder: (context, index) {
        final friend = _friends[index];
        final userId = friend.user?.id;
        if (userId == null) return const SizedBox.shrink();

        final isSelected = _selectedFriendIds.contains(userId);

        return _FriendSelectionItem(
          friend: friend,
          isSelected: isSelected,
          onTap: () => _toggleFriendSelection(userId),
        );
      },
    );
  }
}

class _FriendSelectionItem extends StatelessWidget {
  final Friend friend;
  final bool isSelected;
  final VoidCallback onTap;

  const _FriendSelectionItem({
    required this.friend,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          boxShadow: AppSpacing.shadowSm,
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            AppAvatar(
              name: friend.user?.nickname ?? friend.user?.username ?? 'Unknown',
              url: friend.user?.avatar,
              size: AppSpacing.avatarSizeMedium,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                friend.user?.nickname ?? friend.user?.username ?? 'Unknown',
                style: AppTextStyles.bodyMedium,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.outline,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

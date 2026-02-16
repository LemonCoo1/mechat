import 'package:flutter/material.dart';
import '../../components/common/avatar.dart';
import '../../components/common/modern_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final List<SearchResult> _results = [];
  final List<String> _recentSearches = ['张三', '李四', '产品群'];

  int _selectedTab = 0;
  bool _isSearching = false;

  late AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() => _results.clear());
      return;
    }

    setState(() => _isSearching = true);

    // 模拟搜索
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _results.clear();
          // 模拟搜索结果
          if (query.contains('群') || _selectedTab == 2) {
            _results.addAll([
              SearchResult(type: SearchResultType.group, name: '产品讨论群', subtitle: '6人'),
              SearchResult(type: SearchResultType.group, name: '设计团队', subtitle: '12人'),
            ]);
          } else {
            _results.addAll([
              SearchResult(type: SearchResultType.contact, name: '张三', subtitle: '在线'),
              SearchResult(type: SearchResultType.contact, name: '李四', subtitle: '2分钟前'),
              SearchResult(type: SearchResultType.contact, name: '王五', subtitle: '昨天'),
            ]);
          }
          _isSearching = false;
        });
      }
    });
  }

  void _clearRecentSearch(String query) {
    setState(() => _recentSearches.remove(query));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: _searchController.text.isEmpty
                ? _buildRecentSearches()
                : _isSearching
                    ? _buildLoadingIndicator()
                    : _results.isEmpty
                        ? _buildEmptyState()
                        : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new),
        color: AppColors.onSurface,
        onPressed: () => Navigator.pop(context),
      ),
      title: Container(
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        child: TextField(
          controller: _searchController,
          autofocus: true,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: '搜索',
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textHint,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      _performSearch('');
                    },
                  )
                : null,
          ),
          onChanged: _performSearch,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppSpacing.shadowSm,
      ),
      child: Row(
        children: [
          _TabItem(
            label: '全部',
            isSelected: _selectedTab == 0,
            onTap: () => setState(() => _selectedTab = 0),
          ),
          _TabItem(
            label: '联系人',
            isSelected: _selectedTab == 1,
            onTap: () => setState(() => _selectedTab = 1),
          ),
          _TabItem(
            label: '群组',
            isSelected: _selectedTab == 2,
            onTap: () => setState(() => _selectedTab = 2),
          ),
          _TabItem(
            label: '消息',
            isSelected: _selectedTab == 3,
            onTap: () => setState(() => _selectedTab = 3),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '最近搜索',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _recentSearches.clear()),
                child: const Text('清空'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _recentSearches.map((query) {
              return Chip(
                label: Text(query),
                onDeleted: () => _clearRecentSearch(query),
                backgroundColor: AppColors.surfaceVariant,
                deleteIconColor: AppColors.onSurfaceVariant,
                labelStyle: AppTextStyles.bodyMedium,
              );
            }).toList(),
          ),
        ],
        if (_recentSearches.isEmpty)
          _buildEmptyState(),
      ],
    );
  }

  Widget _buildSearchResults() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final result = _results[index];
        return _SearchResultTile(
          result: result,
          onTap: () {
            // TODO: 导航到详情页
          },
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_outlined,
            size: 64,
            color: AppColors.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '没有找到相关结果',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final SearchResult result;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.result,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      size: ModernCardSize.medium,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          if (result.type == SearchResultType.contact) ...[
            AppAvatar(
              name: result.name,
              size: AppSpacing.avatarSizeLarge,
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          if (result.type == SearchResultType.group)
            Container(
              width: AppSpacing.avatarSizeLarge,
              height: AppSpacing.avatarSizeLarge,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
              ),
              child: const Icon(
                Icons.group,
                color: Colors.white,
                size: 24,
              ),
            ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.name,
                  style: AppTextStyles.bodyMedium,
                ),
                if (result.subtitle != null)
                  Text(
                    result.subtitle!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20),
        ],
      ),
    );
  }
}

enum SearchResultType { contact, group }

class SearchResult {
  final SearchResultType type;
  final String name;
  final String? subtitle;

  SearchResult({
    required this.type,
    required this.name,
    this.subtitle,
  });
}

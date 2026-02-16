import 'package:flutter/material.dart';
import '../../components/common/avatar.dart';
import '../../components/common/modern_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _bioController = TextEditingController();

  String? _avatarUrl;
  int _selectedGender = 0;
  String _selectedRegion = '北京';

  @override
  void initState() {
    super.initState();
    // 加载用户数据
    _nicknameController.text = 'MeChat用户';
    _bioController.text = '这是我的个性签名';
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      // TODO: 保存用户信息
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('保存成功'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _selectAvatar() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXLarge),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('从相册选择'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: 打开相册
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('拍照'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: 打开相机
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            const SizedBox(height: AppSpacing.lg),
            _buildAvatarSection(),
            const SizedBox(height: AppSpacing.xl),
            _buildNicknameField(),
            const SizedBox(height: AppSpacing.md),
            _buildBioField(),
            const SizedBox(height: AppSpacing.xl),
            _buildGenderSection(),
            const SizedBox(height: AppSpacing.md),
            _buildRegionSection(),
            const SizedBox(height: AppSpacing.xl),
            _buildSaveButton(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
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
      title: Text(
        '编辑资料',
        style: AppTextStyles.titleLarge.copyWith(
          color: AppColors.onSurface,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _handleSave,
          child: Text(
            '保存',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: GestureDetector(
        onTap: _selectAvatar,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AppAvatar(
              name: _nicknameController.text,
              url: _avatarUrl,
              size: AppSpacing.avatarSizeXLarge,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNicknameField() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '昵称',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _nicknameController,
            style: AppTextStyles.bodyLarge,
            decoration: const InputDecoration(
              hintText: '请输入昵称',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            maxLength: 20,
            buildCounter: (context, {required currentLength, required isFocused, required maxLength}) {
              return Text(
                '$currentLength/$maxLength',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              );
            },
            validator: (value) {
              if (value == null || value.isEmpty) return '请输入昵称';
              if (value.length < 2) return '昵称至少2个字符';
              return null;
            },
          ),
      ],
    ),
    );
  }

  Widget _buildBioField() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '个性签名',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _bioController,
            style: AppTextStyles.bodyLarge,
            decoration: const InputDecoration(
              hintText: '介绍一下自己',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            maxLines: 3,
            maxLength: 100,
            buildCounter: (context, {required currentLength, required isFocused, required maxLength}) {
              return Text(
                '$currentLength/$maxLength',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGenderSection() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '性别',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _GenderOption(
                icon: Icons.male,
                label: '男',
                isSelected: _selectedGender == 0,
                onTap: () => setState(() => _selectedGender = 0),
              ),
              const SizedBox(width: AppSpacing.md),
              _GenderOption(
                icon: Icons.female,
                label: '女',
                isSelected: _selectedGender == 1,
                onTap: () => setState(() => _selectedGender = 1),
              ),
              const SizedBox(width: AppSpacing.md),
              _GenderOption(
                icon: Icons.block,
                label: '保密',
                isSelected: _selectedGender == 2,
                onTap: () => setState(() => _selectedGender = 2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegionSection() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '地区',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: _showRegionPicker,
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _selectedRegion,
                    style: AppTextStyles.bodyLarge,
                  ),
                ),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRegionPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 400,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXLarge),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const Text('选择地区', style: AppTextStyles.titleLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: _regions.length,
                itemBuilder: (context, index) {
                  final region = _regions[index];
                  return ListTile(
                    title: Text(region),
                    onTap: () {
                      setState(() => _selectedRegion = region);
                      Navigator.pop(context);
                    },
                    trailing: _selectedRegion == region
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  final List<String> _regions = [
    '北京', '上海', '广州', '深圳', '杭州',
    '成都', '重庆', '武汉', '西安', '南京',
    '天津', '苏州', '长沙', '郑州',
  ];

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.buttonHeight,
      child: ElevatedButton(
        onPressed: _handleSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
        ),
        child: const Text('保存', style: AppTextStyles.titleLarge),
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderOption({
    required this.icon,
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
            color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.divider,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.iconSecondary,
                size: 32,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

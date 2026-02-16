/// 登录屏幕（桌面端）
///
/// 提供用户身份验证功能，采用桌面端分屏布局。
/// 左侧为品牌展示区，右侧为登录表单。
///
/// 主要功能：
/// - 手机号和密码输入验证
/// - 登录请求处理和响应处理
/// - WebSocket连接管理
/// - 桌面端响应式布局
/// - 导航到注册页面
///
/// 桌面端设计特点：
/// - 分屏布局：左侧品牌区 + 右侧登录区
/// - 居中卡片式表单
/// - 响应式设计，适配不同屏幕尺寸

import 'dart:io';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../routes/app_routes.dart';
import '../../../services/api_service.dart';
import '../../../services/websocket_service.dart';
import '../../../repositories/auth_repository.dart';
import '../../../models/api_models.dart';

/// 登录屏幕组件
///
/// StatefulWidget组件，管理登录界面的状态和交互。
///
/// [phone] 可选参数，用于从注册页面返回时自动填充手机号
///
/// 桌面端特性：
/// - 左右分屏布局
/// - 响应式设计
/// - 固定宽度表单卡片
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.phone});

  /// 可选的手机号，用于从注册页面返回时自动填充
  final String? phone;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// 登录屏幕的状态管理类
///
/// 负责处理登录界面的所有状态管理和交互逻辑。
///
/// 功能：
/// - 管理表单输入状态（手机号、密码）
/// - 控制动画效果（淡入、滑动）
/// - 处理登录逻辑和WebSocket连接
/// - 管理UI状态（加载中、密码可见性等）
///
/// 使用TickerProviderStateMixin支持动画控制
class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  /// 手机号输入控制器
  final _phoneController = TextEditingController();

  /// 密码输入控制器
  final _passwordController = TextEditingController();

  /// 表单验证键
  final _formKey = GlobalKey<FormState>();

  /// 加载状态标志
  bool _isLoading = false;

  /// 密码可见性控制
  bool _obscurePassword = true;

  /// 淡入动画控制器
  late AnimationController _fadeController;

  /// 淡入动画
  late Animation<double> _fadeAnimation;

  /// 滑动动画控制器
  late AnimationController _slideController;

  /// 滑动动画
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // 如果从注册页返回，自动填入手机号
    if (widget.phone != null) {
      _phoneController.text = widget.phone!;
    }

    // 初始化淡入动画控制器
    _fadeController = AnimationController(
      duration: AppAnimations.slow,
      vsync: this,
    );

    // 配置淡入动画：从完全透明到完全不透明
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: AppAnimations.easeOutCubic,
      ),
    );

    // 初始化滑动动画控制器
    _slideController = AnimationController(
      duration: AppAnimations.slow,
      vsync: this,
    );

    // 配置滑动动画：从右侧30%位置滑动到原位置
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _slideController,
            curve: AppAnimations.easeOutCubic,
          ),
        );

    // 启动动画效果
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final request = LoginRequest(
          phone: _phoneController.text,
          password: _passwordController.text,
        );

        final response = await ApiService().login(request);

        setState(() => _isLoading = false);

        if (response.success) {
          print('========== 登录响应成功 ==========');
          print('Response data: ${response.data}');

          if (mounted) {
            // Connect to WebSocket after successful login
            print('正在获取 token...');
            final token = await AuthRepository().getValidToken();
            print(
              '获取到的 token: ${token != null ? "有效 (长度: ${token!.length})" : "null"}',
            );

            if (token != null && token!.isNotEmpty) {
              print('========== 开始连接 WebSocket ==========');
              print('WebSocket URL: ws://localhost:8081/ws');
              try {
                await WebSocketService().connect(token);
                print('✓ WebSocket connection initiated successfully');
              } catch (e) {
                print('✗ WebSocket connection failed: $e');
                print('Error type: ${e.runtimeType}');
                print('Stack trace: ${StackTrace.current}');
                // Continue anyway, WebSocket will retry
              }
            } else {
              print('✗ Token 为 null，跳过 WebSocket 连接');
            }
            if (mounted) {
              print('导航到主页...');
              AppRoutes.navigateToHome(context);
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response.message ?? '登录失败'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('登录失败: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  void _navigateToRegister() async {
    final phone = await Navigator.pushNamed(context, AppRoutes.register);
    if (phone != null && mounted) {
      _phoneController.text = phone as String;
    }
  }

  bool _isDesktop() {
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop();

    if (isDesktop) {
      return _buildDesktopLayout();
    } else {
      return _buildMobileLayout();
    }
  }

  /// 桌面端布局
  Widget _buildDesktopLayout() {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        color: AppColors.background,
        child: Row(
          children: [
            // 左侧品牌区
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withOpacity(0.1),
                      AppColors.primary.withOpacity(0.05),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: AppSpacing.shadowLg,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_rounded,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'MeChat',
                        style: AppTextStyles.displayMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '即时通讯，连接你我',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 右侧登录区
            Expanded(
              flex: 1,
              child: Container(
                color: Colors.white,
                child: Center(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Container(
                        width: screenWidth > 1200 ? 480 : 420,
                        constraints: const BoxConstraints(
                          maxWidth: 480,
                          minWidth: 360,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: AppSpacing.lg),
                              _buildTitle(),
                              const SizedBox(height: AppSpacing.xl),
                              _buildPhoneField(),
                              const SizedBox(height: AppSpacing.lg),
                              _buildPasswordField(),
                              const SizedBox(height: AppSpacing.md),
                              _buildForgotPassword(),
                              const SizedBox(height: AppSpacing.lg),
                              _buildLoginButton(),
                              const SizedBox(height: AppSpacing.lg),
                              _buildDivider(),
                              const SizedBox(height: AppSpacing.lg),
                              _buildRegisterLink(),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 移动端布局
  Widget _buildMobileLayout() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.background, AppColors.surfaceVariant],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.xl),
                        _buildLogo(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildTitle(),
                        const SizedBox(height: AppSpacing.xl),
                        _buildPhoneField(),
                        const SizedBox(height: AppSpacing.md),
                        _buildPasswordField(),
                        const SizedBox(height: AppSpacing.sm),
                        _buildForgotPassword(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildLoginButton(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildDivider(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildRegisterLink(),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Hero(
      tag: 'app_logo',
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppSpacing.shadowLg,
        ),
        child: const Icon(
          Icons.chat_bubble_rounded,
          size: 52,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          '欢迎回来',
          style: AppTextStyles.headlineMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '登录 MeChat，与好友保持联系',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        labelText: '手机号',
        hintText: '请输入手机号',
        prefixIcon: const Icon(Icons.phone_outlined, size: 22),
        filled: true,
        fillColor: AppColors.inputBackground,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return '请输入手机号';
        if (value.length != 11) return '手机号格式不正确';
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        labelText: '密码',
        hintText: '请输入密码',
        prefixIcon: const Icon(Icons.lock_outlined, size: 22),
        filled: true,
        fillColor: AppColors.inputBackground,
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: AppColors.iconSecondary,
          ),
          onPressed: () {
            setState(() => _obscurePassword = !_obscurePassword);
          },
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return '请输入密码';
        if (value.length < 6) return '密码长度不能少于6位';
        return null;
      },
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {},
        child: Text(
          '忘记密码？',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      height: AppSpacing.buttonHeight,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text('登录', style: AppTextStyles.titleLarge),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.divider, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            '或',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.divider, thickness: 1)),
      ],
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('还没有账号？', style: AppTextStyles.bodyMedium),
        TextButton(
          onPressed: _navigateToRegister,
          child: Text(
            '立即注册',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../components/common/modern_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../routes/app_routes.dart';
import '../../../services/api_service.dart';
import '../../../models/api_models.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _agreeToTerms = false;
  bool _sendingCode = false;
  int _countdown = 0;
  Timer? _timer;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: AppAnimations.easeOutCubic,
    ));

    _fadeController.forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _nicknameController.dispose();
    _timer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      if (!_agreeToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('请阅读并同意用户协议'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final request = RegisterRequest(
          phone: _phoneController.text,
          code: _codeController.text,
          password: _passwordController.text,
          nickname: _nicknameController.text,
        );

        final response = await ApiService().register(request);

        setState(() => _isLoading = false);

        if (response.success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('注册成功，请登录'),
                backgroundColor: AppColors.primary,
              ),
            );
            // 跳转到登录页并传递手机号
            Navigator.pop(context, _phoneController.text);
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response.message ?? '注册失败'),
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
              content: Text('注册失败: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  void _startCountdown() {
    if (_phoneController.text.length != 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入正确的手机号'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _sendingCode = true;
      _countdown = 60;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _countdown--);
        if (_countdown <= 0) {
          _sendingCode = false;
          timer.cancel();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '注册账号',
          style: AppTextStyles.titleLarge.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    _buildNicknameField(),
                    const SizedBox(height: AppSpacing.md),
                    _buildPhoneField(),
                    const SizedBox(height: AppSpacing.md),
                    _buildCodeField(),
                    const SizedBox(height: AppSpacing.md),
                    _buildPasswordField(),
                    const SizedBox(height: AppSpacing.md),
                    _buildTermsCheckbox(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildRegisterButton(),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNicknameField() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: TextFormField(
        controller: _nicknameController,
        style: AppTextStyles.bodyLarge,
        decoration: const InputDecoration(
          labelText: '昵称',
          hintText: '请输入昵称',
          prefixIcon: Icon(Icons.person_outline, size: 22),
          border: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return '请输入昵称';
          if (value.length < 2) return '昵称至少2个字符';
          return null;
        },
      ),
    );
  }

  Widget _buildPhoneField() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: TextFormField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(11),
        ],
        style: AppTextStyles.bodyLarge,
        decoration: const InputDecoration(
          labelText: '手机号',
          hintText: '请输入手机号',
          prefixIcon: Icon(Icons.phone_outlined, size: 22),
          border: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return '请输入手机号';
          if (value.length != 11) return '手机号格式不正确';
          return null;
        },
      ),
    );
  }

  Widget _buildCodeField() {
    return Row(
      children: [
        Expanded(
          child: ModernCard(
            size: ModernCardSize.medium,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: TextFormField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              style: AppTextStyles.bodyLarge,
              decoration: const InputDecoration(
                labelText: '验证码',
                hintText: '请输入验证码',
                prefixIcon: Icon(Icons.code_outlined, size: 22),
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return '请输入验证码';
                if (value.length != 6) return '验证码应为6位';
                return null;
              },
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: _sendingCode ? null : _startCountdown,
            style: ElevatedButton.styleFrom(
              backgroundColor: _sendingCode
                  ? AppColors.surfaceVariant
                  : AppColors.primary,
              foregroundColor: _sendingCode
                  ? AppColors.onSurfaceVariant
                  : AppColors.onPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              ),
            ),
            child: Text(
              _sendingCode ? '$_countdown秒' : '获取验证码',
              style: AppTextStyles.labelMedium,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return ModernCard(
      size: ModernCardSize.medium,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        style: AppTextStyles.bodyLarge,
        decoration: InputDecoration(
          labelText: '密码',
          hintText: '请输入密码',
          prefixIcon: const Icon(Icons.lock_outlined, size: 22),
          border: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.iconSecondary,
              size: 20,
            ),
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return '请输入密码';
          if (value.length < 6) return '密码至少6位';
          return null;
        },
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: _agreeToTerms,
            onChanged: (value) {
              setState(() => _agreeToTerms = value ?? false);
            },
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.primary;
              }
              return AppColors.surfaceVariant;
            }),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() => _agreeToTerms = !_agreeToTerms);
            },
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: '我已阅读并同意',
                    style: AppTextStyles.bodyMedium,
                  ),
                  TextSpan(
                    text: '《用户协议》',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const TextSpan(
                    text: '和',
                    style: AppTextStyles.bodyMedium,
                  ),
                  TextSpan(
                    text: '《隐私政策》',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      height: AppSpacing.buttonHeight,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          disabledBackgroundColor: AppColors.surfaceVariant,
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
            : const Text('注册', style: AppTextStyles.titleLarge),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

class ChatInputBar extends StatefulWidget {
  final Function(String) onSend;
  final Function()? onImageTap;
  final Function()? onVoiceTap;
  final String hintText;

  const ChatInputBar({
    required this.onSend,
    this.onImageTap,
    this.onVoiceTap,
    this.hintText = '输入消息...',
    super.key,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _isTextNotEmpty = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _isTextNotEmpty = _controller.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSend(text);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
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
              icon: Icon(
                Icons.mic_outlined,
                color: AppColors.iconSecondary,
              ),
              onPressed: widget.onVoiceTap,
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
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: widget.hintText,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textHint,
                          ),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleSend(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.sentiment_satisfied_outlined,
                        color: AppColors.iconSecondary,
                      ),
                      onPressed: () {
                        // TODO: 打开表情选择器
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (widget.onImageTap != null)
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline,
                  color: AppColors.iconSecondary,
                ),
                onPressed: widget.onImageTap,
              )
            else
              IconButton(
                icon: const Icon(Icons.camera_alt_outlined),
                color: AppColors.iconSecondary,
                onPressed: () {
                  // TODO: 打开相机
                },
              ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: _isTextNotEmpty ? _handleSend : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

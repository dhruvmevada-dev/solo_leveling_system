import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Fast single-field capture bar used in Todos and Inbox/Quickies.
class QuickAddBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onSubmit;
  final VoidCallback? onExpand;
  final IconData? leadingIcon;
  final String? expandTooltip;

  const QuickAddBar({
    super.key,
    required this.hintText,
    required this.onSubmit,
    this.onExpand,
    this.leadingIcon,
    this.expandTooltip,
  });

  @override
  State<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends State<QuickAddBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _hasText ? AppColors.primary.withAlpha(140) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          if (widget.leadingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(widget.leadingIcon, size: 18, color: AppColors.textMuted),
          ],
          Expanded(
            child: TextField(
              controller: _controller,
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
              textInputAction: TextInputAction.send,
              onChanged: (v) => setState(() => _hasText = v.trim().isNotEmpty),
              onSubmitted: (_) => _handleSubmit(),
              decoration: InputDecoration(
                hintText: widget.hintText,
                fillColor: Colors.transparent,
                filled: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
            ),
          ),
          if (widget.onExpand != null)
            IconButton(
              icon: const Icon(Icons.tune_rounded,
                  size: 18, color: AppColors.textMuted),
              tooltip: widget.expandTooltip ?? 'More options',
              onPressed: widget.onExpand,
              visualDensity: VisualDensity.compact,
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: _hasText ? AppColors.primary : AppColors.bgElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_upward_rounded,
                size: 18,
                color: _hasText ? Colors.white : AppColors.textMuted,
              ),
              onPressed: _hasText ? _handleSubmit : null,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

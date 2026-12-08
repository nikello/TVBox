import 'package:material_ui/material_ui.dart';
import 'package:tvbox_player/app/theme/app_theme.dart';

/// Focus-aware interactive wrapper designed for TV D-pad and pointer input.
///
/// Highlights the widget with a high-contrast border and subtle scale animation
/// when focused, making navigation clear on 10-foot screens.
class TvFocusableCard extends StatefulWidget {
  const TvFocusableCard({
    super.key,
    required this.child,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.borderRadius = 14,
    this.focusScale = 1.04,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final bool autofocus;
  final double borderRadius;
  final double focusScale;
  final EdgeInsetsGeometry padding;

  @override
  State<TvFocusableCard> createState() => _TvFocusableCardState();
}

class _TvFocusableCardState extends State<TvFocusableCard> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isFocused ? widget.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          onFocusChange: (focused) {
            if (_isFocused != focused) {
              setState(() => _isFocused = focused);
            }
          },
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: _isFocused
                  ? AppTheme.surfaceContainerDark
                  : AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: _isFocused
                    ? AppTheme.focusBorderColor
                    : Colors.white.withValues(alpha: 0.08),
                width: _isFocused ? 2.5 : 1,
              ),
              boxShadow: _isFocused
                  ? <BoxShadow>[
                      BoxShadow(
                        color: AppTheme.focusBorderColor.withValues(
                          alpha: 0.25,
                        ),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

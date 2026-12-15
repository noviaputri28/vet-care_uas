import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Bayangan dua arah khas neumorphism.
List<BoxShadow> neumorphicShadows({
  double depth = 5,
  double blur = 10,
  double lightAlpha = 0.9,
  double darkAlpha = 0.75,
}) {
  return <BoxShadow>[
    BoxShadow(
      color: AppColors.shadowLight.withValues(alpha: lightAlpha),
      offset: Offset(-depth, -depth),
      blurRadius: blur,
    ),
    BoxShadow(
      color: AppColors.shadowDark.withValues(alpha: darkAlpha),
      offset: Offset(depth, depth),
      blurRadius: blur,
    ),
  ];
}

/// Kartu timbul (extruded) dengan latar menyatu ke scaffold.
class NeumorphicCard extends StatelessWidget {
  const NeumorphicCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 20,
    this.depth = 5,
    this.color = AppColors.card,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double depth;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: content,
        ),
      );
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: neumorphicShadows(depth: depth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

/// Permukaan cekung (inset) untuk input, pencarian, dan slot terkunci.
class NeumorphicInset extends StatelessWidget {
  const NeumorphicInset({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.radius = 16,
    this.hasError = false,
    this.onTap,
    this.alignment,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool hasError;
  final VoidCallback? onTap;
  final AlignmentGeometry? alignment;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = hasError
        ? AppColors.terracotta
        : AppColors.insetBorder;
    final List<Color> gradientColors = hasError
        ? const <Color>[Color(0xFFF3DDD6), Color(0xFFFBF2EE)]
        : const <Color>[Color(0xFFD9E3DB), Color(0xFFEAF1EA)];

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: height,
        alignment: alignment,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor, width: hasError ? 1.4 : 1),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: child,
      ),
    );
  }
}

enum AppButtonVariant { primary, secondary, danger }

/// Tombol utama dengan animasi tekan halus.
class NeumorphicButton extends StatefulWidget {
  const NeumorphicButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.expanded = true,
    this.height = 54,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool expanded;
  final double height;
  final bool compact;

  @override
  State<NeumorphicButton> createState() => _NeumorphicButtonState();
}

class _NeumorphicButtonState extends State<NeumorphicButton> {
  bool _pressed = false;

  Color get _background {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return AppColors.primary;
      case AppButtonVariant.secondary:
        return AppColors.card;
      case AppButtonVariant.danger:
        return AppColors.dangerSoft;
    }
  }

  Color get _foreground {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return AppColors.white;
      case AppButtonVariant.secondary:
        return AppColors.textPrimary;
      case AppButtonVariant.danger:
        return AppColors.terracottaDark;
    }
  }

  List<BoxShadow> get _shadows {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            offset: const Offset(0, 8),
            blurRadius: 16,
            spreadRadius: -4,
          ),
        ];
      case AppButtonVariant.secondary:
        return neumorphicShadows(depth: 4, blur: 8);
      case AppButtonVariant.danger:
        return neumorphicShadows(depth: 4, blur: 8, darkAlpha: 0.35);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final double radius = widget.compact ? 14 : 16;
    final TextStyle textStyle = AppTextStyles.label.copyWith(
      color: _foreground,
      fontSize: widget.compact ? 12.5 : 14,
      fontWeight: FontWeight.w600,
    );

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 110),
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTap: enabled ? widget.onPressed : null,
          child: Container(
            height: widget.height,
            width: widget.expanded ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: widget.compact ? 14 : 20),
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: _shadows,
            ),
            child: Row(
              mainAxisSize: widget.expanded
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (widget.icon != null) ...<Widget>[
                  Icon(
                    widget.icon,
                    size: widget.compact ? 16 : 18,
                    color: _foreground,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(widget.label, style: textStyle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol bulat/kotak kecil dengan bayangan lembut.
class NeumorphicIconButton extends StatelessWidget {
  const NeumorphicIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.size = 44,
    this.iconSize = 20,
    this.circular = true,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  final double size;
  final double iconSize;
  final bool circular;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Color background = filled ? AppColors.primary : AppColors.card;
    final Color foreground = filled ? AppColors.white : AppColors.textPrimary;

    Widget button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        customBorder: circular
            ? const CircleBorder()
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: background,
            shape: circular ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: circular ? null : BorderRadius.circular(16),
            boxShadow: filled
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      offset: const Offset(0, 6),
                      blurRadius: 14,
                      spreadRadius: -4,
                    ),
                  ]
                : neumorphicShadows(depth: 4, blur: 8),
          ),
          child: Icon(icon, size: iconSize, color: foreground),
        ),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Tombol aksi kecil di dalam kartu janji temu.
enum AppSmallButtonTone { plain, sage, danger }

class AppSmallButton extends StatelessWidget {
  const AppSmallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = AppSmallButtonTone.plain,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppSmallButtonTone tone;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;
    switch (tone) {
      case AppSmallButtonTone.sage:
        background = AppColors.sageTint;
        foreground = AppColors.primarySoft;
        break;
      case AppSmallButtonTone.danger:
        background = AppColors.dangerSoft;
        foreground = AppColors.terracottaDark;
        break;
      case AppSmallButtonTone.plain:
        background = AppColors.card;
        foreground = AppColors.textPrimary;
        break;
    }

    final Widget content = Container(
      height: 36,
      padding: EdgeInsets.symmetric(horizontal: expanded ? 6 : 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        boxShadow: tone == AppSmallButtonTone.plain
            ? neumorphicShadows(depth: 3, blur: 6)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 5),
          ],
          if (expanded)
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.badge.copyWith(
                  color: foreground,
                  fontSize: 12,
                ),
              ),
            )
          else
            Text(
              label,
              style: AppTextStyles.badge.copyWith(
                color: foreground,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );

    return GestureDetector(
      onTap: onPressed,
      child: expanded
          ? SizedBox(width: double.infinity, child: content)
          : content,
    );
  }
}

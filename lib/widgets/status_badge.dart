import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum StatusTone { sage, peach, coral, neutral }

/// Badge status kecil (Terjadwal, Selesai, Segera, Belum ada, dst.).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
  });

  final String label;
  final StatusTone tone;

  Color get _background {
    switch (tone) {
      case StatusTone.sage:
        return AppColors.sageTint;
      case StatusTone.peach:
        return AppColors.peach;
      case StatusTone.coral:
        return AppColors.dangerSoft;
      case StatusTone.neutral:
        return AppColors.inset;
    }
  }

  Color get _foreground {
    switch (tone) {
      case StatusTone.sage:
        return AppColors.primarySoft;
      case StatusTone.peach:
        return AppColors.peachText;
      case StatusTone.coral:
        return AppColors.terracottaDark;
      case StatusTone.neutral:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.badge.copyWith(color: _foreground, fontSize: 11.5),
      ),
    );
  }
}

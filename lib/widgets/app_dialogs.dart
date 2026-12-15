import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'neumorphic.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Konfirmasi',
  String cancelLabel = 'Kembali',
  bool destructive = false,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
        actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
        title: Text(title),
        content: Text(message, style: AppTextStyles.body),
        actions: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: NeumorphicButton(
                  label: cancelLabel,
                  variant: AppButtonVariant.secondary,
                  height: 46,
                  compact: true,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeumorphicButton(
                  label: confirmLabel,
                  variant: destructive
                      ? AppButtonVariant.danger
                      : AppButtonVariant.primary,
                  height: 46,
                  compact: true,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return result ?? false;
}

void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.terracottaDark : AppColors.primary,
      ),
    );
}

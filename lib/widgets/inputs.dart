import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import 'neumorphic.dart';

/// Label field dengan tanda wajib berwarna coral.
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel({super.key, required this.text, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(text: text, style: AppTextStyles.label),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.terracottaDark),
            ),
        ],
      ),
    );
  }
}

/// Input teks dengan tampilan cekung (inset) dan validasi inline.
class AppFormField extends StatelessWidget {
  const AppFormField({
    super.key,
    required this.controller,
    required this.hint,
    this.label,
    this.required = false,
    this.validator,
    this.helperText,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.prefixIcon,
    this.suffix,
    this.readOnly = false,
    this.onTap,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final String? label;
  final bool required;
  final String? Function(String?)? validator;
  final String? helperText;
  final int maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: controller.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => validator == null ? null : validator!(controller.text),
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (label != null) ...<Widget>[
              AppFieldLabel(text: label!, required: required),
              const SizedBox(height: 8),
            ],
            NeumorphicInset(
              hasError: state.hasError,
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: maxLines > 1 ? 12 : 14,
              ),
              child: Row(
                crossAxisAlignment: maxLines > 1
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: <Widget>[
                  if (prefixIcon != null) ...<Widget>[
                    Icon(prefixIcon, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: TextFormField(
                      controller: controller,
                      readOnly: readOnly,
                      onTap: onTap,
                      maxLines: maxLines,
                      minLines: minLines,
                      keyboardType: keyboardType,
                      textInputAction: textInputAction,
                      textCapitalization: textCapitalization,
                      inputFormatters: inputFormatters,
                      autofocus: autofocus,
                      style: AppTextStyles.input,
                      onChanged: state.didChange,
                      decoration: InputDecoration.collapsed(
                        hintText: hint,
                        hintStyle: AppTextStyles.hint,
                      ),
                    ),
                  ),
                  if (suffix != null) ...<Widget>[
                    const SizedBox(width: 8),
                    suffix!,
                  ],
                ],
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 2),
                child: Text(state.errorText!, style: AppTextStyles.error),
              )
            else if (helperText != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 2),
                child: Text(helperText!, style: AppTextStyles.small),
              ),
          ],
        );
      },
    );
  }
}

/// Kolom pencarian cekung dengan ikon kaca pembesar.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return NeumorphicInset(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppTextStyles.input,
              decoration: InputDecoration.collapsed(
                hintText: hint,
                hintStyle: AppTextStyles.hint,
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (BuildContext context, TextEditingValue value, Widget? _) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return GestureDetector(
                onTap: () {
                  controller.clear();
                  onChanged?.call('');
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Dropdown dengan gaya form VetCare.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    required this.hint,
    this.label,
    this.required = false,
    this.value,
    this.validator,
    this.helperText,
  });

  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final String hint;
  final String? label;
  final bool required;
  final T? value;
  final String? Function(T?)? validator;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null) ...<Widget>[
          AppFieldLabel(text: label!, required: required),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
          style: AppTextStyles.input,
          hint: Text(hint, style: AppTextStyles.hint),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: items
              .map(
                (T item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(itemLabel(item), style: AppTextStyles.input),
                ),
              )
              .toList(),
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: onChanged,
        ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(helperText!, style: AppTextStyles.small),
          ),
      ],
    );
  }
}

/// Field tanggal dengan date picker dan validasi inline.
class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.hint,
    this.label,
    this.required = false,
    this.validator,
    this.helperText,
    this.firstDate,
    this.lastDate,
    this.initialDate,
    this.pickerHelpText,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String hint;
  final String? label;
  final bool required;
  final String? Function(DateTime?)? validator;
  final String? helperText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateTime? initialDate;
  final String? pickerHelpText;

  Future<void> _pickDate(FormFieldState<DateTime> state) async {
    final DateTime now = DateTime.now();
    final DateTime first = firstDate ?? DateTime(2000);
    final DateTime last = lastDate ?? DateTime(now.year + 5, 12, 31);
    DateTime initial = value ?? initialDate ?? now;
    if (initial.isBefore(first)) {
      initial = first;
    }
    if (initial.isAfter(last)) {
      initial = last;
    }
    final DateTime? picked = await showDatePicker(
      context: state.context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: pickerHelpText ?? 'Pilih tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked == null || !state.mounted) {
      return;
    }
    state.didChange(picked);
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: value,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      builder: (FormFieldState<DateTime> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (label != null) ...<Widget>[
              AppFieldLabel(text: label!, required: required),
              const SizedBox(height: 8),
            ],
            NeumorphicInset(
              hasError: state.hasError,
              onTap: () => _pickDate(state),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      value == null
                          ? hint
                          : AppDateFormatters.shortDate(value!),
                      style: value == null
                          ? AppTextStyles.hint
                          : AppTextStyles.input,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 17,
                    color: AppColors.primarySoft,
                  ),
                ],
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 2),
                child: Text(state.errorText!, style: AppTextStyles.error),
              )
            else if (helperText != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 2),
                child: Text(helperText!, style: AppTextStyles.small),
              ),
          ],
        );
      },
    );
  }
}

/// Kontrol tersegmentasi dua opsi (Pemeriksaan/Vaksinasi).
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return NeumorphicInset(
      padding: const EdgeInsets.all(4),
      radius: 16,
      child: Row(
        children: options.map((String option) {
          final bool isSelected = option == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? <BoxShadow>[
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            offset: const Offset(0, 5),
                            blurRadius: 10,
                            spreadRadius: -2,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  option,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 13,
                    color: isSelected
                        ? AppColors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Opsi radio dengan latar sage saat dipilih.
class AppRadioOption extends StatelessWidget {
  const AppRadioOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.sageTint : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

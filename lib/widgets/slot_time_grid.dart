import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'neumorphic.dart';

/// Grid 18 slot waktu dengan tiga status: tersedia, dipilih, terkunci.
class SlotTimeGrid extends StatelessWidget {
  const SlotTimeGrid({
    super.key,
    required this.slots,
    required this.bookedSlots,
    required this.onSlotSelected,
    this.selectedSlot,
  });

  final List<String> slots;
  final Set<String> bookedSlots;
  final String? selectedSlot;
  final ValueChanged<String> onSlotSelected;

  String _label(String slot) => slot.replaceAll(':', '.');

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: slots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 46,
      ),
      itemBuilder: (BuildContext context, int index) {
        final String slot = slots[index];
        final bool booked = bookedSlots.contains(slot);
        final bool selected = selectedSlot == slot;

        if (booked) {
          return NeumorphicInset(
            radius: 13,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 12,
                  color: AppColors.disabledText,
                ),
                const SizedBox(width: 4),
                Text(
                  _label(slot),
                  style: AppTextStyles.slot.copyWith(
                    color: AppColors.disabledText,
                  ),
                ),
              ],
            ),
          );
        }

        if (selected) {
          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(13),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  offset: const Offset(0, 5),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Text(
              _label(slot),
              style: AppTextStyles.slot.copyWith(color: AppColors.white),
            ),
          );
        }

        return GestureDetector(
          onTap: () => onSlotSelected(slot),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(13),
              boxShadow: neumorphicShadows(depth: 4, blur: 8),
            ),
            child: Text(
              _label(slot),
              style: AppTextStyles.slot.copyWith(color: AppColors.primarySoft),
            ),
          ),
        );
      },
    );
  }
}

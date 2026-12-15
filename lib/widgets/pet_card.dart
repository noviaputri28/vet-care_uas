import 'package:material_ui/material_ui.dart';

import '../models/pet_model.dart';
import '../services/clinic_business_logic.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import 'neumorphic.dart';
import 'status_badge.dart';

/// Kartu daftar pasien: hewan, pemilik, telepon, dan vaksin berikutnya.
class PetCard extends StatelessWidget {
  const PetCard({
    super.key,
    required this.pet,
    required this.nextVaccine,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final PetModel pet;
  final NextVaccineInfo? nextVaccine;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  StatusTone get _tone {
    if (nextVaccine == null) {
      return StatusTone.neutral;
    }
    if (ClinicBusinessLogic.isOverdue(nextVaccine!.date)) {
      return StatusTone.coral;
    }
    if (ClinicBusinessLogic.isDueSoon(nextVaccine!.date)) {
      return StatusTone.peach;
    }
    return StatusTone.sage;
  }

  String get _badgeLabel {
    if (nextVaccine == null) {
      return 'Belum ada';
    }
    if (ClinicBusinessLogic.isOverdue(nextVaccine!.date)) {
      return 'Terlambat';
    }
    if (ClinicBusinessLogic.isDueSoon(nextVaccine!.date)) {
      return 'Segera';
    }
    return 'Terjadwal';
  }

  String get _vaccineLabel {
    if (nextVaccine == null) {
      return 'Vaksin: Belum dijadwalkan';
    }
    return 'Vaksin: ${AppDateFormatters.shortDate(nextVaccine!.date)}';
  }

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.sageTint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.pets_rounded,
                  size: 25,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      pet.petName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${pet.petType} · ${pet.ownerName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'Aksi pasien',
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (String value) {
                    if (value == 'edit') {
                      onEdit?.call();
                    } else if (value == 'delete') {
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        if (onEdit != null)
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.primarySoft,
                                ),
                                SizedBox(width: 8),
                                Text('Edit data'),
                              ],
                            ),
                          ),
                        if (onDelete != null)
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.terracottaDark,
                                ),
                                SizedBox(width: 8),
                                Text('Hapus data'),
                              ],
                            ),
                          ),
                      ],
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: 13),
          const Divider(),
          const SizedBox(height: 11),
          Row(
            children: <Widget>[
              Text('Telepon', style: AppTextStyles.body),
              const Spacer(),
              Text(pet.ownerPhone, style: AppTextStyles.bodyStrong),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _vaccineLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: nextVaccine == null
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(label: _badgeLabel, tone: _tone),
            ],
          ),
        ],
      ),
    );
  }
}

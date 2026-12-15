import 'package:material_ui/material_ui.dart';

import '../models/pet_model.dart';
import '../services/clinic_business_logic.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import 'neumorphic.dart';
import 'status_badge.dart';

String vaccineDaysLabel(NextVaccineInfo next) {
  final int days = ClinicBusinessLogic.daysUntil(next.date);
  if (days < 0) {
    return 'Terlambat ${-days} hari';
  }
  if (days == 0) {
    return 'Hari ini';
  }
  if (days == 1) {
    return 'Besok';
  }
  return '$days hari lagi';
}

StatusTone vaccineBadgeTone(NextVaccineInfo next) {
  if (ClinicBusinessLogic.isOverdue(next.date)) {
    return StatusTone.coral;
  }
  if (ClinicBusinessLogic.isDueSoon(next.date)) {
    return StatusTone.peach;
  }
  return StatusTone.sage;
}

String vaccineBadgeLabel(NextVaccineInfo next) {
  if (ClinicBusinessLogic.isOverdue(next.date)) {
    return 'Terlambat';
  }
  if (ClinicBusinessLogic.isDueSoon(next.date)) {
    return 'Segera';
  }
  return 'Terjadwal';
}

/// Kartu pengingat vaksin horizontal di Beranda.
class VaccineReminderCard extends StatelessWidget {
  const VaccineReminderCard({
    super.key,
    required this.pet,
    required this.next,
    required this.onTap,
  });

  final PetModel pet;
  final NextVaccineInfo next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool urgent = ClinicBusinessLogic.isDueSoon(next.date);
    return NeumorphicCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 4,
            height: 74,
            decoration: BoxDecoration(
              color: urgent ? AppColors.terracotta : AppColors.sage,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${pet.petName} · ${pet.petType}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                    StatusBadge(
                      label: vaccineBadgeLabel(next),
                      tone: vaccineBadgeTone(next),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  next.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 3),
                Text(
                  '${AppDateFormatters.shortDate(next.date)} · '
                  '${vaccineDaysLabel(next)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner jadwal vaksin berikutnya di halaman detail hewan.
class VaccineNextBanner extends StatelessWidget {
  const VaccineNextBanner({
    super.key,
    required this.next,
    this.onTestNotification,
  });

  final NextVaccineInfo? next;
  final VoidCallback? onTestNotification;

  @override
  Widget build(BuildContext context) {
    final bool hasNext = next != null;
    final bool urgent = hasNext && ClinicBusinessLogic.isDueSoon(next!.date);
    final Color accent = urgent ? AppColors.terracotta : AppColors.sage;
    final Color dateColor = urgent
        ? AppColors.terracottaDark
        : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: neumorphicShadows(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 5, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.verified_user_outlined,
                            size: 19,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Vaksin berikutnya',
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          if (hasNext)
                            StatusBadge(
                              label: vaccineBadgeLabel(next!),
                              tone: vaccineBadgeTone(next!),
                            ),
                        ],
                      ),
                      if (!hasNext) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada riwayat vaksin',
                          style: AppTextStyles.sectionTitle.copyWith(
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tambahkan catatan pemeriksaan dengan vaksin agar '
                          'jadwal berikutnya dihitung otomatis.',
                          style: AppTextStyles.body,
                        ),
                      ] else ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          AppDateFormatters.longDate(next!.date),
                          style: AppTextStyles.pageTitle.copyWith(
                            fontSize: 24,
                            color: dateColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(next!.label, style: AppTextStyles.body),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: 'Dosis terakhir',
                          value: next!.previousLabel,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: 'Tanggal pemberian',
                          value: AppDateFormatters.shortDate(
                            next!.previousDate,
                          ),
                        ),
                        if (onTestNotification != null) ...<Widget>[
                          const SizedBox(height: 14),
                          NeumorphicButton(
                            label: 'Uji notifikasi sekarang',
                            icon: Icons.notifications_none_rounded,
                            variant: AppButtonVariant.secondary,
                            height: 46,
                            onPressed: onTestNotification,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pratinjau perhitungan vaksin berikutnya di form rekam medis.
class VaccinePreviewCard extends StatelessWidget {
  const VaccinePreviewCard({
    super.key,
    required this.next,
    this.unchanged = false,
  });

  final NextVaccineInfo? next;
  final bool unchanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.sageTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PRATINJAU VAKSIN BERIKUTNYA',
            style: AppTextStyles.eyebrow.copyWith(color: AppColors.primarySoft),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text('Dosis berikutnya', style: AppTextStyles.body),
              const Spacer(),
              Text(
                unchanged ? 'Tidak berubah' : next?.label ?? 'Belum ada jadwal',
                style: AppTextStyles.bodyStrong,
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: <Widget>[
              Text('Tanggal', style: AppTextStyles.body),
              const Spacer(),
              Text(
                next == null ? '—' : AppDateFormatters.longDate(next!.date),
                style: AppTextStyles.bodyStrong,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Jadwal dihitung otomatis dari tanggal pemberian vaksin aktual.',
            style: AppTextStyles.small,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.body),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.bodyStrong,
          ),
        ),
      ],
    );
  }
}

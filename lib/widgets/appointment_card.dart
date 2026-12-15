import 'package:material_ui/material_ui.dart';

import '../models/appointment_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'neumorphic.dart';
import 'status_badge.dart';

/// Kartu janji temu dengan aksi status (Selesai/Ubah jadwal/Batalkan).
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.onComplete,
    this.onReschedule,
    this.onCancel,
    this.onDelete,
  });

  final AppointmentModel appointment;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;

  StatusTone get _tone {
    if (appointment.isDone) {
      return StatusTone.sage;
    }
    if (appointment.isCancelled) {
      return StatusTone.coral;
    }
    return StatusTone.peach;
  }

  @override
  Widget build(BuildContext context) {
    final bool showActions = appointment.isScheduled;
    return NeumorphicCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.schedule_rounded,
                size: 17,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                appointment.slotTime.replaceAll(':', '.'),
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
              ),
              const SizedBox(width: 6),
              Container(
                width: 3,
                height: 3,
                decoration: const BoxDecoration(
                  color: AppColors.textSecondary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  appointment.visitType,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body,
                ),
              ),
              const SizedBox(width: 4),
              StatusBadge(label: appointment.status, tone: _tone),
              if (onDelete != null) ...<Widget>[
                const SizedBox(width: 2),
                PopupMenuButton<String>(
                  tooltip: 'Aksi janji temu',
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (String value) {
                    if (value == 'delete') {
                      onDelete!();
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      const <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.terracottaDark,
                              ),
                              SizedBox(width: 8),
                              Text('Hapus janji temu'),
                            ],
                          ),
                        ),
                      ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: appointment.petName,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                ),
                TextSpan(
                  text: ' · ${appointment.ownerName}',
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (appointment.petType.isNotEmpty ||
              appointment.complaint.isNotEmpty) ...<Widget>[
            const SizedBox(height: 3),
            Text(
              <String>[
                if (appointment.petType.isNotEmpty) appointment.petType,
                if (appointment.complaint.isNotEmpty) appointment.complaint,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.small,
            ),
          ],
          if (showActions) ...<Widget>[
            const SizedBox(height: 13),
            const Divider(),
            const SizedBox(height: 11),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppSmallButton(
                    label: 'Selesai',
                    icon: Icons.check_rounded,
                    tone: AppSmallButtonTone.sage,
                    expanded: true,
                    onPressed: onComplete,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppSmallButton(
                    label: 'Ubah jadwal',
                    tone: AppSmallButtonTone.plain,
                    expanded: true,
                    onPressed: onReschedule,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppSmallButton(
                    label: 'Batalkan',
                    tone: AppSmallButtonTone.danger,
                    expanded: true,
                    onPressed: onCancel,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

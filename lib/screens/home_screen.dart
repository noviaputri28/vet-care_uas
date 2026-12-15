import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/appointment_model.dart';
import '../providers/appointment_provider.dart';
import '../providers/pet_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import '../widgets/appointment_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';
import '../widgets/vaccine_banner.dart';
import '../widgets/vaccine_reminder_carousel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(int hour) {
    if (hour < 11) {
      return 'Selamat pagi';
    }
    if (hour < 15) {
      return 'Selamat siang';
    }
    if (hour < 18) {
      return 'Selamat sore';
    }
    return 'Selamat malam';
  }

  Future<void> _refresh(
    PetProvider petProvider,
    AppointmentProvider appointmentProvider,
  ) async {
    await Future.wait(<Future<void>>[
      petProvider.loadData(showLoading: false),
      appointmentProvider.loadTodayAppointments(),
    ]);
  }

  Future<void> _showVaccineReminders(
    BuildContext context,
    List<VaccineReminder> reminders,
  ) async {
    final int? petId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.68,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        'Pengingat vaksin',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const Spacer(),
                      NeumorphicIconButton(
                        icon: Icons.close_rounded,
                        size: 36,
                        iconSize: 18,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Jadwal vaksin berikutnya untuk seluruh pasien.',
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 14),
                  if (reminders.isEmpty)
                    const EmptyStateView(
                      title: 'Belum ada pengingat',
                      message:
                          'Tambahkan catatan vaksinasi untuk melihat jadwal '
                          'vaksin berikutnya di sini.',
                      icon: Icons.notifications_none_rounded,
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: reminders.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (BuildContext context, int index) {
                          final VaccineReminder reminder = reminders[index];
                          return NeumorphicCard(
                            padding: const EdgeInsets.all(14),
                            onTap: () =>
                                Navigator.of(sheetContext).pop(reminder.pet.id),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.sageTint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.vaccines_outlined,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        '${reminder.pet.petName} · '
                                        '${reminder.pet.petType}',
                                        style: AppTextStyles.cardTitle,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${reminder.next.label} · '
                                        '${AppDateFormatters.shortDate(reminder.next.date)}',
                                        style: AppTextStyles.small,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusBadge(
                                  label: vaccineBadgeLabel(reminder.next),
                                  tone: vaccineBadgeTone(reminder.next),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (petId != null && context.mounted) {
      context.push('/pets/$petId');
    }
  }

  Future<void> _completeAppointment(
    BuildContext context,
    AppointmentProvider provider,
    AppointmentModel appointment,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Tandai selesai?',
      message:
          'Janji temu ${appointment.petName} pukul '
          '${appointment.slotTime.replaceAll(':', '.')} akan ditandai selesai.',
      confirmLabel: 'Selesai',
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await provider.updateStatus(appointment.id!, AppointmentModel.statusDone);
      if (!context.mounted) {
        return;
      }
      showAppSnackBar(context, 'Janji temu ditandai selesai.');
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showAppSnackBar(
        context,
        'Status janji temu gagal diperbarui.',
        isError: true,
      );
    }
  }

  Future<void> _cancelAppointment(
    BuildContext context,
    AppointmentProvider provider,
    AppointmentModel appointment,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Batalkan janji temu?',
      message:
          'Slot ${appointment.slotTime.replaceAll(':', '.')} milik '
          '${appointment.petName} akan tersedia kembali untuk pasien lain.',
      confirmLabel: 'Batalkan',
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await provider.updateStatus(
        appointment.id!,
        AppointmentModel.statusCancelled,
      );
      if (!context.mounted) {
        return;
      }
      showAppSnackBar(context, 'Janji temu dibatalkan.');
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showAppSnackBar(context, 'Janji temu gagal dibatalkan.', isError: true);
    }
  }

  Future<void> _deleteAppointment(
    BuildContext context,
    AppointmentProvider provider,
    AppointmentModel appointment,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus janji temu?',
      message:
          'Janji temu ${appointment.petName} pukul '
          '${appointment.slotTime.replaceAll(':', '.')} akan dihapus '
          'permanen.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await provider.deleteAppointment(appointment.id!);
      if (!context.mounted) {
        return;
      }
      showAppSnackBar(context, 'Janji temu berhasil dihapus.');
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showAppSnackBar(context, 'Janji temu gagal dihapus.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int hour = DateTime.now().hour;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer2<PetProvider, AppointmentProvider>(
          builder:
              (
                BuildContext context,
                PetProvider petProvider,
                AppointmentProvider appointmentProvider,
                Widget? child,
              ) {
                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.card,
                  onRefresh: () => _refresh(petProvider, appointmentProvider),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 130),
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.pets_rounded,
                              color: AppColors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'VetCare',
                            style: AppTextStyles.pageTitle.copyWith(
                              fontSize: 25,
                            ),
                          ),
                          const Spacer(),
                          NeumorphicIconButton(
                            icon: Icons.notifications_none_rounded,
                            tooltip: 'Pengingat vaksin',
                            onPressed: () => _showVaccineReminders(
                              context,
                              petProvider.vaccineReminders,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Text(
                        AppDateFormatters.fullDateUpper(DateTime.now()),
                        style: AppTextStyles.eyebrow,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_greeting(hour)}, Admin',
                        style: AppTextStyles.greeting,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pantau aktivitas klinik hari ini.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 22),
                      Text('RINGKASAN KLINIK', style: AppTextStyles.eyebrow),
                      const SizedBox(height: 12),
                      if (petProvider.isLoading && !petProvider.hasData)
                        const LoadingStateView(message: 'Memuat data klinik...')
                      else ...<Widget>[
                        SizedBox(
                          height: 112,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(
                                child: _SummaryCard(
                                  icon: Icons.calendar_today_rounded,
                                  value: appointmentProvider.todayAppointments
                                      .where(
                                        (AppointmentModel appointment) =>
                                            !appointment.isCancelled,
                                      )
                                      .length
                                      .toString()
                                      .padLeft(2, '0'),
                                  label: 'Janji hari ini',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SummaryCard(
                                  icon: Icons.pets_rounded,
                                  value: petProvider.pets.length
                                      .toString()
                                      .padLeft(2, '0'),
                                  label: 'Pasien hewan',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SummaryCard(
                                  icon: Icons.shield_outlined,
                                  value: petProvider.soonVaccineCount
                                      .toString()
                                      .padLeft(2, '0'),
                                  label: 'Vaksin segera',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        NeumorphicInset(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.schedule_rounded,
                                size: 16,
                                color: AppColors.primarySoft,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sisa slot hari ini',
                                style: AppTextStyles.small.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${appointmentProvider.availableSlotsToday} dari '
                                '${appointmentProvider.totalSlots}',
                                style: AppTextStyles.bodyStrong,
                              ),
                            ],
                          ),
                        ),
                        if (petProvider.error != null) ...<Widget>[
                          const SizedBox(height: 16),
                          ErrorStateView(
                            message: petProvider.error!,
                            onRetry: () => petProvider.loadData(),
                          ),
                        ] else if (petProvider
                            .vaccineReminders
                            .isNotEmpty) ...<Widget>[
                          const SizedBox(height: 24),
                          Row(
                            children: <Widget>[
                              Text(
                                'Pengingat vaksin',
                                style: AppTextStyles.sectionTitle,
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _showVaccineReminders(
                                  context,
                                  petProvider.vaccineReminders,
                                ),
                                child: Text(
                                  'Lihat semua',
                                  style: AppTextStyles.small.copyWith(
                                    color: AppColors.primarySoft,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          VaccineReminderCarousel(
                            reminders: petProvider.vaccineReminders,
                          ),
                        ],
                        const SizedBox(height: 26),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Janji temu hari ini',
                                style: AppTextStyles.sectionTitle,
                              ),
                            ),
                            NeumorphicButton(
                              label: 'Tambah',
                              icon: Icons.add_rounded,
                              expanded: false,
                              compact: true,
                              height: 40,
                              variant: AppButtonVariant.secondary,
                              onPressed: () => context.go('/booking'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (appointmentProvider.isLoading &&
                            appointmentProvider.todayAppointments.isEmpty)
                          const LoadingStateView(
                            message: 'Memuat janji temu...',
                          )
                        else if (appointmentProvider.error != null)
                          ErrorStateView(
                            message: appointmentProvider.error!,
                            onRetry: appointmentProvider.loadTodayAppointments,
                          )
                        else if (appointmentProvider.todayAppointments.isEmpty)
                          EmptyStateView(
                            title: 'Belum ada janji temu',
                            message: 'Jadwal kunjungan hari ini masih kosong.',
                            icon: Icons.event_available_rounded,
                            actionLabel: 'Tambah janji temu',
                            onAction: () => context.go('/booking'),
                          )
                        else
                          ...appointmentProvider.todayAppointments.map(
                            (AppointmentModel appointment) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: AppointmentCard(
                                appointment: appointment,
                                onTap: () =>
                                    context.push('/pets/${appointment.petId}'),
                                onComplete: () => _completeAppointment(
                                  context,
                                  appointmentProvider,
                                  appointment,
                                ),
                                onReschedule: () => context.push(
                                  '/appointments/book?appointmentId='
                                  '${appointment.id}',
                                ),
                                onCancel: () => _cancelAppointment(
                                  context,
                                  appointmentProvider,
                                  appointment,
                                ),
                                onDelete: () => _deleteAppointment(
                                  context,
                                  appointmentProvider,
                                  appointment,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                );
              },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.textPrimary),
          const Spacer(),
          Text(value, style: AppTextStyles.statNumber),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.small.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

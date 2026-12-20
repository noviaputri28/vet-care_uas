import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/medical_record_model.dart';
import '../models/pet_model.dart';
import '../providers/appointment_provider.dart';
import '../providers/pet_provider.dart';
import '../services/clinic_business_logic.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/formatters.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import '../widgets/vaccine_banner.dart';

class PetDetailScreen extends StatefulWidget {
  const PetDetailScreen({super.key, required this.petId});

  final int petId;

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final PetProvider provider = context.read<PetProvider>();
      if (provider.petById(widget.petId) == null && !provider.isLoading) {
        provider.loadData();
      }
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pets');
    }
  }

  Future<void> _testNotification(PetModel pet, NextVaccineInfo next) async {
    final bool sent = await NotificationService.instance.showTestNotification(
      petName: pet.petName,
      vaccineLabel: next.label,
      date: next.date,
    );
    if (!mounted) {
      return;
    }
    if (sent) {
      showAppSnackBar(context, 'Notifikasi uji berhasil dikirim.');
    } else {
      showAppSnackBar(
        context,
        'Notifikasi tidak dapat dikirim. Periksa izin notifikasi perangkat.',
        isError: true,
      );
    }
  }

  Future<void> _deletePet(PetModel pet) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus data ${pet.petName}?',
      message:
          'Data hewan, janji temu, dan riwayat pemeriksaannya akan dihapus.',
      confirmLabel: 'Hapus data',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final PetProvider petProvider = context.read<PetProvider>();
    final AppointmentProvider appointmentProvider = context
        .read<AppointmentProvider>();
    try {
      await petProvider.deletePet(pet.id!);
      await appointmentProvider.loadTodayAppointments();
      if (!mounted) {
        return;
      }
      showAppSnackBar(context, 'Data ${pet.petName} berhasil dihapus.');
      _back();
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        'Data hewan gagal dihapus. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<PetProvider>(
          builder: (BuildContext context, PetProvider provider, Widget? child) {
            final PetModel? pet = provider.petById(widget.petId);

            if (pet == null) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      NeumorphicIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        iconSize: 17,
                        onPressed: _back,
                      ),
                      const SizedBox(width: 12),
                      Text('REKAM PASIEN', style: AppTextStyles.eyebrow),
                    ],
                  ),
                  const SizedBox(height: 40),
                  if (provider.isLoading)
                    const LoadingStateView(message: 'Memuat data pasien...')
                  else
                    ErrorStateView(
                      title: 'Data hewan tidak ditemukan',
                      message:
                          'Data pasien mungkin sudah dihapus atau belum '
                          'dimuat.',
                      onRetry: () => provider.loadData(),
                    ),
                ],
              );
            }

            final NextVaccineInfo? next = provider.nextVaccineForPet(pet);
            final List<MedicalRecordModel> records = provider
                .recordsForPet(pet.id!)
                .reversed
                .toList();
            final AgeInfo age = ClinicBusinessLogic.ageFromBirthDate(
              pet.birthDate,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    NeumorphicIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      iconSize: 17,
                      tooltip: 'Kembali',
                      onPressed: _back,
                    ),
                    const SizedBox(width: 12),
                    Text('REKAM PASIEN', style: AppTextStyles.eyebrow),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Detail Hewan', style: AppTextStyles.pageTitle),
                const SizedBox(height: 20),
                NeumorphicCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppColors.sageTint,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.pets_rounded,
                              size: 26,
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
                                  style: AppTextStyles.cardTitle.copyWith(
                                    fontSize: 19,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${pet.petType} · ${age.label}',
                                  style: AppTextStyles.body,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 12),
                      _DetailRow(
                        label: 'Tanggal lahir',
                        value: AppDateFormatters.shortDate(pet.birthDate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                NeumorphicCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 19,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Informasi pemilik',
                            style: AppTextStyles.cardTitle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(label: 'Nama', value: pet.ownerName),
                      const SizedBox(height: 8),
                      _DetailRow(label: 'Telepon', value: pet.ownerPhone),
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'Alamat',
                        value: pet.ownerAddress.trim().isEmpty
                            ? '—'
                            : pet.ownerAddress,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                VaccineNextBanner(
                  next: next,
                  onTestNotification: next == null
                      ? null
                      : () => _testNotification(pet, next),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Riwayat pemeriksaan',
                        style: AppTextStyles.sectionTitle,
                      ),
                    ),
                    if (records.isNotEmpty)
                      Text(
                        '${records.length} catatan',
                        style: AppTextStyles.small,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (records.isEmpty)
                  EmptyStateView(
                    title: 'Belum ada riwayat pemeriksaan',
                    message:
                        'Catat pemeriksaan dan vaksinasi pertama untuk hewan '
                        'ini.',
                    icon: Icons.description_outlined,
                    actionLabel: 'Tambah catatan',
                    onAction: () => context.push('/pets/${pet.id}/records/new'),
                  )
                else
                  ...records.map(
                    (MedicalRecordModel record) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _MedicalHistoryCard(record: record),
                    ),
                  ),
                const SizedBox(height: 10),
                NeumorphicButton(
                  label: 'Tambah catatan pemeriksaan',
                  icon: Icons.add_rounded,
                  onPressed: () => context.push('/pets/${pet.id}/records/new'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: NeumorphicButton(
                        label: 'Edit data hewan',
                        icon: Icons.edit_outlined,
                        variant: AppButtonVariant.secondary,
                        height: 48,
                        compact: true,
                        onPressed: () =>
                            context.push('/pets/form?id=${pet.id}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NeumorphicButton(
                        label: 'Hapus data hewan',
                        icon: Icons.delete_outline_rounded,
                        variant: AppButtonVariant.danger,
                        height: 48,
                        compact: true,
                        onPressed: () => _deletePet(pet),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.body),
        const SizedBox(width: 16),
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

class _MedicalHistoryCard extends StatelessWidget {
  const _MedicalHistoryCard({required this.record});

  final MedicalRecordModel record;

  @override
  Widget build(BuildContext context) {
    final String complaint = record.complaint.trim().isEmpty
        ? 'Tidak ada keluhan.'
        : record.complaint.trim();
    final String diagnosis = record.diagnosis.trim().isEmpty
        ? '—'
        : record.diagnosis.trim();
    final String notes = record.notes.trim().isEmpty
        ? '—'
        : record.notes.trim();

    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppDateFormatters.examDateUpper(record.examDate),
            style: AppTextStyles.eyebrow.copyWith(
              letterSpacing: 0.7,
              color: AppColors.primarySoft,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Pemeriksaan rutin',
            style: AppTextStyles.cardTitle.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _HistoryLine(label: 'Keluhan', value: complaint),
          const SizedBox(height: 4),
          _HistoryLine(label: 'Diagnosis', value: diagnosis),
          const SizedBox(height: 4),
          _HistoryLine(label: 'Catatan', value: notes),
          if (record.hasVaccine) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Vaksin diberikan', style: AppTextStyles.body),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        ClinicBusinessLogic.vaccineTypeLabel(
                          record.vaccineType,
                        ),
                        textAlign: TextAlign.right,
                        style: AppTextStyles.bodyStrong,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppDateFormatters.shortDate(record.vaccineDate!),
                        style: AppTextStyles.small,
                      ),
                    ],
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

class _HistoryLine extends StatelessWidget {
  const _HistoryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(text: '$label: ', style: AppTextStyles.bodyStrong),
          TextSpan(text: value, style: AppTextStyles.body),
        ],
      ),
    );
  }
}

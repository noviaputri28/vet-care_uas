import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/appointment_model.dart';
import '../models/medical_record_model.dart';
import '../models/pet_model.dart';
import '../providers/pet_provider.dart';
import '../services/clinic_business_logic.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_only.dart';
import '../utils/formatters.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/inputs.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';

class MedicalRecordFormScreen extends StatefulWidget {
  const MedicalRecordFormScreen({super.key, required this.petId});

  final int petId;

  @override
  State<MedicalRecordFormScreen> createState() =>
      _MedicalRecordFormScreenState();
}

class _MedicalRecordFormScreenState extends State<MedicalRecordFormScreen> {
  static const List<String> _vaccineOptions = <String>[
    MedicalRecordModel.vaccineDose1,
    MedicalRecordModel.vaccineDose2,
    MedicalRecordModel.vaccineDose3,
    MedicalRecordModel.vaccineBooster,
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _complaint = TextEditingController();
  final TextEditingController _diagnosis = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  String _visitType = AppointmentModel.visitTypeCheckup;
  DateTime _examDate = dateOnly(DateTime.now());
  String _vaccineType = MedicalRecordModel.vaccineNone;
  DateTime? _vaccineDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _complaint.dispose();
    _diagnosis.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _back(int petId) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pets/$petId');
    }
  }

  void _changeVisitType(String value) {
    if (_visitType == value) {
      return;
    }
    setState(() {
      _visitType = value;
      if (value == AppointmentModel.visitTypeVaccination) {
        if (_vaccineType == MedicalRecordModel.vaccineNone) {
          _vaccineType = MedicalRecordModel.vaccineDose1;
        }
        _vaccineDate ??= _examDate;
      } else {
        _vaccineType = MedicalRecordModel.vaccineNone;
        _vaccineDate = null;
      }
    });
  }

  Future<void> _save(PetModel pet) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    final bool isVaccination =
        _visitType == AppointmentModel.visitTypeVaccination;
    final MedicalRecordModel record = MedicalRecordModel(
      petId: pet.id!,
      examDate: _examDate,
      complaint: _complaint.text.trim(),
      diagnosis: _diagnosis.text.trim(),
      notes: _notes.text.trim(),
      vaccineType: isVaccination
          ? _vaccineType
          : MedicalRecordModel.vaccineNone,
      vaccineDate: isVaccination ? _vaccineDate : null,
    );

    try {
      final NextVaccineInfo? next = await context
          .read<PetProvider>()
          .addMedicalRecord(record);
      if (!mounted) {
        return;
      }
      if (next != null) {
        showAppSnackBar(
          context,
          'Catatan disimpan. Vaksin berikutnya: ${next.label} · '
          '${AppDateFormatters.shortDate(next.date)}.',
        );
      } else {
        showAppSnackBar(context, 'Catatan pemeriksaan berhasil disimpan.');
      }
      _back(pet.id!);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      showAppSnackBar(
        context,
        'Catatan pemeriksaan gagal disimpan. Silakan coba lagi.',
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
                        onPressed: () => _back(widget.petId),
                      ),
                      const SizedBox(width: 12),
                      Text('REKAM MEDIS', style: AppTextStyles.eyebrow),
                    ],
                  ),
                  const SizedBox(height: 40),
                  if (provider.isLoading)
                    const LoadingStateView(message: 'Memuat data pasien...')
                  else
                    ErrorStateView(
                      title: 'Data hewan tidak ditemukan',
                      message:
                          'Catatan pemeriksaan tidak dapat dibuat karena data '
                          'hewan belum tersedia.',
                      onRetry: () => provider.loadData(),
                    ),
                ],
              );
            }

            final bool isVaccination =
                _visitType == AppointmentModel.visitTypeVaccination;
            final NextVaccineInfo? preview = isVaccination
                ? ClinicBusinessLogic.nextVaccineAfter(
                    lastVaccineType: _vaccineType,
                    lastDate: _vaccineDate ?? _examDate,
                  )
                : null;
            final DateTime today = dateOnly(DateTime.now());

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    NeumorphicIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      iconSize: 17,
                      tooltip: 'Kembali',
                      onPressed: () => _back(pet.id!),
                    ),
                    const SizedBox(width: 12),
                    Text('REKAM MEDIS', style: AppTextStyles.eyebrow),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Catatan Pemeriksaan', style: AppTextStyles.pageTitle),
                const SizedBox(height: 6),
                Text(
                  'Catat hasil pemeriksaan ${pet.petName}.',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 18),
                NeumorphicCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.sageTint,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.pets_rounded,
                          size: 22,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              pet.petName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.cardTitle.copyWith(
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${pet.petType} · ${pet.ownerName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.small,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      NeumorphicCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            AppDateField(
                              label: 'Tanggal pemeriksaan',
                              required: true,
                              value: _examDate,
                              hint: 'DD / MM / YYYY',
                              helperText: 'Tanggal pemeriksaan tidak boleh melebihi hari ini.',
                              firstDate: DateTime(1990),
                              lastDate: today,
                              initialDate: today,
                              pickerHelpText: 'Pilih tanggal pemeriksaan',
                              onChanged: (DateTime value) {
                                setState(() => _examDate = value);
                              },
                              validator: (DateTime? value) {
                                if (value == null) {
                                  return 'Tanggal pemeriksaan wajib diisi.';
                                }
                                if (value.isAfter(today)) {
                                  return 'Tanggal pemeriksaan tidak boleh '
                                      'melebihi hari ini.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            const AppFieldLabel(
                              text: 'Jenis kunjungan',
                              required: true,
                            ),
                            const SizedBox(height: 8),
                            AppSegmentedControl(
                              options: AppointmentModel.visitTypes,
                              selected: _visitType,
                              onChanged: (String value) =>
                                  _changeVisitType(value),
                            ),
                            if (isVaccination) ...<Widget>[
                              const SizedBox(height: 18),
                              const Divider(),
                              const SizedBox(height: 16),
                              const AppFieldLabel(
                                text: 'Jenis vaksin',
                                required: true,
                              ),
                              const SizedBox(height: 6),
                              ..._vaccineOptions.map(
                                (String code) => AppRadioOption(
                                  label: ClinicBusinessLogic.vaccineTypeLabel(
                                    code,
                                  ),
                                  selected: _vaccineType == code,
                                  onTap: () =>
                                      setState(() => _vaccineType = code),
                                ),
                              ),
                              const SizedBox(height: 12),
                              AppDateField(
                                label: 'Tanggal vaksin diberikan',
                                required: true,
                                value: _vaccineDate,
                                hint: 'DD / MM / YYYY',
                                helperText:
                                    'Masukkan tanggal aktual pemberian vaksin.',
                                firstDate: pet.birthDate.isAfter(today)
                                    ? today
                                    : pet.birthDate,
                                lastDate: today,
                                initialDate: today,
                                pickerHelpText: 'Pilih tanggal vaksin',
                                onChanged: (DateTime value) {
                                  setState(() => _vaccineDate = value);
                                },
                                validator: (DateTime? value) {
                                  if (!isVaccination) {
                                    return null;
                                  }
                                  if (value == null) {
                                    return 'Tanggal vaksin wajib diisi.';
                                  }
                                  if (value.isAfter(today)) {
                                    return 'Tanggal vaksin tidak boleh '
                                        'melebihi hari ini.';
                                  }
                                  return null;
                                },
                              ),
                              if (preview != null) ...<Widget>[
                                const SizedBox(height: 14),
                                NeumorphicInset(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      const Icon(
                                        Icons.notifications_active_outlined,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Jadwal vaksin berikutnya',
                                              style: AppTextStyles.small
                                                  .copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${preview.label} · '
                                              '${AppDateFormatters.shortDate(preview.date)}',
                                              style: AppTextStyles.small
                                                  .copyWith(
                                                    color:
                                                        AppColors.primarySoft,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      NeumorphicCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.sageTint,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.description_outlined,
                                    size: 21,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Hasil pemeriksaan',
                                  style: AppTextStyles.sectionTitle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            AppFormField(
                              controller: _complaint,
                              label: 'Keluhan',
                              hint: 'Tuliskan keluhan hewan',
                              maxLines: 3,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.newline,
                            ),
                            const SizedBox(height: 16),
                            AppFormField(
                              controller: _diagnosis,
                              label: 'Diagnosis',
                              hint: 'Tuliskan diagnosis Dokter',
                              maxLines: 2,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.newline,
                            ),
                            const SizedBox(height: 16),
                            AppFormField(
                              controller: _notes,
                              label: 'Catatan tambahan',
                              hint: 'Tindakan, resep, atau catatan lain',
                              maxLines: 3,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.newline,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                NeumorphicButton(
                  label: 'Simpan catatan',
                  icon: Icons.check_rounded,
                  onPressed: _isSaving ? null : () => _save(pet),
                ),
                const SizedBox(height: 12),
                NeumorphicButton(
                  label: 'Batal',
                  variant: AppButtonVariant.secondary,
                  onPressed: _isSaving ? null : () => _back(pet.id!),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

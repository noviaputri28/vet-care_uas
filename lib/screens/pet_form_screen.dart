import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pet_model.dart';
import '../providers/pet_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_only.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/inputs.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.petId});

  final int? petId;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _ownerName = TextEditingController();
  final TextEditingController _ownerPhone = TextEditingController();
  final TextEditingController _ownerAddress = TextEditingController();
  final TextEditingController _petName = TextEditingController();
  final TextEditingController _customPetType = TextEditingController();

  PetModel? _pet;
  String? _petType;
  DateTime? _birthDate;
  bool _isSaving = false;
  bool _isLoadingPet = false;
  bool _petNotFound = false;

  bool get _isEdit => widget.petId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _isLoadingPet = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadPet());
    }
  }

  @override
  void dispose() {
    _ownerName.dispose();
    _ownerPhone.dispose();
    _ownerAddress.dispose();
    _petName.dispose();
    _customPetType.dispose();
    super.dispose();
  }

  Future<void> _loadPet() async {
    final PetProvider provider = context.read<PetProvider>();
    PetModel? pet = provider.petById(widget.petId!);
    if (pet == null) {
      await provider.loadData();
      if (!mounted) {
        return;
      }
      pet = provider.petById(widget.petId!);
    }
    if (!mounted) {
      return;
    }
    if (pet == null) {
      setState(() {
        _isLoadingPet = false;
        _petNotFound = true;
      });
      return;
    }
    final String petType = pet.petType.trim();
    final bool isOtherType =
        petType.isEmpty ||
        petType == PetModel.otherPetType ||
        !PetModel.petTypes.contains(petType);
    setState(() {
      _pet = pet;
      _ownerName.text = pet!.ownerName;
      _ownerPhone.text = pet.ownerPhone;
      _ownerAddress.text = pet.ownerAddress;
      _petName.text = pet.petName;
      _petType = isOtherType ? PetModel.otherPetType : petType;
      _customPetType.text = isOtherType ? petType : '';
      _birthDate = pet.birthDate;
      _isLoadingPet = false;
      _petNotFound = false;
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pets');
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    final PetProvider provider = context.read<PetProvider>();
    final String? selectedType = _petType;
    final String petType = selectedType == PetModel.otherPetType
        ? _customPetType.text.trim()
        : selectedType ?? '';
    final PetModel pet = PetModel(
      id: _pet?.id,
      ownerName: _ownerName.text.trim(),
      ownerPhone: _ownerPhone.text.trim(),
      ownerAddress: _ownerAddress.text.trim(),
      petName: _petName.text.trim(),
      petType: petType,
      birthDate: _birthDate!,
      createdAt: _pet?.createdAt,
    );
    try {
      await provider.savePet(pet);
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit
            ? 'Data pasien berhasil diperbarui.'
            : 'Pasien berhasil disimpan.',
      );
      _back();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      showAppSnackBar(
        context,
        'Data pasien gagal disimpan. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoadingPet
            ? const LoadingStateView(message: 'Memuat data pasien...')
            : _petNotFound
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorStateView(
                  title: 'Pasien tidak ditemukan',
                  message: 'Data hewan yang ingin diubah tidak tersedia.',
                  onRetry: _back,
                ),
              )
            : ListView(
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
                      Text(
                        _isEdit ? 'EDIT PASIEN' : 'REGISTRASI PASIEN',
                        style: AppTextStyles.eyebrow,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isEdit ? 'Edit Pasien' : 'Tambah Pasien',
                    style: AppTextStyles.pageTitle,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lengkapi data pemilik dan hewan peliharaan.',
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: <Widget>[
                        NeumorphicCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _SectionHeader(
                                icon: Icons.person_outline_rounded,
                                title: 'Data pemilik',
                              ),
                              const SizedBox(height: 18),
                              AppFormField(
                                controller: _ownerName,
                                label: 'Nama pemilik',
                                hint: 'Contoh: Nadia Putri',
                                required: true,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Nama pemilik wajib diisi.';
                                  }
                                  if (value.trim().length < 2) {
                                    return 'Nama pemilik terlalu singkat.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AppFormField(
                                controller: _ownerPhone,
                                label: 'Nomor telepon',
                                hint: 'Contoh: 081234567810',
                                required: true,
                                helperText: 'Masukkan minimal 10 digit angka.',
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (String? value) {
                                  final String phone = (value ?? '').trim();
                                  if (phone.isEmpty) {
                                    return 'Nomor telepon wajib diisi.';
                                  }
                                  if (!RegExp(r'^\d{10,}$').hasMatch(phone)) {
                                    return 'Nomor telepon minimal 10 '
                                        'digit angka.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AppFormField(
                                controller: _ownerAddress,
                                label: 'Alamat',
                                hint: 'Jalan, nomor, dan kota',
                                maxLines: 3,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.next,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        NeumorphicCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _SectionHeader(
                                icon: Icons.pets_rounded,
                                title: 'Data hewan',
                              ),
                              const SizedBox(height: 18),
                              AppFormField(
                                controller: _petName,
                                label: 'Nama hewan',
                                hint: 'Contoh: Milo',
                                required: true,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Nama hewan wajib diisi.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AppDropdownField<String>(
                                label: 'Jenis hewan',
                                required: true,
                                value: _petType,
                                hint: 'Pilih jenis hewan',
                                items: PetModel.petTypes,
                                itemLabel: (String item) => item,
                                onChanged: (String? value) {
                                  setState(() => _petType = value);
                                },
                                validator: (String? value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Jenis hewan wajib dipilih.';
                                  }
                                  return null;
                                },
                              ),
                              if (_petType ==
                                  PetModel.otherPetType) ...<Widget>[
                                const SizedBox(height: 16),
                                AppFormField(
                                  controller: _customPetType,
                                  label: 'Jenis hewan lainnya',
                                  hint: 'Contoh: Hamster, Iguana, Kura-kura',
                                  required: true,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: <TextInputFormatter>[
                                    LengthLimitingTextInputFormatter(30),
                                  ],
                                  validator: (String? value) {
                                    if (_petType != PetModel.otherPetType) {
                                      return null;
                                    }
                                    final String type = (value ?? '').trim();
                                    if (type.isEmpty) {
                                      return 'Jenis hewan wajib diisi.';
                                    }
                                    if (type.length < 2) {
                                      return 'Jenis hewan terlalu singkat.';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                              const SizedBox(height: 16),
                              AppDateField(
                                label: 'Tanggal lahir',
                                required: true,
                                value: _birthDate,
                                hint: 'DD / MM / YYYY',
                                helperText: 'Tanggal lahir tidak boleh melebihi hari ini.',
                                firstDate: DateTime(1990),
                                lastDate: dateOnly(DateTime.now()),
                                initialDate: DateTime(2022),
                                pickerHelpText: 'Pilih tanggal lahir',
                                onChanged: (DateTime value) {
                                  setState(() => _birthDate = value);
                                },
                                validator: (DateTime? value) {
                                  if (value == null) {
                                    return 'Tanggal lahir wajib diisi.';
                                  }
                                  if (value.isAfter(dateOnly(DateTime.now()))) {
                                    return 'Tanggal lahir tidak boleh '
                                        'melebihi hari ini.';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  NeumorphicButton(
                    label: 'Simpan data',
                    icon: Icons.check_rounded,
                    onPressed: _isSaving ? null : _save,
                  ),
                  const SizedBox(height: 12),
                  NeumorphicButton(
                    label: 'Batal',
                    variant: AppButtonVariant.secondary,
                    onPressed: _isSaving ? null : _back,
                  ),
                ],
              ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.sageTint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 21, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Text(title, style: AppTextStyles.sectionTitle.copyWith(fontSize: 16)),
      ],
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/appointment_model.dart';
import '../models/pet_model.dart';
import '../providers/appointment_provider.dart';
import '../providers/pet_provider.dart';
import '../services/clinic_business_logic.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_only.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/inputs.dart';
import '../widgets/month_calendar.dart';
import '../widgets/neumorphic.dart';
import '../widgets/slot_time_grid.dart';
import '../widgets/state_views.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, this.appointmentId});

  final int? appointmentId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final TextEditingController _complaint = TextEditingController();

  DateTime _selectedDate = dateOnly(DateTime.now());
  int? _selectedPetId;
  String? _selectedSlot;
  String _visitType = AppointmentModel.visitTypeCheckup;
  Set<String> _bookedSlots = <String>{};
  AppointmentModel? _editing;

  late bool _isLoadingEdit = widget.appointmentId != null;
  bool _editNotFound = false;
  bool _isLoadingSlots = true;
  String? _slotError;
  bool _showPetError = false;
  bool _showSlotError = false;
  bool _isSubmitting = false;
  int _slotRequestToken = 0;

  bool get _isEditing => widget.appointmentId != null;

  List<String> get _slots => ClinicBusinessLogic.generateTimeSlots();

  DateTime get _today => dateOnly(DateTime.now());

  DateTime get _firstSelectableDate {
    final DateTime? editDate = _editing != null
        ? dateOnly(_editing!.date)
        : null;
    if (editDate != null && editDate.isBefore(_today)) {
      return editDate;
    }
    return _today;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _complaint.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final PetProvider petProvider = context.read<PetProvider>();
    if (!petProvider.hasData && !petProvider.isLoading) {
      await petProvider.loadData();
    }
    if (!mounted) {
      return;
    }
    if (_isEditing) {
      final AppointmentModel? editing = await context
          .read<AppointmentProvider>()
          .getAppointmentById(widget.appointmentId!);
      if (!mounted) {
        return;
      }
      if (editing == null) {
        setState(() {
          _isLoadingEdit = false;
          _editNotFound = true;
        });
        return;
      }
      setState(() {
        _editing = editing;
        _selectedPetId = editing.petId;
        _selectedDate = dateOnly(editing.date);
        _selectedSlot = editing.slotTime;
        _visitType = editing.visitType;
        _complaint.text = editing.complaint;
        _isLoadingEdit = false;
      });
    }
    await _loadBookedSlots();
  }

  Future<void> _loadBookedSlots() async {
    final int token = ++_slotRequestToken;
    setState(() {
      _isLoadingSlots = true;
      _slotError = null;
    });
    try {
      final Set<String> booked = await context
          .read<AppointmentProvider>()
          .fetchBookedSlots(
            _selectedDate,
            excludeAppointmentId: widget.appointmentId,
          );
      if (!mounted || token != _slotRequestToken) {
        return;
      }
      setState(() {
        _bookedSlots = booked;
        _isLoadingSlots = false;
      });
    } catch (_) {
      if (!mounted || token != _slotRequestToken) {
        return;
      }
      setState(() {
        _isLoadingSlots = false;
        _slotError = 'Ketersediaan slot gagal dimuat. Silakan coba lagi.';
      });
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _changeDate(DateTime date) {
    final DateTime value = dateOnly(date);
    if (value == _selectedDate) {
      return;
    }
    setState(() {
      _selectedDate = value;
      _selectedSlot = null;
      _showSlotError = false;
    });
    _loadBookedSlots();
  }

  Future<void> _pickPet() async {
    final PetProvider provider = context.read<PetProvider>();
    final List<PetModel> pets = provider.pets;
    if (pets.isEmpty) {
      return;
    }
    final int? petId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      builder: (BuildContext sheetContext) {
        return _PatientPickerSheet(pets: pets, selectedPetId: _selectedPetId);
      },
    );
    if (petId == null || !mounted) {
      return;
    }
    setState(() {
      _selectedPetId = petId;
      _showPetError = false;
    });
  }

  Future<void> _submit(PetProvider petProvider) async {
    final bool petMissing = _selectedPetId == null;
    final bool slotMissing = _selectedSlot == null;
    if (petMissing || slotMissing) {
      setState(() {
        _showPetError = petMissing;
        _showSlotError = slotMissing;
      });
      return;
    }

    final PetModel? pet = petProvider.petById(_selectedPetId!);
    final String petName = pet?.petName ?? 'Hewan';
    final AppointmentModel appointment = AppointmentModel(
      id: _editing?.id,
      petId: _selectedPetId!,
      date: _selectedDate,
      slotTime: _selectedSlot!,
      visitType: _visitType,
      complaint: _complaint.text.trim(),
      status: _editing?.status ?? AppointmentModel.statusScheduled,
      createdAt: _editing?.createdAt,
    );

    setState(() => _isSubmitting = true);
    try {
      final AppointmentProvider provider = context.read<AppointmentProvider>();
      if (_editing != null) {
        await provider.rescheduleAppointment(appointment);
      } else {
        await provider.createAppointment(appointment);
      }
      if (!mounted) {
        return;
      }
      if (_editing != null) {
        showAppSnackBar(context, 'Jadwal $petName berhasil diperbarui.');
        _back();
      } else {
        showAppSnackBar(context, 'Janji temu $petName berhasil dibuat.');
        setState(() {
          _selectedSlot = null;
          _visitType = AppointmentModel.visitTypeCheckup;
          _complaint.clear();
          _showSlotError = false;
          _isSubmitting = false;
        });
        await _loadBookedSlots();
        if (!mounted) {
          return;
        }
        context.go('/');
      }
    } on SlotAlreadyBookedException {
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedSlot = null;
        _showSlotError = true;
        _isSubmitting = false;
      });
      await _loadBookedSlots();
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        'Slot tersebut sudah dipesan pasien lain. Pilih slot lain.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      showAppSnackBar(
        context,
        'Janji temu gagal disimpan. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (_isEditing) ...<Widget>[
              NeumorphicIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                iconSize: 17,
                tooltip: 'Kembali',
                onPressed: _back,
              ),
              const SizedBox(width: 12),
            ],
            Text(
              _isEditing ? 'UBAH JADWAL' : 'JADWAL KUNJUNGAN',
              style: AppTextStyles.eyebrow,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          _isEditing ? 'Ubah Jadwal' : 'Booking Janji Temu',
          style: AppTextStyles.pageTitle,
        ),
        const SizedBox(height: 6),
        Text(
          _isEditing
              ? 'Pilih tanggal dan slot waktu baru untuk kunjungan.'
              : 'Pilih pasien, tanggal, dan slot waktu kunjungan.',
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  List<Widget> _buildForm(PetProvider petProvider) {
    final PetModel? selectedPet = _selectedPetId == null
        ? null
        : petProvider.petById(_selectedPetId!);
    final List<String> slots = _slots;
    final int available = (slots.length - _bookedSlots.length).clamp(
      0,
      slots.length,
    );

    return <Widget>[
      NeumorphicCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AppFieldLabel(text: 'Pilih pasien hewan', required: true),
            const SizedBox(height: 8),
            NeumorphicInset(
              onTap: _pickPet,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.sageTint,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.pets_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: selectedPet == null
                        ? Text('Pilih pasien hewan', style: AppTextStyles.hint)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                selectedPet.petName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.input.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '${selectedPet.petType} · '
                                '${selectedPet.ownerName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.small,
                              ),
                            ],
                          ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            if (_showPetError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 2),
                child: Text(
                  'Pasien hewan wajib dipilih.',
                  style: AppTextStyles.error,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      NeumorphicCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AppFieldLabel(text: 'Tanggal kunjungan', required: true),
            const SizedBox(height: 14),
            MonthCalendar(
              selectedDate: _selectedDate,
              onDateChanged: _changeDate,
              firstDate: _firstSelectableDate,
              lastDate: _today.add(const Duration(days: 365)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: <Widget>[
          Text('Pilih slot waktu', style: AppTextStyles.sectionTitle),
          const Spacer(),
          Text(
            '$available tersedia',
            style: AppTextStyles.small.copyWith(
              color: AppColors.primarySoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (_isLoadingSlots)
        const LoadingStateView(
          compact: true,
          message: 'Memuat ketersediaan slot...',
        )
      else if (_slotError != null)
        ErrorStateView(message: _slotError!, onRetry: _loadBookedSlots)
      else ...<Widget>[
        SlotTimeGrid(
          slots: slots,
          bookedSlots: _bookedSlots,
          selectedSlot: _selectedSlot,
          onSlotSelected: (String slot) {
            setState(() {
              _selectedSlot = slot;
              _showSlotError = false;
            });
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: const <Widget>[
            _SlotLegendItem(
              label: 'Tersedia',
              color: AppColors.card,
              outlined: true,
            ),
            _SlotLegendItem(label: 'Dipilih', color: AppColors.primary),
            _SlotLegendItem(label: 'Terisi', color: Color(0xFFD9E3DB)),
          ],
        ),
      ],
      if (_showSlotError)
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 2),
          child: Text('Slot waktu wajib dipilih.', style: AppTextStyles.error),
        ),
      const SizedBox(height: 20),
      NeumorphicCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AppFieldLabel(text: 'Jenis kunjungan', required: true),
            const SizedBox(height: 8),
            AppSegmentedControl(
              options: AppointmentModel.visitTypes,
              selected: _visitType,
              onChanged: (String value) => setState(() => _visitType = value),
            ),
            const SizedBox(height: 18),
            AppFormField(
              controller: _complaint,
              label: 'Keluhan / catatan',
              hint: 'Contoh: pemeriksaan rutin',
              helperText: 'Opsional. Ringkasan alasan kunjungan.',
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      NeumorphicButton(
        label: _isEditing ? 'Simpan perubahan' : 'Buat janji temu',
        icon: Icons.event_available_rounded,
        onPressed: _isSubmitting ? null : () => _submit(petProvider),
      ),
      const SizedBox(height: 12),
      NeumorphicButton(
        label: 'Batal',
        variant: AppButtonVariant.secondary,
        onPressed: _isSubmitting ? null : _back,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final PetProvider petProvider = context.watch<PetProvider>();
    return Scaffold(
      body: SafeArea(
        bottom: !_isEditing,
        child: ListView(
          padding: EdgeInsets.fromLTRB(24, 18, 24, _isEditing ? 36 : 130),
          children: <Widget>[
            _buildHeader(),
            const SizedBox(height: 22),
            if (_isLoadingEdit)
              const LoadingStateView(message: 'Memuat jadwal janji temu...')
            else if (_editNotFound)
              ErrorStateView(
                title: 'Janji temu tidak ditemukan',
                message:
                    'Jadwal yang ingin diubah tidak tersedia atau sudah '
                    'dihapus.',
                onRetry: _back,
              )
            else if (petProvider.isLoading && !petProvider.hasData)
              const LoadingStateView(message: 'Memuat data pasien...')
            else if (petProvider.pets.isEmpty)
              EmptyStateView(
                title: 'Belum ada pasien',
                message:
                    'Tambahkan data hewan dan pemilik terlebih dahulu sebelum '
                    'membuat janji temu.',
                icon: Icons.pets_rounded,
                actionLabel: 'Tambah pasien',
                onAction: () => context.push('/pets/form'),
              )
            else
              ..._buildForm(petProvider),
          ],
        ),
      ),
    );
  }
}

class _PatientPickerSheet extends StatefulWidget {
  const _PatientPickerSheet({required this.pets, required this.selectedPetId});

  final List<PetModel> pets;
  final int? selectedPetId;

  @override
  State<_PatientPickerSheet> createState() => _PatientPickerSheetState();
}

class _PatientPickerSheetState extends State<_PatientPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PetModel> get _filteredPets {
    final String query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.pets;
    }
    return widget.pets
        .where(
          (PetModel pet) =>
              pet.petName.toLowerCase().contains(query) ||
              pet.ownerName.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<PetModel> pets = _filteredPets;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'Pilih pasien hewan',
                      style: AppTextStyles.sectionTitle,
                    ),
                    const Spacer(),
                    NeumorphicIconButton(
                      icon: Icons.close_rounded,
                      size: 36,
                      iconSize: 18,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Hanya hewan terdaftar yang dapat dijadwalkan.',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 12),
                AppSearchField(
                  controller: _searchController,
                  hint: 'Cari nama hewan atau pemilik',
                  onChanged: (String value) {
                    setState(() => _query = value);
                  },
                ),
                const SizedBox(height: 12),
                if (pets.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: Center(
                      child: Column(
                        children: <Widget>[
                          const Icon(
                            Icons.search_off_rounded,
                            size: 34,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pasien tidak ditemukan',
                            style: AppTextStyles.cardTitle,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Coba cari dengan nama hewan atau pemilik lain.',
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: pets.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (BuildContext context, int index) {
                        final PetModel pet = pets[index];
                        final bool selected = pet.id == widget.selectedPetId;
                        return NeumorphicCard(
                          padding: const EdgeInsets.all(12),
                          onTap: () => Navigator.of(context).pop(pet.id),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.sageTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.pets_rounded,
                                  size: 20,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.primarySoft,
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
                                      style: AppTextStyles.cardTitle,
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
                              const SizedBox(width: 8),
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.chevron_right_rounded,
                                size: selected ? 22 : 20,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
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
      ),
    );
  }
}

class _SlotLegendItem extends StatelessWidget {
  const _SlotLegendItem({
    required this.label,
    required this.color,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: outlined ? Border.all(color: AppColors.insetBorder) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTextStyles.small),
      ],
    );
  }
}

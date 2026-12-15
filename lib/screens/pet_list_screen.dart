import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pet_model.dart';
import '../providers/appointment_provider.dart';
import '../providers/pet_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/inputs.dart';
import '../widgets/neumorphic.dart';
import '../widgets/pet_card.dart';
import '../widgets/state_views.dart';

class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final bool keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final double fabBottomPadding = bottomInset > 34 ? bottomInset - 18 : 16;
    return Scaffold(
      floatingActionButton: keyboardVisible
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: fabBottomPadding),
              child: NeumorphicIconButton(
                icon: Icons.add_rounded,
                filled: true,
                size: 56,
                iconSize: 26,
                tooltip: 'Tambah pasien',
                onPressed: () => context.push('/pets/form'),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        bottom: false,
        child: Consumer<PetProvider>(
          builder: (BuildContext context, PetProvider provider, Widget? child) {
            final List<PetModel> filtered = provider.filteredPets;
            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.card,
              onRefresh: () => provider.loadData(showLoading: false),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(24, 18, 24, bottomInset + 78),
                children: <Widget>[
                  Text('DIREKTORI KLINIK', style: AppTextStyles.eyebrow),
                  const SizedBox(height: 8),
                  Text('Data Pasien', style: AppTextStyles.pageTitle),
                  const SizedBox(height: 6),
                  Text(
                    'Cari hewan dan kelola data pemilik.',
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 20),
                  AppSearchField(
                    controller: _searchController,
                    hint: 'Cari nama hewan atau pemilik',
                    onChanged: provider.setSearchQuery,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: PetModel.petTypes.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (BuildContext context, int index) {
                        final String label = index == 0
                            ? 'Semua'
                            : PetModel.petTypes[index - 1];
                        return _TypeFilterChip(
                          label: label,
                          selected: provider.typeFilter == label,
                          onTap: () => provider.setTypeFilter(label),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'PASIEN TERDAFTAR · ${filtered.length}',
                    style: AppTextStyles.eyebrow,
                  ),
                  const SizedBox(height: 12),
                  if (provider.isLoading && !provider.hasData)
                    const LoadingStateView(message: 'Memuat data pasien...')
                  else if (provider.error != null)
                    ErrorStateView(
                      message: provider.error!,
                      onRetry: () => provider.loadData(),
                    )
                  else if (filtered.isEmpty)
                    provider.pets.isEmpty
                        ? EmptyStateView(
                            title: 'Belum ada data pasien',
                            message:
                                'Tambahkan hewan dan informasi pemilik untuk '
                                'membuat daftar pasien.',
                            actionLabel: 'Tambah pasien',
                            onAction: () => context.push('/pets/form'),
                          )
                        : const EmptyStateView(
                            title: 'Pasien tidak ditemukan',
                            message:
                                'Coba kata kunci atau filter jenis hewan lain.',
                            icon: Icons.search_off_rounded,
                          )
                  else
                    ...filtered.map(
                      (PetModel pet) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: PetCard(
                          pet: pet,
                          nextVaccine: provider.nextVaccineForPet(pet),
                          onTap: () => context.push('/pets/${pet.id}'),
                          onEdit: () => context.push('/pets/form?id=${pet.id}'),
                          onDelete: () => _deletePet(pet),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TypeFilterChip extends StatelessWidget {
  const _TypeFilterChip({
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
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    offset: const Offset(0, 5),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                ]
              : neumorphicShadows(depth: 3, blur: 6),
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            fontSize: 12.5,
            color: selected ? AppColors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

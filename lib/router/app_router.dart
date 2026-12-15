import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/booking_screen.dart';
import '../screens/home_screen.dart';
import '../screens/medical_record_form_screen.dart';
import '../screens/pet_detail_screen.dart';
import '../screens/pet_form_screen.dart';
import '../screens/pet_list_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/floating_pill_nav.dart';
import '../widgets/neumorphic.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Kerangka navigasi utama: tiga tab dengan navigasi kapsul melayang.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final bool keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: keyboardVisible
          ? null
          : FloatingPillNav(navigationShell: navigationShell),
    );
  }
}

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            return AppShell(navigationShell: navigationShell);
          },
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              name: 'home',
              builder: (BuildContext context, GoRouterState state) =>
                  const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/booking',
              name: 'booking',
              builder: (BuildContext context, GoRouterState state) =>
                  const BookingScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/pets',
              name: 'pets',
              builder: (BuildContext context, GoRouterState state) =>
                  const PetListScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/appointments/book',
      name: 'appointment-book',
      builder: (BuildContext context, GoRouterState state) {
        final int? appointmentId = int.tryParse(
          state.uri.queryParameters['appointmentId'] ?? '',
        );
        return BookingScreen(appointmentId: appointmentId);
      },
    ),
    GoRoute(
      path: '/pets/form',
      name: 'pet-form',
      builder: (BuildContext context, GoRouterState state) {
        final int? petId = int.tryParse(state.uri.queryParameters['id'] ?? '');
        return PetFormScreen(petId: petId);
      },
    ),
    GoRoute(
      path: '/pets/:id/records/new',
      name: 'medical-record-new',
      builder: (BuildContext context, GoRouterState state) {
        return MedicalRecordFormScreen(
          petId: int.parse(state.pathParameters['id']!),
        );
      },
    ),
    GoRoute(
      path: '/pets/:id',
      name: 'pet-detail',
      builder: (BuildContext context, GoRouterState state) {
        return PetDetailScreen(petId: int.parse(state.pathParameters['id']!));
      },
    ),
  ],
  errorBuilder: (BuildContext context, GoRouterState state) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wrong_location_outlined,
                    size: 30,
                    color: AppColors.terracottaDark,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Halaman tidak ditemukan',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 6),
                Text(
                  'Tautan yang dibuka tidak tersedia di VetCare.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 18),
                NeumorphicButton(
                  label: 'Kembali ke beranda',
                  expanded: false,
                  compact: true,
                  height: 44,
                  onPressed: () => context.go('/'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
);

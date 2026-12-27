import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/user_preferences_service.dart';
import 'calendar/calendar_screen.dart';
import 'home/home_screen.dart';
import 'hub/series_hub_screen.dart';
import 'profile/profile_screen.dart';
import 'race/race_screen.dart';
import 'standings/driver_detail_screen.dart';
import 'standings/standings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void _openDriverDetail(Map<String, dynamic> entry) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DriverDetailScreen(entry: entry)),
    );
  }

  List<Widget> get _pages => [
        HomeScreen(
          onOpenRace: () => setState(() => _currentIndex = 2),
          onOpenStandings: () => setState(() => _currentIndex = 3),
          onOpenProfile: _openProfile,
        ),
        CalendarScreen(
          onOpenRace: () => setState(() => _currentIndex = 2),
          onOpenProfile: _openProfile,
        ),
        RaceScreen(
          onOpenCalendar: () => setState(() => _currentIndex = 1),
          onOpenStandings: () => setState(() => _currentIndex = 3),
          onOpenProfile: _openProfile,
        ),
        StandingsScreen(
          onOpenProfile: _openProfile,
          onOpenDetail: _openDriverDetail,
        ),
        SeriesHubScreen(
          onOpenCalendar: () => setState(() => _currentIndex = 1),
          onOpenRace: () => setState(() => _currentIndex = 2),
          onOpenStandings: () => setState(() => _currentIndex = 3),
          onOpenProfile: _openProfile,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return Scaffold(
          backgroundColor: palette.background,
          body: IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: palette.surfaceLow,
              border: Border(
                top: BorderSide(color: palette.border, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: SizedBox(
                    height: 64,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavItem(
                              icon: Icons.home_outlined,
                              activeIcon: Icons.home_rounded,
                              label: strings.navHome,
                              isActive: _currentIndex == 0,
                              onTap: () => setState(() => _currentIndex = 0),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.calendar_month_outlined,
                              activeIcon: Icons.calendar_month_rounded,
                              label: strings.navCalendar,
                              isActive: _currentIndex == 1,
                              onTap: () => setState(() => _currentIndex = 1),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.sports_score_outlined,
                              activeIcon: Icons.sports_score_rounded,
                              label: strings.navRace,
                              isActive: _currentIndex == 2,
                              onTap: () => setState(() => _currentIndex = 2),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.leaderboard_outlined,
                              activeIcon: Icons.leaderboard_rounded,
                              label: strings.navStandings,
                              isActive: _currentIndex == 3,
                              onTap: () => setState(() => _currentIndex = 3),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.grid_view_outlined,
                              activeIcon: Icons.grid_view_rounded,
                              label: strings.navHub,
                              isActive: _currentIndex == 4,
                              onTap: () => setState(() => _currentIndex = 4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 2,
            width: isActive ? 24 : 0,
            margin: const EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              color: isActive ? AppColors.f1Red : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Icon(
            isActive ? activeIcon : icon,
            color: isActive ? AppColors.f1Red : palette.textSecondary,
            size: 22,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm(
              color: isActive ? palette.textPrimary : palette.textSecondary,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

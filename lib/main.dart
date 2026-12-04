// lib/main.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'config/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/prayer_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/world_clock_screen.dart';
import 'services/notification_service.dart';
import 'widgets/weather_background.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  NotificationService.configureLocalTimeZone();
  await NotificationService().init();

  // Transparent status bar so the sky gradient reaches the top edge
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF1E2A3A),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: AppTheme.sheetBg,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: AppTheme.accentGold, size: 48),
              const SizedBox(height: 12),
              Text(
                kDebugMode
                    ? 'Render Error:\n${details.exceptionAsString()}'
                    : 'Something went wrong while rendering this screen. Please restart or refresh.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prayer & Weather',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainNavigation(),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  bool _isTapAnimating = false;
  late final PageController _pageController =
      PageController(initialPage: _selectedIndex);

  final List<Widget> _screens = const [
    HomeScreen(),
    PrayerScreen(),
    QiblaScreen(),
    WorldClockScreen(),
  ];

  static const List<_NavItem> _navItems = [
    _NavItem(
      label: 'Weather',
      icon: Icons.wb_sunny_outlined,
      activeIcon: Icons.wb_sunny,
    ),
    _NavItem(
      label: 'Prayer',
      icon: Icons.mosque_outlined,
      activeIcon: Icons.mosque,
    ),
    _NavItem(
      label: 'Qibla',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore,
    ),
    _NavItem(
      label: 'World Clock',
      icon: Icons.public_outlined,
      activeIcon: Icons.public,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _selectedIndex = index);
    if (!_isTapAnimating) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _onTabTapped(int index) async {
    final currentPage = (_pageController.hasClients &&
            _pageController.position.haveDimensions)
        ? (_pageController.page ?? _selectedIndex.toDouble())
        : _selectedIndex.toDouble();
    if ((currentPage - index).abs() < 0.01) return;

    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
    _isTapAnimating = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } finally {
      if (mounted) {
        _isTapAnimating = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // One shared weather gradient behind every tab
    return WeatherBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: PageView(
          controller: _pageController,
          allowImplicitScrolling: true,
          onPageChanged: _onPageChanged,
          children: _screens,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Color(0x29000000),
            border: Border(
              top: BorderSide(color: AppTheme.cardBorder, width: 1),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: ListenableBuilder(
                listenable: _pageController,
                builder: (context, _) {
                  final double page = (_pageController.hasClients &&
                          _pageController.position.haveDimensions)
                      ? (_pageController.page ?? _selectedIndex.toDouble())
                      : _selectedIndex.toDouble();

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final double slotWidth =
                          constraints.maxWidth / _navItems.length;

                      return Stack(
                        children: [
                          Positioned(
                            left: page * slotWidth + 8,
                            width: slotWidth - 16,
                            top: 6,
                            bottom: 6,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppTheme.pillActive,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(_navItems.length, (i) {
                              final item = _navItems[i];
                              final double t =
                                  (1.0 - (page - i).abs()).clamp(0.0, 1.0);
                              final Color color = Color.lerp(
                                AppTheme.textMuted,
                                AppTheme.textPrimary,
                                t,
                              )!;

                              return Expanded(
                                child: InkWell(
                                  onTap: () => _onTabTapped(i),
                                  borderRadius: BorderRadius.circular(16),
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        t > 0.5 ? item.activeIcon : item.icon,
                                        color: color,
                                        size: 22,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 11,
                                          fontWeight: t > 0.5
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

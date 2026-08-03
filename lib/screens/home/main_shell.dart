import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/app_theme.dart';
import 'dashboard_screen.dart';
import '../vehicles/vehicles_screen.dart';
import '../vehicles/market_screen.dart';
import '../garage/garage_screen.dart';
import '../profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  late final GameProvider _gameProvider;

  final _screens = const [
    DashboardScreen(),
    MarketScreen(),
    VehiclesScreen(),
    GarageScreen(),
    ProfileScreen(),
  ];

  final _icons = const [
    Icons.dashboard_rounded,
    Icons.storefront_rounded,
    Icons.directions_car_filled_rounded,
    Icons.warehouse_rounded,
    Icons.person_rounded,
  ];

  final _labels = const ["Panel", "Pazar", "Araçlarım", "Galeri", "Profil"];

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _gameProvider = GameProvider(auth.api);
    _gameProvider.fetchMyVehicles();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameProvider>.value(
      value: _gameProvider,
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        body: IndexedStack(index: _index, children: _screens),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            border: const Border(top: BorderSide(color: AppColors.divider, width: 1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 62,
              child: Row(
                children: List.generate(_screens.length, (i) {
                  final selected = i == _index;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _index = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withOpacity(0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _icons[i],
                              color: selected ? AppColors.primaryLight : AppColors.textMuted,
                              size: 22,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _labels[i],
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? AppColors.primaryLight : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

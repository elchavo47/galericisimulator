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

class MainShell extends StatefulWidget { const MainShell({super.key}); @override State<MainShell> createState() => _MainShellState(); }
class _MainShellState extends State<MainShell> {
  int _index = 0;
  late final GameProvider _gameProvider;
  final _screens = const [DashboardScreen(), MarketScreen(), VehiclesScreen(), GarageScreen(), ProfileScreen()];
  final _items = const [(Icons.home_rounded, 'Ana Sayfa'), (Icons.storefront_rounded, 'Pazar'), (Icons.directions_car_filled_rounded, 'Garaj'), (Icons.handshake_rounded, 'Teklifler'), (Icons.person_rounded, 'Profil')];
  @override void initState() { super.initState(); final auth = context.read<AuthProvider>(); _gameProvider = GameProvider(auth.api)..fetchMyVehicles(); auth.refreshProfile(force: true, silent: true); }
  void _select(int i) { setState(() => _index = i); context.read<AuthProvider>().refreshProfile(); if (i == 0 || i == 2) _gameProvider.fetchMyVehicles(); }
  @override Widget build(BuildContext context) => ChangeNotifierProvider<GameProvider>.value(value: _gameProvider, child: Scaffold(backgroundColor: AppColors.bgDark, body: IndexedStack(index: _index, children: _screens), bottomNavigationBar: Container(decoration: BoxDecoration(color: AppColors.bgCard, border: const Border(top: BorderSide(color: AppColors.divider)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.35), blurRadius: 22, offset: const Offset(0, -8))]), child: SafeArea(top: false, child: SizedBox(height: 72, child: Row(children: List.generate(_items.length, (i) { final selected = i == _index; return Expanded(child: InkWell(onTap: () => _select(i), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [AnimatedContainer(duration: const Duration(milliseconds: 220), padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7), decoration: BoxDecoration(color: selected ? AppColors.primary.withOpacity(.16) : Colors.transparent, borderRadius: BorderRadius.circular(15)), child: Icon(_items[i].$1, color: selected ? AppColors.primaryLight : AppColors.textMuted, size: 24)), const SizedBox(height: 3), Text(_items[i].$2, style: TextStyle(fontSize: 9, fontWeight: selected ? FontWeight.w900 : FontWeight.w600, color: selected ? AppColors.primaryLight : AppColors.textMuted))]))); }))))));
}

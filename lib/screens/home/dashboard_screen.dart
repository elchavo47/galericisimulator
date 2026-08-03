import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final game = context.watch<GameProvider>();
    final user = auth.user;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([auth.refreshProfile(force: true), game.fetchMyVehicles()]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(child: _Header(username: user?.username ?? 'Galerici', refreshing: auth.refreshing)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
              sliver: SliverList.list(children: [
                _HeroCard(
                  balance: user?.balance ?? 0,
                  level: user?.garageLevel ?? 0,
                  reputation: user?.reputationScore ?? 0,
                  vehicleCount: game.myVehicles.length,
                  vehicleLimit: user?.vehicleLimit ?? 3,
                ),
                const SizedBox(height: 16),
                const _MarketTicker(),
                const SizedBox(height: 20),
                const Text('HIZLI OYUN', style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                const SizedBox(height: 10),
                const Row(children: [
                  Expanded(child: _ActionCard(icon: Icons.storefront_rounded, title: 'Oto Pazarı', subtitle: 'Fırsat araçları yakala')),
                  SizedBox(width: 12),
                  Expanded(child: _ActionCard(icon: Icons.handshake_rounded, title: 'Teklifler', subtitle: 'Pazarlığı bitir')),
                ]),
                const SizedBox(height: 12),
                const Row(children: [
                  Expanded(child: _ActionCard(icon: Icons.car_repair_rounded, title: 'Ekspertiz', subtitle: 'Gizli kusuru bul')),
                  SizedBox(width: 12),
                  Expanded(child: _ActionCard(icon: Icons.warehouse_rounded, title: 'Galerim', subtitle: 'Showroomu büyüt')),
                ]),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: _RewardCard(icon: Icons.card_giftcard_rounded, title: 'Günlük Kasa', value: '+50K', button: 'AÇ')),
                  const SizedBox(width: 12),
                  Expanded(child: _RewardCard(icon: Icons.bolt_rounded, title: 'Hızlı Satış', value: '00:51', button: 'HIZLANDIR')),
                ]),
                const SizedBox(height: 20),
                _GarageStrip(count: game.myVehicles.length, totalValue: game.totalPortfolioValue),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String username;
  final bool refreshing;
  const _Header({required this.username, required this.refreshing});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
    child: Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: AppColors.primaryGradient), border: Border.all(color: Colors.white24, width: 2)), child: const Icon(Icons.person_rounded, color: Colors.white)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('OTOPAZAR:SIM', style: TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
        Text(username, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      ])),
      if (refreshing) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
      const SizedBox(width: 10),
      _roundIcon(Icons.notifications_none_rounded),
    ]),
  );
  Widget _roundIcon(IconData icon) => Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.divider)), child: Icon(icon, color: AppColors.textSecondary));
}

class _HeroCard extends StatelessWidget {
  final double balance, reputation;
  final int level, vehicleCount, vehicleLimit;
  const _HeroCard({required this.balance, required this.level, required this.reputation, required this.vehicleCount, required this.vehicleLimit});
  @override
  Widget build(BuildContext context) => Container(
    height: 270,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(colors: [Color(0xFF252C35), Color(0xFF11161C)], begin: Alignment.topLeft, end: Alignment.bottomRight), border: Border.all(color: Colors.white10), boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(.16), blurRadius: 30, offset: const Offset(0, 15))]),
    child: Stack(children: [
      Positioned(right: -45, bottom: -55, child: Icon(Icons.speed_rounded, size: 210, color: AppColors.primary.withOpacity(.08))),
      Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Text('GALERİ KASASI', style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.6)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.primary.withOpacity(.14), borderRadius: BorderRadius.circular(20)), child: Text('LV. ${level + 1}', style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.w900)))]),
        const SizedBox(height: 14),
        Text(balance.toTL(), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.8)),
        const SizedBox(height: 7),
        const Row(children: [Icon(Icons.trending_up_rounded, color: AppColors.success, size: 18), SizedBox(width: 5), Text('Bugün piyasa hareketli', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w700))]),
        const Spacer(),
        Row(children: [Expanded(child: _mini('İTİBAR', '${reputation.toStringAsFixed(0)}/100', Icons.workspace_premium_rounded)), const SizedBox(width: 10), Expanded(child: _mini('PORTFÖY', '$vehicleCount/$vehicleLimit', Icons.directions_car_filled_rounded))]),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: ((level + 1) % 10) / 10, minHeight: 7, backgroundColor: Colors.white10, valueColor: const AlwaysStoppedAnimation(AppColors.primary))),
        const SizedBox(height: 7),
        Text('Showroom seviye ${(level + 2)} için satış yap', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ])),
    ]),
  );
  Widget _mini(String title, String value, IconData icon) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black.withOpacity(.22), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)), child: Row(children: [Icon(icon, color: AppColors.primaryLight, size: 21), const SizedBox(width: 8), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 9, color: AppColors.textMuted, fontWeight: FontWeight.w800)), Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900))]) ]));
}

class _MarketTicker extends StatelessWidget {
  const _MarketTicker();
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13), decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider)), child: const Row(children: [CircleAvatar(radius: 17, backgroundColor: Color(0x22FF7A00), child: Icon(Icons.campaign_rounded, color: AppColors.primary, size: 19)), SizedBox(width: 10), Expanded(child: Text('SUV piyasası bugün %8 yükseldi', style: TextStyle(fontWeight: FontWeight.w700))), Icon(Icons.trending_up_rounded, color: AppColors.success)]));
}

class _ActionCard extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  const _ActionCard({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(height: 122, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.divider)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 39, height: 39, decoration: BoxDecoration(color: AppColors.primary.withOpacity(.13), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primaryLight)), const Spacer(), Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))]));
}

class _RewardCard extends StatelessWidget {
  final IconData icon; final String title, value, button;
  const _RewardCard({required this.icon, required this.title, required this.value, required this.button});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF202731), Color(0xFF141920)]), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.divider)), child: Column(children: [Row(children: [Icon(icon, color: AppColors.gold), const SizedBox(width: 8), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)))]), const SizedBox(height: 15), Row(children: [Text(value, style: const TextStyle(color: AppColors.gold, fontSize: 21, fontWeight: FontWeight.w900)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(9)), child: Text(button, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900)))]) ]));
}

class _GarageStrip extends StatelessWidget {
  final int count; final double totalValue;
  const _GarageStrip({required this.count, required this.totalValue});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.divider)), child: Row(children: [Container(width: 55, height: 55, decoration: BoxDecoration(gradient: const LinearGradient(colors: AppColors.primaryGradient), borderRadius: BorderRadius.circular(17)), child: const Icon(Icons.garage_rounded, size: 30)), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('GALERİ PORTFÖYÜ', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w800)), Text('$count araç • ${totalValue.toCompact()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900))])), const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textMuted)]));
}

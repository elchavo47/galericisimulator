import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  static const avatars = [
    ('dealer_01', Icons.person_rounded), ('dealer_02', Icons.face_rounded),
    ('dealer_03', Icons.business_center_rounded), ('dealer_04', Icons.sports_motorsports_rounded),
    ('dealer_05', Icons.auto_awesome_rounded), ('dealer_06', Icons.workspace_premium_rounded),
  ];
  @override Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>(); final user = auth.user;
    return SafeArea(child: RefreshIndicator(color: AppColors.primary, onRefresh: () => auth.refreshProfile(force: true), child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 120), children: [
      const Text('Galerici Profili', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF242B34), Color(0xFF12171D)]), borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.divider)), child: Column(children: [
        Stack(children: [Container(width: 104, height: 104, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: AppColors.primaryGradient), border: Border.all(color: Colors.white24, width: 3)), child: Icon(_avatarIcon(user?.avatarId), size: 54, color: Colors.white)), Positioned(right: 0, bottom: 2, child: Container(width: 34, height: 34, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primary), child: const Icon(Icons.edit_rounded, size: 17))) ]),
        const SizedBox(height: 12), Text(user?.username ?? 'Galerici', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)), Text(user?.email ?? '-', style: const TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: 18), const Align(alignment: Alignment.centerLeft, child: Text('AVATARINI SEÇ', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.3))),
        const SizedBox(height: 10), Wrap(spacing: 10, runSpacing: 10, children: avatars.map((entry) { final selected = user?.avatarId == entry.$1; return InkWell(onTap: () async { try { await context.read<AuthProvider>().setAvatar(entry.$1); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Avatar sunucuya kaydedilemedi. Profil API adresini kontrol et.'))); } }, child: AnimatedContainer(duration: const Duration(milliseconds: 180), width: 62, height: 62, decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? AppColors.primary : AppColors.bgCardLight, border: Border.all(color: selected ? AppColors.primaryLight : AppColors.divider, width: 2)), child: Icon(entry.$2, color: selected ? Colors.white : AppColors.textSecondary))); }).toList()),
      ])),
      const SizedBox(height: 14), Row(children: [Expanded(child: _Stat('İtibar', '${user?.reputationScore.toStringAsFixed(0) ?? 0}', Icons.workspace_premium_rounded)), const SizedBox(width: 12), Expanded(child: _Stat('Satılan Araç', '${user?.totalSoldVehicles ?? 0}', Icons.sell_rounded))]),
      const SizedBox(height: 14), _Tile(Icons.sync_rounded, 'Canlı veri senkronizasyonu', auth.refreshing ? 'Yenileniyor...' : 'Sunucudaki bakiye ve profil otomatik yenilenir'),
      const SizedBox(height: 10), _Tile(Icons.dns_rounded, 'Sunucu', AppConstants.domain),
      const SizedBox(height: 10), const _Tile(Icons.info_outline_rounded, 'Uygulama', 'OTOPAZAR:SIM v1.1.0'),
      const SizedBox(height: 20), OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: BorderSide(color: AppColors.danger.withOpacity(.5)), padding: const EdgeInsets.symmetric(vertical: 15)), onPressed: () async { await context.read<AuthProvider>().logout(); if (!context.mounted) return; Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); }, icon: const Icon(Icons.logout_rounded), label: const Text('Çıkış Yap', style: TextStyle(fontWeight: FontWeight.w800)))
    ])));
  }
  static IconData _avatarIcon(String? id) => avatars.firstWhere((e) => e.$1 == id, orElse: () => avatars.first).$2;
}
class _Stat extends StatelessWidget { final String label, value; final IconData icon; const _Stat(this.label, this.value, this.icon); @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.divider)), child: Row(children: [Icon(icon, color: AppColors.primaryLight), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))]) ])); }
class _Tile extends StatelessWidget { final IconData icon; final String title, subtitle; const _Tile(this.icon, this.title, this.subtitle); @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(17), border: Border.all(color: AppColors.divider)), child: Row(children: [Icon(icon, color: AppColors.primaryLight), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))]))])); }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';
import '../home/main_shell.dart';

class SplashScreen extends StatefulWidget { const SplashScreen({super.key}); @override State<SplashScreen> createState() => _SplashScreenState(); }
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
  late final Animation<double> _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  String _status = 'Pazar hazırlanıyor...';
  @override void initState() { super.initState(); _init(); }
  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    await Future.wait([auth.bootstrap(), Future.delayed(const Duration(milliseconds: 1700))]);
    if (!mounted) return;
    setState(() => _status = auth.serverReachable ? 'Motor çalıştı, hazırız' : 'Çevrimdışı veriler yükleniyor');
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(transitionDuration: const Duration(milliseconds: 450), pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: auth.status == AuthStatus.authenticated ? const MainShell() : const LoginScreen())));
  }
  @override void dispose() { _controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(body: Stack(fit: StackFit.expand, children: [
    Image.asset('assets/images/otopazar_logo.jpeg', fit: BoxFit.cover),
    Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0x66000000), Color(0xCC090C10)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
    SafeArea(child: Column(children: [const Spacer(), ScaleTransition(scale: _scale, child: Container(margin: const EdgeInsets.symmetric(horizontal: 24), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.black.withOpacity(.34), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white24)), child: ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset('assets/images/otopazar_logo.jpeg', height: 240, fit: BoxFit.cover)))), const Spacer(), const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary)), const SizedBox(height: 14), Text(_status, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary)), const SizedBox(height: 34)]))
  ]));
}

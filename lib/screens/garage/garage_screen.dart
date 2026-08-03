import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/primary_button.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  final Map<int, Map<String, dynamic>> _levels = const {
    0: {"name": "Galeri Yok", "limit": 3, "cost": 0.0},
    1: {"name": "Küçük Galeri", "limit": 15, "cost": 10000000.0},
    2: {"name": "Orta Galeri", "limit": 25, "cost": 25000000.0},
    3: {"name": "Büyük Galeri", "limit": 40, "cost": 50000000.0},
  };

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final game = context.watch<GameProvider>();
    final currentLevel = auth.user?.garageLevel ?? 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Galerim",
                style: TextStyle(
                    color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text("Galeriyi büyüterek daha fazla araç ve daha güvenilir müşteriler kazan",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 22),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: AppColors.primaryGradient),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.warehouse_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _levels[currentLevel]?["name"] ?? "Galeri Yok",
                          style: const TextStyle(
                              color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Araç Limiti: ${_levels[currentLevel]?["limit"]}",
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Text("Seviyeler",
                style: TextStyle(
                    color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),

            ..._levels.entries.where((e) => e.key != 0).map((entry) {
              final level = entry.key;
              final data = entry.value;
              final isCurrent = level == currentLevel;
              final isUnlocked = level <= currentLevel;
              final isNext = level == currentLevel + 1;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isCurrent ? AppColors.gold : AppColors.divider,
                      width: isCurrent ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: isUnlocked
                                  ? AppColors.gold.withOpacity(0.15)
                                  : AppColors.divider.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isUnlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                              color: isUnlocked ? AppColors.gold : AppColors.textMuted,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Seviye $level · ${data["name"]}",
                                    style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700)),
                                Text("${data["limit"]} araç limiti",
                                    style: const TextStyle(
                                        color: AppColors.textMuted, fontSize: 12)),
                              ],
                            ),
                          ),
                          if (isCurrent)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text("Aktif",
                                  style: TextStyle(
                                      color: AppColors.gold,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            ),
                        ],
                      ),
                      if (!isUnlocked) ...[
                        const SizedBox(height: 14),
                        PrimaryButton(
                          label: "${(data["cost"] as double).toCompact()} · Yükselt",
                          height: 46,
                          gradient: isNext ? AppColors.goldGradient : AppColors.primaryGradient,
                          onTap: isNext
                              ? () async {
                                  final res = await game.upgradeGarage(level);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(res.success
                                          ? "Galeri Seviye $level'e yükseltildi!"
                                          : (res.error ?? "Yükseltme başarısız")),
                                      backgroundColor:
                                          res.success ? AppColors.success : AppColors.danger,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/vehicle_model.dart';
import '../../models/inspection_model.dart';
import '../../providers/game_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/primary_button.dart';
import '../inspection/inspection_result_screen.dart';

class VehicleDetailScreen extends StatefulWidget {
  final VehicleModel vehicle;
  const VehicleDetailScreen({super.key, required this.vehicle});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  bool _inspecting = false;

  Future<void> _runInspection(InspectionType type) async {
    setState(() => _inspecting = true);
    final game = context.read<GameProvider>();
    final res = await game.inspectVehicle(widget.vehicle.id, type);
    if (!mounted) return;
    setState(() => _inspecting = false);

    if (res.success && res.result != null) {
      if (type == InspectionType.normal) {
        widget.vehicle.hasNormalInspection = true;
      } else {
        widget.vehicle.hasFullInspection = true;
      }
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => InspectionResultScreen(result: res.result!, vehicle: widget.vehicle),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.error ?? "Ekspertiz yapılamadı"),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showInspectionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 34),
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            const Text("Ekspertiz Türü Seç",
                style: TextStyle(
                    color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            _InspectionOption(
              title: "Normal Ekspertiz",
              subtitle: "Motor, kaporta, iç mekan temel kontrol · 5.000 ₺",
              icon: Icons.fact_check_outlined,
              color: AppColors.warning,
              onTap: () {
                Navigator.pop(ctx);
                _runInspection(InspectionType.normal);
              },
            ),
            const SizedBox(height: 12),
            _InspectionOption(
              title: "Full Ekspertiz",
              subtitle: "Her şeyi detaylıca kontrol eder, gizli sorunları bulur · 15.000 ₺",
              icon: Icons.verified_outlined,
              color: AppColors.secondary,
              onTap: () {
                Navigator.pop(ctx);
                _runInspection(InspectionType.full);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSellSheet() {
    final priceCtrl = TextEditingController(text: widget.vehicle.currentValue.toStringAsFixed(0));
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 34),
          decoration: const BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              const Text("Satışa Çıkar",
                  style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 18),
                decoration: InputDecoration(
                  prefixText: "₺ ",
                  prefixStyle: const TextStyle(color: AppColors.gold, fontSize: 18),
                  filled: true,
                  fillColor: AppColors.bgDark,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  labelText: "Satış Fiyatı",
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Alıcılar Full Ekspertiz yaptırırsa bilmediğin sorunlar ortaya çıkabilir ve pazarlık isteyebilirler.",
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: "Satışa Çıkar",
                gradient: AppColors.primaryGradient,
                onTap: () async {
                  final price = double.tryParse(priceCtrl.text) ?? widget.vehicle.currentValue;
                  final game = context.read<GameProvider>();
                  final res = await game.sellVehicle(widget.vehicle.id, price);
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res.success
                          ? "Araç satışa çıkarıldı"
                          : (res.error ?? "Satışa çıkarılamadı")),
                      backgroundColor: res.success ? AppColors.success : AppColors.danger,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vehicle;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(colors: AppColors.primaryGradient),
                ),
                child: const Center(
                  child: Icon(Icons.directions_car_filled_rounded,
                      color: Colors.white, size: 70),
                ),
              ),
              const SizedBox(height: 20),
              Text(v.fullName,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text("${v.year} · ${v.color} · ${v.transmission}",
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(child: _InfoBox(label: "Alış Fiyatı", value: v.purchasePrice.toCompact())),
                  const SizedBox(width: 10),
                  Expanded(child: _InfoBox(label: "Güncel Değer", value: v.currentValue.toCompact())),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _InfoBox(label: "Kilometre", value: "${v.mileage} km")),
                  const SizedBox(width: 10),
                  Expanded(child: _InfoBox(label: "Durum Puanı", value: "${v.conditionScore}/100")),
                ],
              ),
              const SizedBox(height: 28),

              const Text("Ekspertiz Durumu",
                  style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    Icon(
                      v.hasFullInspection
                          ? Icons.verified_rounded
                          : v.hasNormalInspection
                              ? Icons.fact_check_rounded
                              : Icons.help_outline_rounded,
                      color: v.hasFullInspection
                          ? AppColors.secondary
                          : v.hasNormalInspection
                              ? AppColors.warning
                              : AppColors.textMuted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        v.hasFullInspection
                            ? "Full ekspertiz yapıldı"
                            : v.hasNormalInspection
                                ? "Normal ekspertiz yapıldı"
                                : "Henüz ekspertiz yapılmadı",
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              PrimaryButton(
                label: "Ekspertiz Yaptır",
                icon: Icons.search_rounded,
                gradient: AppColors.goldGradient,
                loading: _inspecting,
                onTap: _showInspectionSheet,
              ),
              const SizedBox(height: 12),
              if (v.status == VehicleStatus.owned)
                PrimaryButton(
                  label: "Satışa Çıkar",
                  icon: Icons.sell_rounded,
                  gradient: AppColors.primaryGradient,
                  onTap: _showSellSheet,
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String label;
  final String value;
  const _InfoBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _InspectionOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _InspectionOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgCardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 14.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

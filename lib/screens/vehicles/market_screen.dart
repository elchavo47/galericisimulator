import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/primary_button.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameProvider>().fetchMarket();
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final auth = context.watch<AuthProvider>();

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.bgCard,
        onRefresh: () => game.fetchMarket(),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Pazar",
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      "${auth.user?.balance.toTL() ?? '0 ₺'} bakiyen var",
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            if (game.loadingMarket)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                ),
              )
            else if (game.marketVehicles.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: Column(
                    children: [
                      Icon(Icons.storefront_outlined,
                          size: 56, color: AppColors.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 12),
                      const Text("Pazarda şu an araç yok",
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        "Sunucudan (${game.error == null ? 'glockios.space' : 'bağlantı hatası'}) veri bekleniyor",
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final v = game.marketVehicles[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _MarketVehicleCard(
                          brand: v.brand,
                          model: v.model,
                          year: v.year,
                          price: v.currentValue,
                          mileage: v.mileage,
                          onBuy: () => _confirmBuy(context, v.id, v.fullName, v.currentValue),
                        ),
                      );
                    },
                    childCount: game.marketVehicles.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmBuy(BuildContext context, int vehicleId, String name, double price) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _BuySheet(vehicleId: vehicleId, name: name, price: price),
    );
  }
}

class _MarketVehicleCard extends StatelessWidget {
  final String brand;
  final String model;
  final int year;
  final double price;
  final int mileage;
  final VoidCallback onBuy;

  const _MarketVehicleCard({
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    required this.mileage,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.secondary.withOpacity(0.15),
                ),
                child: const Icon(Icons.directions_car_rounded,
                    color: AppColors.secondaryLight, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("$brand $model",
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700)),
                    Text("$year model",
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                  ],
                ),
              ),
              Text(price.toCompact(),
                  style: const TextStyle(
                      color: AppColors.gold, fontSize: 15, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: "Detay ve Satın Al",
            height: 44,
            onTap: onBuy,
          ),
        ],
      ),
    );
  }
}

class _BuySheet extends StatefulWidget {
  final int vehicleId;
  final String name;
  final double price;

  const _BuySheet({required this.vehicleId, required this.name, required this.price});

  @override
  State<_BuySheet> createState() => _BuySheetState();
}

class _BuySheetState extends State<_BuySheet> {
  bool _loading = false;

  Future<void> _buy() async {
    setState(() => _loading = true);
    final game = context.read<GameProvider>();
    final result = await game.buyVehicle({'vehicleId': widget.vehicleId});
    if (!mounted) return;
    setState(() => _loading = false);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.success ? "${widget.name} satın alındı!" : (result.error ?? "Hata oluştu")),
        backgroundColor: result.success ? AppColors.success : AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(widget.name,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(widget.price.toTL(),
              style: const TextStyle(
                  color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text(
            "Satın aldıktan sonra ekspertiz yaptırarak aracın gerçek durumunu öğrenebilirsin.",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: "Satın Al",
            loading: _loading,
            gradient: AppColors.goldGradient,
            onTap: _buy,
          ),
        ],
      ),
    );
  }
}

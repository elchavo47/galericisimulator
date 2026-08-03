import 'package:flutter/material.dart';
import '../../models/inspection_model.dart';
import '../../models/vehicle_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/primary_button.dart';

class InspectionResultScreen extends StatelessWidget {
  final InspectionResult result;
  final VehicleModel vehicle;

  const InspectionResultScreen({super.key, required this.result, required this.vehicle});

  Color get _scoreColor {
    if (result.overallScore >= 75) return AppColors.success;
    if (result.overallScore >= 45) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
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
                      child: const Icon(Icons.close_rounded, color: AppColors.textPrimary, size: 20),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (result.type == InspectionType.full
                              ? AppColors.secondary
                              : AppColors.warning)
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      result.type == InspectionType.full ? "FULL EKSPERTİZ" : "NORMAL EKSPERTİZ",
                      style: TextStyle(
                        color: result.type == InspectionType.full
                            ? AppColors.secondaryLight
                            : AppColors.warning,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Center(
                child: Column(
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: CircularProgressIndicator(
                              value: result.overallScore / 100,
                              strokeWidth: 10,
                              backgroundColor: AppColors.divider,
                              valueColor: AlwaysStoppedAnimation(_scoreColor),
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                "${result.overallScore}",
                                style: TextStyle(
                                    color: _scoreColor, fontSize: 34, fontWeight: FontWeight.w900),
                              ),
                              const Text("/ 100",
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      vehicle.fullName,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              if (result.parts.isNotEmpty) ...[
                const Text("Kontrol Bulguları",
                    style: TextStyle(
                        color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ...result.parts.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PartRow(part: p),
                    )),
                const SizedBox(height: 16),
              ],

              if (result.type == InspectionType.full) ...[
                Row(
                  children: [
                    const Icon(Icons.visibility_rounded, color: AppColors.secondaryLight, size: 18),
                    const SizedBox(width: 8),
                    const Text("Gizli Sorunlar",
                        style: TextStyle(
                            color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 12),
                if (result.hiddenIssues.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.success.withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Gizli sorun tespit edilmedi. Araç göründüğü gibi.",
                            style: TextStyle(color: AppColors.success, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...result.hiddenIssues.map((issue) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.danger.withOpacity(0.35)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: AppColors.danger, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(issue,
                                  style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                            ),
                          ],
                        ),
                      )),
              ] else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Normal ekspertiz gizli/derin sorunları göstermez. Kesin emin olmak için Full Ekspertiz gerekir.",
                          style: TextStyle(color: AppColors.warning, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 28),
              PrimaryButton(
                label: "Tamam",
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartRow extends StatelessWidget {
  final InspectionPart part;
  const _PartRow({required this.part});

  Color get _color {
    switch (part.severity) {
      case 3:
        return AppColors.danger;
      case 2:
        return AppColors.warning;
      case 1:
        return AppColors.secondaryLight;
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: _color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(part.name,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5)),
          ),
          Text(part.status, style: TextStyle(color: _color, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

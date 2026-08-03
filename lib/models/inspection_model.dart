enum InspectionType { normal, full }

class InspectionPart {
  final String name;
  final String status; // Sağlam, Boyalı, Değişen, Hasarlı
  final int severity; // 0-3

  InspectionPart({required this.name, required this.status, required this.severity});
}

class InspectionResult {
  final int vehicleId;
  final InspectionType type;
  final int overallScore;
  final List<InspectionPart> parts;
  final List<String> hiddenIssues; // full ekspertizde çıkar
  final DateTime date;

  InspectionResult({
    required this.vehicleId,
    required this.type,
    required this.overallScore,
    required this.parts,
    required this.hiddenIssues,
    required this.date,
  });
}

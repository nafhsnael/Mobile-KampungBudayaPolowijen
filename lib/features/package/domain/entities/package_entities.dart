class VisitPackage {
  const VisitPackage({
    this.id,
    required this.name,
    required this.description,
    required this.pricePerPerson,
    required this.duration,
    required this.facilities,
    this.imageAsset,
    this.isActive = true,
  });

  final String? id;
  final String name;
  final String description;
  final int pricePerPerson;
  final String duration;
  final List<String> facilities;
  final String? imageAsset;
  final bool isActive;
}

class RoutineActivity {
  const RoutineActivity({
    this.id,
    required this.name,
    required this.day,
    required this.time,
    required this.description,
    this.imageAsset,
  });

  final String? id;
  final String name;
  final String day;
  final String time;
  final String description;
  final String? imageAsset;
}

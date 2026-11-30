class VisitPackage {
  const VisitPackage({
    required this.name,
    required this.description,
    required this.pricePerPerson,
    required this.duration,
    required this.facilities,
    this.imageAsset,
  });

  final String name;
  final String description;
  final int pricePerPerson;
  final String duration;
  final List<String> facilities;
  final String? imageAsset;
}

class RoutineActivity {
  const RoutineActivity({
    required this.name,
    required this.day,
    required this.time,
    required this.description,
    required this.imageAsset,
  });

  final String name;
  final String day;
  final String time;
  final String description;
  final String imageAsset;
}

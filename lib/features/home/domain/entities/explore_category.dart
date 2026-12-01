class ExploreFact {
  const ExploreFact(this.label, this.value);

  final String label;
  final String value;
}

class ExploreCategory {
  const ExploreCategory({
    required this.title,
    required this.detailTitle,
    required this.subtitle,
    required this.image,
    required this.iconKey,
    required this.description,
    required this.facts,
    required this.gallery,
    required this.activity,
    required this.activityEventName,
    required this.activityImage,
    required this.activitySchedule,
  });

  final String title;
  final String detailTitle;
  final String subtitle;
  final String image;

  /// Kunci ikon (bukan IconData) supaya mudah datang dari backend.
  /// Dipetakan ke ikon di layar: theater, dance, craft, community.
  final String iconKey;
  final String description;
  final List<ExploreFact> facts;
  final List<String> gallery;
  final String activity;
  final String activityEventName;
  final String activityImage;
  final String activitySchedule;
}
enum TourInterest {
  culture('Budaya'),
  arts('Seni & Tari'),
  crafts('Kerajinan'),
  culinary('Kuliner');

  const TourInterest(this.label);

  final String label;
}

enum TourActivityIcon {
  explore,
  mask,
  dance,
  craft,
  storefront,
  food,
}

class TourActivity {
  const TourActivity({
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.interests,
    required this.icon,
    this.schedule,
    this.maxVisitors,
  });

  final String title;
  final String description;
  final int durationMinutes;
  final Set<TourInterest> interests;
  final TourActivityIcon icon;
  final String? schedule;
  final int? maxVisitors;
}

class TourItineraryStep {
  const TourItineraryStep({
    required this.activity,
    required this.startMinute,
    required this.endMinute,
    required this.travelBeforeMinutes,
    this.reason = '',
    this.tips = '',
  });

  final TourActivity activity;
  final int startMinute;
  final int endMinute;
  final int travelBeforeMinutes;
  final String reason;
  final String tips;
}

class TourItinerary {
  const TourItinerary({
    required this.visitorCount,
    required this.availableMinutes,
    required this.steps,
    required this.totalMinutes,
    this.narration = '',
    this.isFallback = false,
    this.fallbackMessage,
  });

  final int visitorCount;
  final int availableMinutes;
  final List<TourItineraryStep> steps;
  final int totalMinutes;
  final String narration;
  final bool isFallback;
  final String? fallbackMessage;
}

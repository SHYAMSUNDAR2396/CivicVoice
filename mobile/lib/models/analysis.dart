class Analysis {
  final String category, department, priority, normalisedDescription;
  final String? duration, location;
  final List<String> missingFields;

  const Analysis({
    required this.category,
    required this.department,
    required this.priority,
    required this.normalisedDescription,
    required this.missingFields,
    this.duration,
    this.location,
  });

  factory Analysis.fromJson(Map<String, dynamic> j) => Analysis(
    category: j['category'],
    department: j['department'],
    priority: j['priority'],
    normalisedDescription: j['normalised_description'],
    duration: j['duration'],
    location: j['location'],
    missingFields: List<String>.from(j['missing_fields'] ?? const []),
  );
}

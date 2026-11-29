class Complaint {
  final int id;
  final String complaintNumber, originalTranscript, normalisedDescription;
  final String category, department, priority, status, preferredLanguage;
  final String? location, duration, assignedOfficer, resolutionRemarks;
  final bool citizenVerified;
  final DateTime createdAt, updatedAt;

  const Complaint({
    required this.id,
    required this.complaintNumber,
    required this.originalTranscript,
    required this.normalisedDescription,
    required this.category,
    required this.department,
    required this.priority,
    required this.status,
    required this.preferredLanguage,
    required this.citizenVerified,
    required this.createdAt,
    required this.updatedAt,
    this.location,
    this.duration,
    this.assignedOfficer,
    this.resolutionRemarks,
  });

  factory Complaint.fromJson(Map<String, dynamic> j) => Complaint(
    id: j['id'],
    complaintNumber: j['complaint_number'],
    originalTranscript: j['original_transcript'],
    normalisedDescription: j['normalised_description'],
    category: j['category'],
    department: j['department'],
    priority: j['priority'],
    status: j['status'],
    preferredLanguage: j['preferred_language'],
    citizenVerified: j['citizen_verified'] ?? false,
    createdAt: DateTime.parse(j['created_at']).toLocal(),
    updatedAt: DateTime.parse(j['updated_at']).toLocal(),
    location: j['location'],
    duration: j['duration'],
    assignedOfficer: j['assigned_officer'],
    resolutionRemarks: j['resolution_remarks'],
  );
}

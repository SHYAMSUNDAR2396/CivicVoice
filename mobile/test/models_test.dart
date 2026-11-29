import 'dart:convert';

import 'package:civicvoice/models/complaint.dart';
import 'package:flutter_test/flutter_test.dart';

// Captured from POST /api/complaints on the real backend.
const payload =
    r'''{"id":1,"complaint_number":"CV-2026-001","original_transcript":"Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu.","normalised_description":"Garbage not collected for 3 days; foul smell reported.","category":"Garbage Collection","location":"Chromepet Gandhi Street","duration":"3 days","department":"Sanitation","priority":"High","assigned_officer":null,"status":"NEW","resolution_remarks":null,"citizen_verified":false,"preferred_language":"ta","created_at":"2026-11-29T15:30:18.733821Z","updated_at":"2026-11-29T15:30:18.733823Z"}''';

void main() {
  test('Complaint.fromJson parses a backend payload', () {
    final c = Complaint.fromJson(jsonDecode(payload));
    expect(c.complaintNumber, endsWith('-001'));
    expect(
      c.originalTranscript,
      'Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu.',
    );
    expect(c.category, 'Garbage Collection');
    expect(c.status, 'NEW');
    expect(c.duration, '3 days');
    expect(c.assignedOfficer, isNull);
    expect(c.citizenVerified, isFalse);
    expect(c.createdAt.isUtc, isFalse);
  });
}

import 'package:civicvoice/models/complaint.dart';
import 'package:civicvoice/models/complaint_update.dart';
import 'package:civicvoice/providers/app_state.dart';
import 'package:civicvoice/providers/complaint_provider.dart';
import 'package:civicvoice/screens/citizen_complaint_detail.dart';
import 'package:civicvoice/services/api_service.dart';
import 'package:civicvoice/services/tts_service.dart';
import 'package:civicvoice/utils/strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Complaint _resolved(String lang) => Complaint(
  id: 3,
  complaintNumber: 'CV-2026-003',
  originalTranscript: 'words',
  normalisedDescription: 'description',
  category: 'Garbage Collection',
  department: 'Sanitation',
  priority: 'High',
  status: 'RESOLVED',
  preferredLanguage: lang,
  resolutionRemarks: ' Garbage cleared ',
  citizenVerified: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

String _text(String lang) => resolvedMessage(_resolved(lang)).map((p) => p.$2).join(' ');

class _FakeApi extends ApiService {
  @override
  Future<Complaint> getComplaint(int id) async => _resolved('ta');

  @override
  Future<List<ComplaintUpdate>> getHistory(int id) async => [];
}

void main() {
  test('notification message in Tamil and English', () {
    expect(
      _text('ta'),
      'உங்கள் புகார் CV-2026-003 தீர்க்கப்பட்டது. அலுவலரின் குறிப்பு: Garbage cleared. '
      'பிரச்சனை சரியாகிவிட்டதா என்று உறுதிப்படுத்துங்கள்.',
    );
    // Only the English remarks switch to the English voice.
    expect(resolvedMessage(_resolved('ta')).map((p) => p.$1), ['ta-IN', 'ta-IN', 'en-IN', 'ta-IN']);
    expect(
      _text('en'),
      "Your complaint CV-2026-003 has been resolved. Officer's remarks: Garbage cleared. "
      'Please confirm whether the problem is fixed.',
    );
  });

  test('backend values in Tamil, unknown ones unchanged', () {
    expect(trDuration('ta', '3 days'), '3 நாட்கள்');
    expect(trDuration('ta', 'a while'), 'a while');
    expect(trRemark('ta', 'Assigned to Ravi Kumar'), 'Ravi Kumar நியமிக்கப்பட்டார்');
    expect(trRemark('official', 'Assigned to Ravi Kumar'), 'Assigned to Ravi Kumar');
  });

  testWidgets('without TTS the notification stays readable, with a note', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()),
          ChangeNotifierProvider(create: (_) => ComplaintProvider(_FakeApi())),
        ],
        child: const MaterialApp(home: CitizenComplaintDetailScreen(3)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_text('ta')), findsOneWidget);
    // With no platform side the engine never answers: the timeout must end it.
    await tester.pump(const Duration(seconds: 9));
    expect(find.text(_text('ta')), findsOneWidget);
    expect(find.text(tr('ta', 'no_voice')), findsOneWidget);
    expect(find.text(tr('ta', 'replay')), findsOneWidget);
    expect(find.text(tr('ta', 'yes_resolved')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

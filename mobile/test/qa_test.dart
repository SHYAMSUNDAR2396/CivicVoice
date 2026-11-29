import 'dart:async';

import 'package:civicvoice/models/analysis.dart';
import 'package:civicvoice/models/complaint.dart';
import 'package:civicvoice/models/complaint_update.dart';
import 'package:civicvoice/providers/app_state.dart';
import 'package:civicvoice/providers/complaint_provider.dart';
import 'package:civicvoice/router.dart';
import 'package:civicvoice/services/api_service.dart';
import 'package:civicvoice/theme.dart';
import 'package:civicvoice/utils/strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

final _long = 'அண்ணா, எங்க தெருவில் மூணு நாளா குப்பை எடுக்கல. ரொம்ப நாற்றம் வருது. ' * 8;

Complaint _complaint(String status) => Complaint(
  id: 1,
  complaintNumber: 'CV-2026-001',
  originalTranscript: _long,
  normalisedDescription: _long,
  category: 'Garbage Collection',
  department: 'General Administration',
  priority: 'Normal',
  status: status,
  preferredLanguage: 'ta',
  location: 'குரோம்பேட்டை காந்தி தெரு, பேருந்து நிலையம் அருகில்',
  duration: '12 weeks',
  assignedOfficer: 'Mohammed Ali',
  resolutionRemarks: _long,
  citizenVerified: false,
  createdAt: DateTime(2026, 11, 29, 12, 59),
  updatedAt: DateTime(2026),
);

class _Api extends ApiService {
  String status = 'RESOLVED';
  int creates = 0, verifies = 0;
  final gate = Completer<void>();

  @override
  Future<Analysis> analyze(String text) async => Analysis(
    category: 'Garbage Collection',
    department: 'General Administration',
    priority: 'Normal',
    normalisedDescription: _long,
    duration: '12 weeks',
    missingFields: const ['location'],
  );
  @override
  Future<Complaint> createComplaint({
    required String transcript,
    required String location,
    required String language,
    String? description,
  }) async {
    creates++;
    await gate.future;
    return _complaint('NEW');
  }

  @override
  Future<Complaint> verify(int id, bool accepted, {String? remarks}) async {
    verifies++;
    await gate.future;
    return _complaint('CITIZEN_VERIFIED');
  }

  @override
  Future<List<Complaint>> listComplaints({String? status}) async => [_complaint(this.status)];
  @override
  Future<Map<String, int>> stats() async => {'total': 888, 'new': 888, 'in_progress': 888, 'resolved': 888};
  @override
  Future<Complaint> getComplaint(int id) async => _complaint(status);
  @override
  Future<List<ComplaintUpdate>> getHistory(int id) async => [
    ComplaintUpdate(id: 1, newStatus: 'RESOLVED', updatedBy: 'official', createdAt: DateTime(2026), remarks: _long),
  ];
}

Future<(_Api, ComplaintProvider, Future<void> Function(String))> _app(WidgetTester tester, {double scale = 1}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final api = _Api();
  final citizen = ComplaintProvider(api);
  final router = buildRouter();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()), // Tamil
        ChangeNotifierProvider.value(value: citizen),
        ChangeNotifierProvider(create: (_) => OfficialProvider(api)),
      ],
      child: MaterialApp.router(theme: buildTheme(), routerConfig: router),
    ),
  );
  Future<void> go(String path) async {
    router.go(path);
    // Not pumpAndSettle: spinners never settle. Long enough for the TTS timeout.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 3));
    }
  }

  return (api, citizen, go);
}

void main() {
  for (final scale in [1.3, 2.0]) {
    testWidgets('long Tamil fits 360dp at text scale $scale', (tester) async {
      final (api, citizen, go) = await _app(tester, scale: scale);
      await citizen.analyze(_long);
      citizen.setReview('குரோம்பேட்டை காந்தி தெரு ' * 4, _long);
      citizen.submitted = _complaint('NEW');
      final errors = <String>[], found = <String>[];
      final old = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.toString());
      Future<void> check(String path) async {
        await go(path);
        for (var i = 0; i < 6; i++) {
          final s = find.byType(Scrollable);
          if (s.evaluate().isNotEmpty) await tester.drag(s.first, const Offset(0, -600), warnIfMissed: false);
          await tester.pump();
        }
        for (final e in errors) {
          found.add('$path: ${e.split('\n').where((l) => l.contains('overflowed') || l.contains('.dart:') || l.contains('thrown')).take(4).join(' | ')}');
        }
        errors.clear();
      }

      for (final p in [
        '/',
        '/citizen',
        '/citizen/report',
        '/citizen/report/review',
        '/citizen/report/review/confirm',
        '/citizen/success',
        '/citizen/complaints',
        '/citizen/complaints/1',
        '/official',
        '/official/complaints/1',
      ]) {
        await check(p);
      }
      for (final s in ['NEW', 'ASSIGNED', 'IN_PROGRESS']) {
        api.status = s;
        await go('/');
        await check('/official/complaints/1');
      }
      FlutterError.onError = old;
      expect(found.toSet().join('\n'), isEmpty);
    });
  }

  testWidgets('double tap submits once', (tester) async {
    final (api, citizen, go) = await _app(tester);
    tester.view.physicalSize = const Size(360, 4000);
    await citizen.analyze(_long);
    await go('/citizen/report/review/confirm');
    final submit = find.text(tr('ta', 'submit'));
    await tester.tap(submit);
    await tester.tap(submit); // before the rebuild that disables it
    expect(api.creates, 1);
    api.gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('double tap verifies once; backgrounding stops speech', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (call) async {
      calls.add(call.method);
      return call.method == 'isLanguageAvailable' ? true : 1;
    });
    final (api, _, go) = await _app(tester);
    tester.view.physicalSize = const Size(360, 4000);
    await go('/citizen/complaints');
    await tester.tap(find.text('CV-2026-001 · 29 Nov'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(tr('ta', 'stop')), findsOneWidget); // speaking
    calls.clear();
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(calls, contains('stop'));
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(find.text(tr('ta', 'replay')), findsOneWidget);

    final yes = find.text(tr('ta', 'yes_resolved'));
    await tester.tap(yes);
    await tester.tap(yes);
    expect(api.verifies, 1);
    api.gate.complete();
    await tester.pumpAndSettle();
  });
}

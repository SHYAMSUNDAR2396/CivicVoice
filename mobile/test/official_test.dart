import 'package:civicvoice/models/complaint.dart';
import 'package:civicvoice/models/complaint_update.dart';
import 'package:civicvoice/providers/app_state.dart';
import 'package:civicvoice/providers/complaint_provider.dart';
import 'package:civicvoice/router.dart';
import 'package:civicvoice/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Complaint _complaint(int id, String status) => Complaint(
  id: id,
  complaintNumber: 'T-$id',
  originalTranscript: 'words $id',
  normalisedDescription: 'description',
  category: 'Drainage',
  department: 'Public Works',
  priority: 'High',
  status: status,
  preferredLanguage: 'ta',
  citizenVerified: status == 'CITIZEN_VERIFIED',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

class _FakeApi extends ApiService {
  final all = [_complaint(1, 'IN_PROGRESS'), _complaint(2, 'CITIZEN_VERIFIED')];
  int listLoads = 0;
  final updates = <String?>[];

  @override
  Future<List<Complaint>> listComplaints({String? status}) async {
    listLoads++;
    return all;
  }

  @override
  Future<Map<String, int>> stats() async => {'total': 2, 'new': 0, 'in_progress': 1, 'resolved': 0};

  @override
  Future<Complaint> getComplaint(int id) async => all.firstWhere((c) => c.id == id);

  @override
  Future<List<ComplaintUpdate>> getHistory(int id) async => [];

  @override
  Future<Complaint> updateStatus(int id, String status, {String? remarks}) async {
    updates.add(remarks);
    throw ApiException('nope');
  }
}

void main() {
  testWidgets('official flow: English, resolve needs remarks, errors shown, list reloads', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = _FakeApi();
    final router = buildRouter();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()), // Tamil
          ChangeNotifierProvider(create: (_) => OfficialProvider(api)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go('/official');
    await tester.pumpAndSettle();
    expect(find.text('Citizen Verified'), findsOneWidget); // listed under All, in English

    await tester.tap(find.text('T-1 · 1 Jan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Mark Resolved'));
    await tester.pumpAndSettle();
    expect(find.text('Enter what was done before resolving.'), findsOneWidget);
    expect(api.updates, isEmpty);

    await tester.enterText(find.byType(TextField), ' Cleared ');
    await tester.tap(find.text('Mark Resolved'));
    await tester.pumpAndSettle();
    expect(api.updates, ['Cleared']);
    expect(find.text('nope'), findsOneWidget);
    expect(find.text('Mark Resolved'), findsOneWidget); // no fake success

    final loads = api.listLoads;
    await tester.binding.handlePopRoute(); // Android back
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
    expect(api.listLoads, loads + 1);
  });
}

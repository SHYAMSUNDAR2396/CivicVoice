import 'package:flutter/foundation.dart';

import '../models/analysis.dart';
import '../models/complaint.dart';
import '../models/complaint_update.dart';
import '../services/api_service.dart';

/// Methods return null on success, else an error to pass through `tr()`.
class ComplaintProvider extends ChangeNotifier {
  ComplaintProvider(this._api);
  final ApiService _api;

  // Citizen draft
  String transcript = '';
  Analysis? analysis;
  String location = '';
  String description = '';
  Complaint? submitted;

  // Fetched data (null = not loaded yet). Errors are kept per screen so that
  // concurrent loads cannot overwrite each other.
  List<Complaint>? complaints;
  String? listError;
  Complaint? detail;
  List<ComplaintUpdate> history = [];
  String? detailError;

  void setReview(String loc, String desc) {
    location = loc.trim();
    description = desc.trim();
  }

  Future<String?> _try(Future<void> Function() fn) async {
    try {
      await fn();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('$e'); // e.g. a response that is not the JSON we expect
      return 'err_server';
    }
  }

  Future<String?> analyze(String text) => _try(() async {
    analysis = await _api.analyze(text);
    transcript = text;
    location = analysis!.location ?? '';
    description = analysis!.normalisedDescription;
  });

  Future<String?> submit(String language) => _try(() async {
    submitted = await _api.createComplaint(
      transcript: transcript,
      location: location,
      language: language,
      description: description,
    );
  });

  Future<void> loadList() async {
    listError = null;
    notifyListeners();
    listError = await _try(() async => complaints = await _api.listComplaints());
    notifyListeners();
  }

  Future<void> loadDetail(int id) async {
    detailError = null;
    notifyListeners();
    detailError = await _try(() async {
      final r = await Future.wait([_api.getComplaint(id), _api.getHistory(id)]);
      final c = r[0] as Complaint;
      detail = c;
      history = r[1] as List<ComplaintUpdate>;
      complaints = complaints?.map((x) => x.id == id ? c : x).toList();
    });
    notifyListeners();
  }

  Future<String?> verify(int id, bool accepted) async {
    final error = await _try(() => _api.verify(id, accepted));
    await loadDetail(id); // also on error: the status may have moved on
    return error;
  }
}

/// The official screens use their own instance, so no loading or error state is
/// shared with the citizen screens.
class OfficialProvider extends ComplaintProvider {
  OfficialProvider(super.api);

  Map<String, int>? stats;

  Future<void> loadDashboard() async {
    listError = null;
    notifyListeners();
    listError = await _try(() async {
      final r = await Future.wait<Object>([_api.listComplaints(), _api.stats()]);
      complaints = r[0] as List<Complaint>;
      stats = r[1] as Map<String, int>;
    });
    notifyListeners();
  }

  Future<String?> assign(int id, String officer) => _update(id, () => _api.assign(id, officer));

  Future<String?> setStatus(int id, String status, {String? remarks}) =>
      _update(id, () => _api.updateStatus(id, status, remarks: remarks));

  Future<String?> _update(int id, Future<Object> Function() call) async {
    final error = await _try(call);
    await loadDetail(id); // also on error: the status may have moved on
    return error;
  }
}

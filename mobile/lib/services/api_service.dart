import 'package:dio/dio.dart';

import '../config.dart';
import '../models/analysis.dart';
import '../models/complaint.dart';
import '../models/complaint_update.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  ApiService([String baseUrl = apiBaseUrl])
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  /// Kept in memory only; asked again after an app restart.
  static String _officialPassword = '';

  Future<void> officialLogin(String password) async {
    _officialPassword = password;
    await _call('POST', '/official/login', (_) {}, role: 'official');
  }

  Future<T> _call<T>(
    String method,
    String path,
    T Function(dynamic) parse, {
    Object? data,
    Map<String, dynamic>? query,
    String? role,
  }) async {
    try {
      final r = await _dio.request(
        path,
        data: data,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {
            'X-Demo-Role': ?role,
            if (role == 'official') 'X-Official-Password': _officialPassword,
          },
        ),
      );
      return parse(r.data);
    } on DioException catch (e) {
      final body = e.response?.data;
      final detail = body is Map ? body['detail'] : null;
      if (detail is String) throw ApiException(detail);
      if (detail is List && detail.isNotEmpty && detail.first is Map) {
        throw ApiException(detail.first['msg'].toString());
      }
      // Keys translated by tr() in the UI.
      throw ApiException(e.response != null ? 'err_server' : 'err_offline');
    }
  }

  List<T> _list<T>(dynamic d, T Function(Map<String, dynamic>) f) => [
    for (final x in d as List) f(x as Map<String, dynamic>),
  ];

  Future<Analysis> analyze(String text) =>
      _call('POST', '/complaints/analyze', (d) => Analysis.fromJson(d), data: {'text': text});

  Future<Complaint> createComplaint({
    required String transcript,
    required String location,
    required String language,
    String? description,
  }) => _call(
    'POST',
    '/complaints',
    (d) => Complaint.fromJson(d),
    data: {
      'original_transcript': transcript,
      'location': location,
      'preferred_language': language,
      'normalised_description': description,
    },
  );

  Future<List<Complaint>> listComplaints({String? status}) =>
      _call('GET', '/complaints', (d) => _list(d, Complaint.fromJson), query: {'status': ?status});

  Future<Complaint> getComplaint(int id) => _call('GET', '/complaints/$id', (d) => Complaint.fromJson(d));

  Future<List<ComplaintUpdate>> getHistory(int id) =>
      _call('GET', '/complaints/$id/history', (d) => _list(d, ComplaintUpdate.fromJson));

  Future<Complaint> assign(int id, String officer) => _call(
    'PATCH',
    '/complaints/$id/assign',
    (d) => Complaint.fromJson(d),
    data: {'officer': officer},
    role: 'official',
  );

  Future<Complaint> updateStatus(int id, String status, {String? remarks}) => _call(
    'PATCH',
    '/complaints/$id/status',
    (d) => Complaint.fromJson(d),
    data: {'status': status, 'remarks': remarks},
    role: 'official',
  );

  Future<Complaint> verify(int id, bool accepted, {String? remarks}) => _call(
    'PATCH',
    '/complaints/$id/verify',
    (d) => Complaint.fromJson(d),
    data: {'accepted': accepted, 'remarks': remarks},
    role: 'citizen',
  );

  Future<Map<String, int>> stats() => _call(
    'GET',
    '/dashboard/stats',
    (d) => (d as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int)),
  );
}

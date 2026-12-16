import 'dart:convert';

import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sporto/core/apiServices/api_constants.dart';
import 'package:sporto/routes/app_routes.dart';

final storage = GetStorage();

class ApiHelper {
  // Separate, fixed host. Never attach the Sporto authorization header.
  Future<Map<String, dynamic>> mapLookup(
    MapLookup lookup,
    Map<String, String> query,
  ) async {
    try {
      final response = await http
          .get(lookup.uri(query))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map<String, dynamic> &&
            (data['status'] == 'OK' || data['status'] == 'ZERO_RESULTS')) {
          return {'success': true, 'data': data};
        }
      }
    } catch (_) {
      return {'error': 'Location lookup failed.'};
    }
    return {'success': false, 'message': 'Location unavailable.'};
  }

  static bool _isSessionExpired = false;

  /// ================= SESSION EXPIRED =================
  Future<void> handleSessionExpired() async {
    if (_isSessionExpired) return;

    _isSessionExpired = true;

    await storage.remove('authToken');

    // Force navigation to Login screen
    Get.offAllNamed(AppRoutes.login);

    // Reset flag after a short delay so it can handle subsequent logouts in the same app lifecycle
    Future.delayed(const Duration(seconds: 3), () {
      _isSessionExpired = false;
    });
  }

  /// ================= STATUS CHECK =================
  Future<bool> _handleResponseStatus(int statusCode) async {
    if (statusCode == 401) {
      await handleSessionExpired();
      return false;
    }

    return true;
  }

  /// ================= POST API =================
  Future<dynamic> getTypePost(String uri, Map<String, String> params) async {
    var authCode = storage.read('authToken');

    var url = Uri.parse(apiBaseUrl + uri);

    var request = http.MultipartRequest('POST', url);

    request.fields.addAll(params);

    request.headers.addAll({
      'Authorization': 'Bearer $authCode',
      'Content-Type': 'multipart/form-data',
    });

    try {
      http.StreamedResponse response = await request.send();

      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  // Keep the JSON structure useful without exposing credentials, contact
  // details, search terms, profile data or precise locations in the console.
  static Object? _marketplaceJson(
    Object? value, [
    String key = '',
    String parent = '',
  ]) {
    if (value == null) return null;
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString(): _marketplaceJson(
            entry.value,
            entry.key.toString(),
            key == 'data' && value.containsKey('player_roles') ? 'sport' : key,
          ),
      };
    }
    if (value is List) {
      return value.map((item) => _marketplaceJson(item, key, parent)).toList();
    }
    if (value is bool) return value;
    if (value is num &&
        const {
          'id',
          'user_id',
          'team_id',
          'sport_id',
          'sport_player_role_id',
          'captain_user_id',
          'page',
          'current_page',
          'last_page',
          'per_page',
          'total',
          'from',
          'to',
          'current_count',
          'radius_km',
          'distance_km',
          'total_players',
          'count',
          'status_code',
        }.contains(key)) {
      return value;
    }
    if (value is String) {
      if (const {
            'role',
            'sport_name',
            'status',
            'created_at',
            'updated_at',
            'team_name',
          }.contains(key) ||
          (key == 'code' &&
              const {'player_role', 'player_roles'}.contains(parent)) ||
          (key == 'name' &&
              const {
                'sport',
                'player_role',
                'player_roles',
              }.contains(parent))) {
        return value;
      }
      if (key == 'message' ||
          (parent == 'errors' &&
              const {
                'sport_id',
                'is_available',
                'sport_player_role_id',
                'radius_km',
                'page',
                'per_page',
              }.contains(key))) {
        return value.replaceAll(
          RegExp(
            r'\S+@\S+|\d{4,}|Bearer\s+\S+|https?://\S+',
            caseSensitive: false,
          ),
          '[redacted]',
        );
      }
    }
    return '[redacted]';
  }

  /// Never log request bodies or responses for owner/payment/OTP endpoints.
  Future<Map<String, dynamic>> userRequest(
    String path, {
    Object? body,
    bool put = false,
    bool trace = false,
  }) async {
    final token = storage.read('authToken');
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token is String && token.trim().isNotEmpty)
        'Authorization': 'Bearer $token',
    };
    final url = Uri.parse(apiBaseUrl + path);
    final method = body == null
        ? 'GET'
        : put
        ? 'PUT'
        : 'POST';
    // Print only sanitized copies. Never include auth headers or raw URLs.
    void report(String event) {
      if (kDebugMode && trace) {
        debugPrint('[Marketplace] $method ${url.path} $event');
      }
    }

    void payload(String label, Object? value) {
      if (!kDebugMode || !trace) return;
      final json = jsonEncode(_marketplaceJson(value));
      // Split large response pages so Android logcat keeps every field.
      for (var start = 0; start < json.length; start += 750) {
        final end = (start + 750).clamp(0, json.length);
        report('$label -> ${json.substring(start, end)}');
      }
    }

    String flag(Object? value) => value is bool ? '$value' : 'unknown';
    final toggle = path == PLAYER_AVAILABILITY && put;
    final setting = toggle && body is Map ? body : null;
    report(
      toggle
          ? 'request sport_id=${setting?["sport_id"]} is_available=${flag(setting?["is_available"])}'
          : 'request',
    );
    if (url.hasQuery && trace && kDebugMode) {
      payload('QUERY', {
        for (final param in url.queryParameters.entries)
          param.key: int.tryParse(param.value) ?? param.value,
      });
    }
    if (body != null) payload('BODY', body);
    try {
      final send = put ? http.put : http.post;
      final response =
          await (body == null
                  ? http.get(url, headers: headers)
                  : send(url, headers: headers, body: jsonEncode(body)))
              .timeout(const Duration(seconds: 20));
      final status = response.statusCode;
      await _handleResponseStatus(status);
      final data = switch (response.body.trim()) {
        '' => null,
        final value => _tryDecode(value),
      };
      final success =
          status >= 200 &&
          status < 300 &&
          data is Map &&
          data['success'] == true;
      final row = toggle && data is Map ? data['data'] : null;
      final confirmed =
          row is Map &&
              row['sport_id']?.toString() == setting?['sport_id']?.toString()
          ? ' is_available=${flag(row["is_available"])}'
          : '';
      final target = toggle ? ' sport_id=${setting?["sport_id"]}' : '';
      report('HTTP $status success=$success$target$confirmed');
      if (data == null && response.body.trim().isNotEmpty) {
        report('RESPONSE -> [unparseable response]');
      } else {
        payload('RESPONSE', data);
      }
      return {
        if (data is Map<String, dynamic>) ...data,
        'httpStatus': status,
        'success': success,
      };
    } catch (e) {
      report('failed ${e.runtimeType}');
      return {
        'success': false,
        'message':
            'Could not reach the server. Refresh to check the latest status.',
      };
    }
  }

  Object? _tryDecode(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }

  /// ================= POST JSON API =================
  Future<dynamic> getTypePostJson(
    String uri,
    Map<String, dynamic> params, {
    bool withStatus = false,
  }) async {
    if (withStatus) return userRequest(uri, body: params, trace: true);
    var authCode = storage.read('authToken');

    var url = apiBaseUrl + uri;

    var request = http.Request('POST', Uri.parse(url));

    Map<String, String> headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authCode != null && authCode.toString().isNotEmpty) {
      headers['Authorization'] = 'Bearer $authCode';
    }

    request.headers.addAll(headers);
    request.body = json.encode(params);

    try {
      http.StreamedResponse response = await request.send();
      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  Future<dynamic> getTypePostListJson(
    String uri,
    List<dynamic> params, {
    bool withStatus = false,
  }) async {
    if (withStatus) return userRequest(uri, body: params, trace: true);
    var authCode = storage.read('authToken');

    var url = apiBaseUrl + uri;

    var request = http.Request('POST', Uri.parse(url));

    Map<String, String> headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authCode != null && authCode.toString().isNotEmpty) {
      headers['Authorization'] = 'Bearer $authCode';
    }

    request.headers.addAll(headers);
    request.body = json.encode(params);

    try {
      http.StreamedResponse response = await request.send();
      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= DELETE API =================
  Future<dynamic> getTypeDelete(String uri) async {
    var authCode = storage.read('authToken');

    var url = apiBaseUrl + uri;

    var request = http.Request('DELETE', Uri.parse(url));

    Map<String, String> headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authCode != null && authCode.toString().isNotEmpty) {
      headers['Authorization'] = 'Bearer $authCode';
    }

    request.headers.addAll(headers);

    try {
      http.StreamedResponse response = await request.send();
      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': jsonResponse.isEmpty ? {} : json.decode(jsonResponse),
        };
      }

      if (jsonResponse.isEmpty) {
        return {'success': true, 'message': 'Success'};
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= PUT JSON API =================
  Future<dynamic> getTypePutJson(
    String uri,
    Map<String, dynamic> params, {
    bool withStatus = false,
  }) async {
    if (withStatus) {
      return userRequest(uri, body: params, put: true, trace: true);
    }
    var authCode = storage.read('authToken');

    var url = apiBaseUrl + uri;

    var request = http.Request('PUT', Uri.parse(url));

    Map<String, String> headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authCode != null && authCode.toString().isNotEmpty) {
      headers['Authorization'] = 'Bearer $authCode';
    }

    request.headers.addAll(headers);
    request.body = json.encode(params);

    try {
      http.StreamedResponse response = await request.send();
      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= GET API =================
  Future<dynamic> getTypeGet(String uri, {bool withStatus = false}) async {
    if (withStatus) return userRequest(uri, trace: true);
    var authCode = storage.read('authToken');

    Map<String, String> headers = {
      'Authorization': 'Bearer $authCode',
      'Content-Type': 'application/json',
    };

    var url = apiBaseUrl + uri;

    var request = http.Request('GET', Uri.parse(url));

    request.headers.addAll(headers);

    try {
      http.StreamedResponse response = await request.send();

      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= GET DIFFERENT BASE URL =================
  Future<dynamic> getTypeGetDiffUrl(String uri) async {
    var authCode = storage.read('authToken');

    Map<String, String> headers = {
      'Authorization': 'Bearer $authCode',
      'Content-Type': 'application/json',
    };

    var url = apiBaseUrl + uri;

    var request = http.Request('GET', Uri.parse(url));

    request.headers.addAll(headers);

    try {
      http.StreamedResponse response = await request.send();

      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= GET API ABSOLUTE URL =================
  Future<dynamic> getTypeGetAbsoluteUrl(String fullUrl) async {
    var authCode = storage.read('authToken');

    Map<String, String> headers = {
      'Authorization': 'Bearer $authCode',
      'Content-Type': 'application/json',
    };

    var request = http.Request('GET', Uri.parse(fullUrl));

    request.headers.addAll(headers);

    try {
      http.StreamedResponse response = await request.send();

      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= POST API ABSOLUTE URL =================
  Future<dynamic> getTypePostAbsoluteUrl(
    String fullUrl, [
    Map<String, dynamic>? params,
  ]) async {
    var authCode = storage.read('authToken');

    var request = http.Request('POST', Uri.parse(fullUrl));

    request.headers.addAll({
      'Authorization': 'Bearer $authCode',
      'Content-Type': 'application/json',
    });
    if (params != null && params.isNotEmpty) {
      request.body = json.encode(params);
    }

    try {
      http.StreamedResponse response = await request.send();

      var jsonResponse = await response.stream.bytesToString();

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        return {
          'session_expired': true,
          'message': 'Session expired',
          'errorRes': json.decode(jsonResponse),
        };
      }

      return json.decode(jsonResponse);
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }

  /// ================= UPLOAD FILE API =================
  Future<dynamic> uploadFile(
    String fullUrl,
    Map<String, String> fields,
    String filePath, {
    String fileField = 'file',
  }) async {
    var authCode = storage.read('authToken');

    var request = http.MultipartRequest('POST', Uri.parse(fullUrl));
    request.fields.addAll(fields);

    if (authCode != null && authCode.toString().isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $authCode';
    }
    request.headers['Accept'] = 'application/json';

    try {
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));

      http.StreamedResponse response = await request.send();
      var jsonResponse = await response.stream.bytesToString();

      if (response.statusCode == 413) {
        return {
          'success': false,
          'message': 'Image is too large. Please select a smaller file.',
        };
      }

      bool isValid = await _handleResponseStatus(response.statusCode);

      if (!isValid) {
        try {
          return {
            'session_expired': true,
            'message': 'Session expired',
            'errorRes': json.decode(jsonResponse),
          };
        } catch (_) {
          return {'success': false, 'message': 'Session expired'};
        }
      }

      try {
        return json.decode(jsonResponse);
      } catch (e) {
        return {
          'success': false,
          'message': 'Server returned an invalid response. Please try again.',
        };
      }
    } on SocketException {
      return {'error': 'No Internet Connection'};
    } catch (e) {
      return {'error': 'Unexpected error: $e'};
    }
  }
}

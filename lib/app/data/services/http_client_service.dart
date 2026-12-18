import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/api_response_model.dart';
import '../models/auth_response_model.dart';
import '../services/storage_service.dart';
import '../../routes/app_routes.dart';

class HttpClientService extends GetxService {
  static HttpClientService get to => Get.find<HttpClientService>();

  final http.Client _client = http.Client();
  Completer<bool>? _refreshCompleter;

  /// Helper to build full Uri
  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    String url = '${ApiConstants.baseUrl}$endpoint';
    if (queryParams != null && queryParams.isNotEmpty) {
      final filteredParams = <String, String>{};
      queryParams.forEach((key, value) {
        if (value != null) {
          filteredParams[key] = value.toString();
        }
      });
      final uri = Uri.parse(url);
      return uri.replace(queryParameters: {
        ...uri.queryParameters,
        ...filteredParams,
      });
    }
    return Uri.parse(url);
  }

  /// Default headers
  Map<String, String> _buildHeaders({
    Map<String, String>? customHeaders,
    bool requiresAuth = true,
  }) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth && Get.isRegistered<StorageService>()) {
      final token = StorageService.to.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    return headers;
  }

  /// GET Request
  Future<ApiResponseModel<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? create,
  }) async {
    return _sendRequest<T>(
      method: 'GET',
      endpoint: endpoint,
      queryParams: queryParams,
      headers: headers,
      requiresAuth: requiresAuth,
      create: create,
    );
  }

  /// POST Request
  Future<ApiResponseModel<T>> post<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? create,
  }) async {
    return _sendRequest<T>(
      method: 'POST',
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      requiresAuth: requiresAuth,
      create: create,
    );
  }

  /// PATCH Request
  Future<ApiResponseModel<T>> patch<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? create,
  }) async {
    return _sendRequest<T>(
      method: 'PATCH',
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      requiresAuth: requiresAuth,
      create: create,
    );
  }

  /// PUT Request
  Future<ApiResponseModel<T>> put<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? create,
  }) async {
    return _sendRequest<T>(
      method: 'PUT',
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      requiresAuth: requiresAuth,
      create: create,
    );
  }

  /// DELETE Request
  Future<ApiResponseModel<T>> delete<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? create,
  }) async {
    return _sendRequest<T>(
      method: 'DELETE',
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      requiresAuth: requiresAuth,
      create: create,
    );
  }

  static const Map<String, String> _extensionMimeTypes = {
    'mp4': 'video/mp4',
    'webm': 'video/webm',
    'mov': 'video/quicktime',
    'avi': 'video/x-msvideo',
    'mkv': 'video/x-matroska',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'gif': 'image/gif',
    'pdf': 'application/pdf',
  };

  static const Set<String> allowedVideoExtensions = {'mp4', 'webm', 'mov', 'avi', 'mkv'};

  static String extractExtension(String filePath) {
    final baseName = filePath.replaceAll(r'\', '/').split('/').last;
    final dotIdx = baseName.lastIndexOf('.');
    if (dotIdx == -1 || dotIdx >= baseName.length - 1) return '';
    return baseName.substring(dotIdx + 1).toLowerCase().trim();
  }

  static bool isSupportedVideoPath(String filePath) {
    final ext = extractExtension(filePath);
    return ext.isEmpty || allowedVideoExtensions.contains(ext);
  }

  static http.MediaType? _resolveMediaType(String filePath, String endpoint) {
    final ext = extractExtension(filePath);
    final mime = _extensionMimeTypes[ext];
    if (mime != null) {
      final parts = mime.split('/');
      return http.MediaType(parts[0], parts[1]);
    }
    if (endpoint == ApiConstants.uploadsVideo && ext.isEmpty) {
      return http.MediaType('video', 'mp4');
    }
    return null;
  }

  /// Multipart File Upload (e.g. POST /uploads, /uploads/video, /uploads/document)
  Future<ApiResponseModel<Map<String, dynamic>>> uploadFile({
    required String filePath,
    String endpoint = ApiConstants.uploads,
    String purpose = 'avatar',
    String fileField = 'file',
    Map<String, String>? additionalFields,
    bool requiresAuth = true,
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final uri = _buildUri(endpoint);
    final request = http.MultipartRequest('POST', uri);

    if (requiresAuth && Get.isRegistered<StorageService>()) {
      final token = StorageService.to.getAccessToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }
    request.headers['Accept'] = 'application/json';

    if (purpose.isNotEmpty) {
      request.fields['purpose'] = purpose;
    }
    if (additionalFields != null) {
      request.fields.addAll(additionalFields);
    }

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return ApiResponseModel.failure(
          message: 'Selected file was not found on device.',
          error: 'FILE_NOT_FOUND',
        );
      }

      final baseName = filePath.replaceAll(r'\', '/').split('/').last;
      final ext = extractExtension(filePath);
      final mediaType = _resolveMediaType(filePath, endpoint);
      final uploadFilename = (endpoint == ApiConstants.uploadsVideo && ext.isEmpty)
          ? '$baseName.mp4'
          : baseName;

      request.files.add(
        await http.MultipartFile.fromPath(
          fileField,
          filePath,
          filename: uploadFilename,
          contentType: mediaType,
        ),
      );

      if (kDebugMode) {
        debugPrint('➡️ [MULTIPART POST] $uri (file: $filePath, field: $fileField, purpose: $purpose, contentType: ${mediaType?.mimeType ?? 'default'})');
      }

      final streamedResponse = await request.send().timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (kDebugMode) {
        debugPrint('⬅️ [${response.statusCode}] $uri');
        debugPrint('📄 Response: ${response.body}');
      }

      dynamic responseJson;
      try {
        responseJson = jsonDecode(response.body);
      } catch (_) {
        responseJson = {'message': response.body};
      }

      Map<String, dynamic> parsedMap = {};
      if (responseJson is Map<String, dynamic>) {
        if (responseJson['data'] is Map<String, dynamic>) {
          parsedMap = responseJson['data'] as Map<String, dynamic>;
        } else if (responseJson['data'] is String) {
          parsedMap = {'url': responseJson['data']};
        } else {
          parsedMap = responseJson;
        }
      } else if (responseJson is Map) {
        parsedMap = Map<String, dynamic>.from(responseJson);
      }

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      return ApiResponseModel<Map<String, dynamic>>(
        success: isSuccess,
        data: parsedMap,
        message: responseJson is Map ? responseJson['message']?.toString() : null,
        statusCode: response.statusCode,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Upload error: $e');
      return ApiResponseModel.failure(
        message: 'Upload failed: ${e.toString()}',
        error: 'UPLOAD_ERROR',
      );
    }
  }

  /// Internal request sender with 401 retry handling
  Future<ApiResponseModel<T>> _sendRequest<T>({
    required String method,
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    bool requiresAuth = true,
    bool isRetry = false,
    T Function(dynamic data)? create,
  }) async {
    final uri = _buildUri(endpoint, queryParams);
    final requestHeaders = _buildHeaders(customHeaders: headers, requiresAuth: requiresAuth);

    if (kDebugMode) {
      debugPrint('➡️ [$method] $uri');
      if (body != null) debugPrint('📦 Body: ${jsonEncode(body)}');
    }

    try {
      http.Response response;
      final encodedBody = body != null ? jsonEncode(body) : null;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await _client
              .get(uri, headers: requestHeaders)
              .timeout(ApiConstants.receiveTimeout);
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConstants.receiveTimeout);
          break;
        case 'PATCH':
          response = await _client
              .patch(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConstants.receiveTimeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConstants.receiveTimeout);
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConstants.receiveTimeout);
          break;
        default:
          throw UnsupportedError('HTTP method $method is not supported.');
      }

      if (kDebugMode) {
        debugPrint('⬅️ [${response.statusCode}] $uri');
        debugPrint('📄 Response: ${response.body}');
      }

      // Check for 401 Unauthorized - handle silent token refresh
      final isAuthCall = endpoint == ApiConstants.refreshToken ||
          endpoint == ApiConstants.loginEmail ||
          endpoint == ApiConstants.loginPhone ||
          endpoint == ApiConstants.verifyOtp;

      if (response.statusCode == 401 && requiresAuth && !isRetry && !isAuthCall) {
        final refreshed = await _handleTokenRefresh();
        if (refreshed) {
          // Retry the original request once with new token
          return await _sendRequest<T>(
            method: method,
            endpoint: endpoint,
            body: body,
            queryParams: queryParams,
            headers: headers,
            requiresAuth: requiresAuth,
            isRetry: true,
            create: create,
          );
        } else {
          // Refresh failed - force logout only if user is logged in and not already on auth screen
          final currentRoute = Get.currentRoute;
          final isAlreadyOnAuthScreen = currentRoute == Routes.LOGIN ||
              currentRoute == Routes.ONBOARDING ||
              currentRoute == Routes.REGISTER;

          if (!isAlreadyOnAuthScreen && Get.isRegistered<StorageService>()) {
            await StorageService.to.clearAuth();
            Get.offAllNamed(Routes.LOGIN);
          }

          return ApiResponseModel.failure(
            message: 'Session expired. Please log in again.',
            error: 'UNAUTHORIZED',
            statusCode: 401,
          );
        }
      }

      // Parse JSON
      dynamic responseJson;
      try {
        responseJson = jsonDecode(response.body);
      } catch (_) {
        responseJson = {'message': response.body};
      }

      if (responseJson is Map<String, dynamic>) {
        return ApiResponseModel<T>.fromJson(
          responseJson,
          create: create,
          statusCode: response.statusCode,
        );
      } else if (responseJson is Map) {
        return ApiResponseModel<T>.fromJson(
          Map<String, dynamic>.from(responseJson),
          create: create,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponseModel<T>(
          success: response.statusCode >= 200 && response.statusCode < 300,
          data: responseJson as T?,
          statusCode: response.statusCode,
        );
      }
    } on SocketException {
      return ApiResponseModel.failure(
        message: 'Cannot connect to server. Please check your network connection.',
        error: 'NETWORK_ERROR',
      );
    } on TimeoutException {
      return ApiResponseModel.failure(
        message: 'Request timed out. Please check your connection and retry.',
        error: 'TIMEOUT_ERROR',
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ [HttpClientService._sendRequest] Unexpected error: $e\n$st');
      }
      return ApiResponseModel.failure(
        message: 'Unexpected error occurred: ${e.toString()}',
        error: 'UNKNOWN_ERROR',
      );
    }
  }

  /// Attempt silent token refresh via POST /auth/refresh with concurrent request queueing
  Future<bool> _handleTokenRefresh() async {
    // If a refresh is already in progress, wait for the same refresh to complete
    if (_refreshCompleter != null) {
      return await _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();

    try {
      if (!Get.isRegistered<StorageService>()) {
        _completeRefresh(false);
        return false;
      }

      final refreshToken = StorageService.to.getRefreshToken();
      if (refreshToken == null || refreshToken.trim().isEmpty) {
        _completeRefresh(false);
        return false;
      }

      final refreshUri = _buildUri(ApiConstants.refreshToken);
      final response = await _client.post(
        refreshUri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'refreshToken': refreshToken.trim(),
          'refresh_token': refreshToken.trim(),
        }),
      ).timeout(ApiConstants.receiveTimeout);

      if (kDebugMode) {
        debugPrint('🔄 [TokenRefresh] HTTP ${response.statusCode}: ${response.body}');
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final data = decoded is Map ? (decoded['data'] ?? decoded) : null;
        if (data is Map) {
          final authData = AuthResponseModel.fromJson(Map<String, dynamic>.from(data));
          final newAccess = authData.accessToken;
          // If backend didn't rotate refreshToken, keep the current valid one
          final newRefresh = (authData.refreshToken != null && authData.refreshToken!.isNotEmpty)
              ? authData.refreshToken!
              : refreshToken.trim();

          if (newAccess != null && newAccess.isNotEmpty) {
            await StorageService.to.saveTokens(
              accessToken: newAccess,
              refreshToken: newRefresh,
            );
            _completeRefresh(true);
            return true;
          }
        }
      }

      _completeRefresh(false);
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to refresh token: $e');
      _completeRefresh(false);
      return false;
    }
  }

  void _completeRefresh(bool result) {
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      _refreshCompleter!.complete(result);
    }
    _refreshCompleter = null;
  }

  /// Resolves a backend file path (e.g. `/uploads/reports/file.csv`) against the backend origin
  Uri resolveBackendFileUri(String pathOrUrl) {
    final trimmed = pathOrUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Uri.parse(trimmed);
    }
    final origin = ApiConstants.baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');
    final cleanOrigin = origin.endsWith('/') ? origin.substring(0, origin.length - 1) : origin;
    final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return Uri.parse('$cleanOrigin$cleanPath');
  }

  /// Authenticated raw file download returning bytes and parsed filename from Content-Disposition.
  /// Set [isApiEndpoint] to true when [pathOrUrl] is a relative `/api/v1` route (e.g. `/edge-devices/:id/report/export`).
  Future<({bool success, Uint8List? bytes, String? filename, String? errorMessage})> downloadBinary(
    String pathOrUrl, {
    bool requiresAuth = true,
    bool isApiEndpoint = false,
    bool isRetry = false,
  }) async {
    try {
      final uri = isApiEndpoint ? _buildUri(pathOrUrl) : resolveBackendFileUri(pathOrUrl);
      final headers = <String, String>{'Accept': '*/*'};
      if (requiresAuth && Get.isRegistered<StorageService>()) {
        final token = StorageService.to.getAccessToken();
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      if (kDebugMode) {
        debugPrint('➡️ [DOWNLOAD GET] $uri');
      }

      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConstants.receiveTimeout);

      if (kDebugMode) {
        debugPrint('⬅️ [${response.statusCode}] $uri (${response.bodyBytes.length} bytes)');
      }

      if (response.statusCode == 401 && requiresAuth && !isRetry) {
        final refreshed = await _handleTokenRefresh();
        if (refreshed) {
          return await downloadBinary(
            pathOrUrl,
            requiresAuth: requiresAuth,
            isApiEndpoint: isApiEndpoint,
            isRetry: true,
          );
        }
        return (
          success: false,
          bytes: null,
          filename: null,
          errorMessage: 'Session expired. Please log in again.',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String? serverMsg;
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) serverMsg = decoded['message']?.toString();
        } catch (_) {}
        return (
          success: false,
          bytes: null,
          filename: null,
          errorMessage: serverMsg ?? 'HTTP ${response.statusCode}',
        );
      }

      String? parsedName;
      final disp = response.headers['content-disposition'] ?? '';
      if (disp.isNotEmpty) {
        final utf8Match = RegExp(r"filename\*=UTF-8''([^;]+)", caseSensitive: false).firstMatch(disp);
        if (utf8Match != null && utf8Match.group(1) != null) {
          parsedName = Uri.decodeComponent(utf8Match.group(1)!).trim();
        } else {
          final plainMatch = RegExp(r'filename="?([^";]+)"?', caseSensitive: false).firstMatch(disp);
          if (plainMatch != null && plainMatch.group(1) != null) {
            parsedName = plainMatch.group(1)!.trim();
          }
        }
      }

      return (
        success: true,
        bytes: response.bodyBytes,
        filename: parsedName,
        errorMessage: null,
      );
    } on SocketException {
      return (
        success: false,
        bytes: null,
        filename: null,
        errorMessage: 'Cannot connect to server. Please check your network connection.',
      );
    } on TimeoutException {
      return (
        success: false,
        bytes: null,
        filename: null,
        errorMessage: 'Request timed out. Please check your connection and retry.',
      );
    } catch (e) {
      return (
        success: false,
        bytes: null,
        filename: null,
        errorMessage: e.toString(),
      );
    }
  }
}

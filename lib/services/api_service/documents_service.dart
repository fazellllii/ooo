import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:my_project/services/api_service/api_endpoints.dart';

class DocumentsService {
  final Dio _dio = Dio();

  // ---------- CONFIG ----------
  // The .env has base URLs like http://IP:port/api (without context-path)
  // We add the context-path here for each service
  // Backend context-paths: /api/s-launching-phase, /api/s-planning-programming-phase, /api/s-following-up-phase

  /// Helper to strip trailing slashes from URLs
  String _stripTrailingSlash(String url) {
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  String get launchingUrl {
    var base = _stripTrailingSlash(ApiEndpoints.launchingServiceBaseUrl);
    print('🔧 [DocumentsService] launchingServiceBaseUrl (raw) = $base');
    // If context-path already present, strip it to avoid duplication
    if (base.endsWith('/s-launching-phase')) {
      print('⚠️ [DocumentsService] Already has context-path, using as-is');
      return base;
    }
    // Remove the context-path if it's in the middle (shouldn't happen but be safe)
    base = base.replaceAll('/s-launching-phase', '');
    final url = '$base/s-launching-phase';
    print('✅ [DocumentsService] launchingUrl = $url');
    return url;
  }

  String get programmingUrl {
    var base = _stripTrailingSlash(ApiEndpoints.programmingServiceBaseUrl);
    print('🔧 [DocumentsService] programmingServiceBaseUrl (raw) = $base');
    if (base.endsWith('/s-planning-programming-phase')) {
      print('⚠️ [DocumentsService] Already has context-path, using as-is');
      return base;
    }
    base = base.replaceAll('/s-planning-programming-phase', '');
    final url = '$base/s-planning-programming-phase';
    print('✅ [DocumentsService] programmingUrl = $url');
    return url;
  }

  String get followingUpUrl {
    var base = _stripTrailingSlash(ApiEndpoints.followingUpServiceBaseUrl);
    print('🔧 [DocumentsService] followingUpServiceBaseUrl (raw) = $base');
    if (base.endsWith('/s-following-up-phase')) {
      print('⚠️ [DocumentsService] Already has context-path, using as-is');
      return base;
    }
    base = base.replaceAll('/s-following-up-phase', '');
    final url = '$base/s-following-up-phase';
    print('✅ [DocumentsService] followingUpUrl = $url');
    return url;
  }

  String get fileBaseUrl => ApiEndpoints.fileBaseUrl;

  final String appName = 'my_project';

  // =========================================================
  // CPS
  // =========================================================

  Future<String?> _getCpsFileName(String lotId) async {
    // Fixed: Use launchingUrl instance variable which already has the correct path
    final String dataUrl = '$launchingUrl/lots/$lotId';
    print('🚀 [CPS] Fetching from: $dataUrl');

    try {
      final response = await _dio.get(dataUrl);
      print('📦 [CPS] Status: ${response.statusCode}');
      print('📦 [CPS] Data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final String? fileName = data['cps'] as String?;
        print('📦 [CPS] cps field value: $fileName');
        if (fileName != null &&
            fileName.isNotEmpty &&
            fileName.toLowerCase() != 'null') {
          return fileName;
        }
      }
      return null;
    } on DioException catch (e) {
      print('❌ [CPS] Error: ${e.response?.statusCode} ${e.message}');
      print('❌ [CPS] Response data: ${e.response?.data}');
      return null;
    }
  }

  Future<String?> getCpsDownloadUrl(String lotId) async {
    print('🚀 [CPS] Getting download URL for lotId: $lotId');
    final fileName = await _getCpsFileName(lotId);
    print('📦 [CPS] Filename result: $fileName');
    if (fileName == null) return null;
    final url = buildDownloadUrl(fileName);
    print('✅ [CPS] Final download URL: $url');
    return url;
  }

  // =========================================================
  // PERMIS DE CONSTRUIRE
  // =========================================================

  Future<String?> getPermitDownloadUrl(String lotId) async {
    print('🚀 [PERMIT] Starting for lotId: $lotId');

    try {
      // Step 1: Get lot to find launchingId
      final String lotUrl = '$launchingUrl/lots/$lotId';
      print('🚀 [PERMIT] Step 1 - Lot URL: $lotUrl');
      final lotResponse = await _dio.get(lotUrl);
      print('📦 [PERMIT] Lot status: ${lotResponse.statusCode}');
      if (lotResponse.statusCode != 200) return null;

      final lotData = lotResponse.data as Map<String, dynamic>;
      final String? launchingId = lotData['launchingId'];
      print('📦 [PERMIT] launchingId: $launchingId');
      if (launchingId == null) return null;

      // Step 2: Get launching to find componentId
      final String launchUrl = '$launchingUrl/launching/$launchingId';
      print('🚀 [PERMIT] Step 2 - Launching URL: $launchUrl');
      final launchResponse = await _dio.get(launchUrl);
      print('📦 [PERMIT] Launching status: ${launchResponse.statusCode}');
      if (launchResponse.statusCode != 200) {
        print('❌ [PERMIT] Launching fetch failed: ${launchResponse.data}');
        return null;
      }

      final launchData = launchResponse.data as Map<String, dynamic>;
      final String? componentId = launchData['componentId'];
      print('📦 [PERMIT] componentId: $componentId');
      if (componentId == null) return null;

      // Step 3: Use the SPECIFIC ENDPOINT provided by the user
      // http://172.16.10.12:8100/api/cp-my-project/programming-phases/get-fileProgramming/{componentId}

      final String permitUrl =
          '${ApiEndpoints.apiBaseUrl}cp-my-project/programming-phases/get-fileProgramming/$componentId';

      print('🚀 [PERMIT] Step 3 - Correct URL: $permitUrl');
      final progResponse = await _dio.get(permitUrl);
      print('📦 [PERMIT] Status: ${progResponse.statusCode}');
      print('📦 [PERMIT] Data: ${progResponse.data}');

      if (progResponse.statusCode != 200) return null;

      // The API likely returns just the filename string or a simple JSON
      String? fileName;
      final dynamic data = progResponse.data;

      if (data is String) {
        fileName = data;
      } else if (data is Map<String, dynamic>) {
        // CORRECT JSON Structure provided by user:
        // { "permit": "filename.pdf", ... }
        if (data['permit'] != null) {
          fileName = data['permit'].toString();
        } else if (data['attachedDocuments'] != null) {
          // Fallback just in case
          fileName = data['attachedDocuments'].toString();
        }
      }

      print('📦 [PERMIT] Decoded fileName: $fileName');

      if (fileName == null ||
          fileName.isEmpty ||
          fileName.toLowerCase() == 'null') {
        print('❌ [PERMIT] Filename is invalid or missing.');
        return null;
      }

      final url = buildDownloadUrl(fileName);
      print('✅ [PERMIT] Final download URL: $url');
      return url;
    } catch (e) {
      print('❌ [PERMIT] Exception: $e');
      return null;
    }
  }

  // =========================================================
  // ORDRES DE SERVICE
  // =========================================================

  Future<List<Map<String, String>>> fetchOsList(String lotId) async {
    debugPrint('🚀 STARTING OS FETCH for Lot: $lotId');
    List<Map<String, String>> osList = [];

    try {
      final String url =
          '$followingUpUrl/following-up/findFollowingUpByLotId/$lotId';
      debugPrint('📡 OS URL = $url');

      final response = await _dio.get(url);
      debugPrint('📦 OS status = ${response.statusCode}');
      debugPrint('📦 OS data   = ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        if (data['followUpDetails'] != null) {
          for (final item in data['followUpDetails']) {
            final map = item as Map<String, dynamic>;
            final String? fileName = map['documentName'] as String?;
            if (fileName == null || fileName.isEmpty) continue;

            String label = 'Document Inconnu';
            if (map['statusOrderService'] != null &&
                map['statusOrderService']['status'] != null) {
              label = map['statusOrderService']['status'] as String;
            } else if (map['type'] != null) {
              label = map['type'] as String;
            }

            osList.add({
              'label': label,
              'fileName': fileName,
              'date': map['dateEffect']?.toString() ?? 'Date inconnue',
            });
          }
        }
      }
    } catch (e) {
      debugPrint('💥 EXCEPTION (OS list): $e');
    }

    debugPrint('✅ Found ${osList.length} OS documents.');
    return osList;
  }

  String buildDownloadUrl(String fileName) {
    return '$fileBaseUrl/api/file/downloadFileSpecific/$appName/$fileName';
  }
}

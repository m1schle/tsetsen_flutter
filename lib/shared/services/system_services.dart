// lib/shared/services/system_services.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'dart:io' show Platform, SocketException, HandshakeException;
import 'package:tsetsen_flutter/app/constants.dart';

class VersionInfo {
  final String latestVersion;
  final String? storeUrl;

  VersionInfo({required this.latestVersion,this.storeUrl,});
}

class SystemService {
  int _platformN() {
    if (kIsWeb) return 2; // Android for web testing
    try {
      if (Platform.isIOS) return 1;
      if (Platform.isAndroid) return 2;
    } catch (_) {}
    return 2;
  }


  Future<VersionInfo> getSystemVersion() async {
    final n = _platformN();
    final uri = Uri.parse('${AppConstants.apiBase}/System/getSystemVersion/$n');

    final headers = {
      'Authorization': 'Bearer ${AppConstants.constantToken}',
      'Accept': 'application/json',
    };

    final res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final ok = body['isSuccess'] == true && (body['errorCode']?.toString() == '200');
    if (!ok) throw Exception('API error: ${body['resultMessage'] ?? 'unknown'}');

    final latest = (n == 1 ? body['versionIos'] : body['versionAndroid'])?.toString();
    final store  = (n == 1 ? body['urlIos']     : body['urlAndroid'])?.toString();

    if (latest == null || latest.isEmpty) {
      throw Exception('Missing version field for n=$n');
    }
    return VersionInfo(latestVersion: latest, storeUrl: store);
  }
}

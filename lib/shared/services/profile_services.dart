import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tsetsen_flutter/app/constants.dart';

class ProfileLinksResponse {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final String linkPrivacy;
  final String linkTerms;
  final String linkAbout;

  ProfileLinksResponse({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    required this.linkPrivacy,
    required this.linkTerms,
    required this.linkAbout,
  });

  factory ProfileLinksResponse.fromJson(Map<String, dynamic> json) {
    return ProfileLinksResponse(
      isSuccess: json['isSuccess'] as bool? ?? false,
      errorCode: json['errorCode']?.toString(),
      resultMessage: json['resultMessage']?.toString(),
      linkPrivacy: json['link_privacy']?.toString() ?? '',
      linkTerms: json['link_terms']?.toString() ?? '',
      linkAbout: json['link_about']?.toString() ?? '',
    );
  }
}

class DeleteProfileResponse {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  DeleteProfileResponse({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
  });

  factory DeleteProfileResponse.fromJson(Map<String, dynamic> json) {
    return DeleteProfileResponse(
      isSuccess: json['isSuccess'] as bool? ?? false,
      errorCode: json['errorCode']?.toString(),
      resultMessage: json['resultMessage']?.toString(),
    );
  }
}

class ProfileApi {
  Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  /// GET privacy/terms/about links
  Future<ProfileLinksResponse> getLinks({required String token}) async {
    // TODO: change endpoint if different
    final uri = Uri.parse('${AppConstants.apiBase}/System/getProfileData');

    final res =
        await http.get(uri, headers: _headers(token)).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    final body = json.decode(res.body) as Map<String, dynamic>;
    final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
    if (!ok) {
      throw Exception(body['resultMessage']?.toString() ?? 'Failed to load links');
    }
    return ProfileLinksResponse.fromJson(body);
  }

  /// DELETE (or POST) profile
  Future<DeleteProfileResponse> deleteProfile({required String token}) async {
    // TODO: change endpoint if different
    final uri = Uri.parse('${AppConstants.apiBase}/System/deleteUserProfile');

    final res = await http.get(uri, headers: _headers(token)).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    final body = json.decode(res.body) as Map<String, dynamic>;
    final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
    if (!ok) {
      throw Exception(body['resultMessage']?.toString() ?? 'Failed to delete profile');
    }
    return DeleteProfileResponse.fromJson(body);
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tsetsen_flutter/app/constants.dart';

class NewsResponse {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final List<NewsItem> news;

  NewsResponse({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    required this.news,
  });

  factory NewsResponse.fromJson(Map<String, dynamic> json) {
    return NewsResponse(
      isSuccess: json['isSuccess'] as bool? ?? false,
      errorCode: json['errorCode'] as String?,
      resultMessage: json['resultMessage'] as String?,
      news: (json['news'] as List<dynamic>? ?? const [])
          .map((e) => NewsItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class NewsItem {
  final int id;
  final String title;
  final String photo;      // full URL or relative (depends on backend)
  final String createdAt;  // e.g. "10/3/2025 6:42:05 PM"
  final String link;       // full article URL

  NewsItem({
    required this.id,
    required this.title,
    required this.photo,
    required this.createdAt,
    required this.link,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      photo: json['photo']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      link: json['link']?.toString() ?? '',
    );
  }
}

class NewsApi {
  Map<String, String> _headersWithUserToken(String token) => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      };

  Future<NewsResponse> getNews({required String userToken}) async {
    // Update the path if your backend uses a different endpoint
    final uri = Uri.parse(
      '${AppConstants.apiBase}/News/getNewsList',
    );

    final res = await http
        .get(uri, headers: _headersWithUserToken(userToken))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
    if (!ok) {
      throw Exception(body['resultMessage']?.toString() ?? 'Failed to load news');
    }

    return NewsResponse.fromJson(body);
  }
}

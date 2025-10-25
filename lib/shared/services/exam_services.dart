// --- Add near the top imports
import 'package:tsetsen_flutter/app/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:tsetsen_flutter/shared/services/question_answer_services.dart';


class ExamResponse {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final String description;
  final int totalQuestion;
  final int totalDurationMinutes;
  final List<Question> list;

  ExamResponse({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    required this.description,
    required this.totalQuestion,
    required this.totalDurationMinutes,
    required this.list,
  });

  factory ExamResponse.fromJson(Map<String, dynamic> json) {
    return ExamResponse(
      isSuccess: json['isSuccess'] == true,
      errorCode: json['errorCode']?.toString(),
      resultMessage: json['resultMessage']?.toString(),
      description: json['description']?.toString() ?? '',
      totalQuestion: int.tryParse(json['total_question']?.toString() ?? '0') ?? 0,
      totalDurationMinutes: int.tryParse(json['total_duration']?.toString() ?? '0') ?? 0,
      list: (json['list'] as List<dynamic>? ?? [])
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// --- Add these methods to QuestionsApi class

extension ExamApi on QuestionsApi {
  Map<String, String> _headersWithUserToken(String token) => {
      'Authorization': 'Bearer $token', // user token after OTP login
      'Accept': 'application/json',
    };
    
  Future<ExamResponse> getExamDataByCourseId({
    required String userToken,
    required String courseId,
  }) async {
    final uri = Uri.parse(
      '${AppConstants.apiBase}/api/Product/getExamDataByCourseId',
    ).replace(queryParameters: {'courseId': courseId});

    final response = await http
        .get(uri, headers: _headersWithUserToken(userToken))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
    final body = json.decode(response.body) as Map<String, dynamic>;
    final data = ExamResponse.fromJson(body);
    if (!data.isSuccess) {
      throw Exception(data.resultMessage ?? 'Failed to load exam data');
    }
    return data;
  }

  Future<void> submitExamHistory({
    required String userToken,
    required int productId,        // courseId as int
    required int totalQuestion,
    required int totalCorrect,
  }) async {
    final uri = Uri.parse(
      '${AppConstants.apiBase}/api/Product/receiveUserExamHistory',
    );

    final payload = {
      'product_id': productId,
      'total_question': totalQuestion,
      'total_correct': totalCorrect,
    };

    final res = await http
        .post(
          uri,
          headers: {
            'Authorization': 'Bearer $userToken',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}

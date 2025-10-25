import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tsetsen_flutter/app/constants.dart';

class QuestionsResponse {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final List<Question> questions;

  QuestionsResponse({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    required this.questions,
  });

  factory QuestionsResponse.fromJson(Map<String, dynamic> json) {
    return QuestionsResponse(
      isSuccess: json['isSuccess'] as bool? ?? false,
      errorCode: json['errorCode'] as String?,
      resultMessage: json['resultMessage'] as String?,
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  get length => null;
}

class Question {
  final String id;
  final String questionText;
  final String questionNumber;
  final String? description;
  final List<Answer> answers;

  Question({
    required this.id,
    required this.questionText,
    required this.questionNumber,
    this.description,
    required this.answers,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String? ?? '',
      questionText: json['question_text'] as String? ?? '',
      questionNumber: json['question_number'] as String? ?? '',
      description: json['description'] as String?,
      answers: (json['answers'] as List<dynamic>? ?? [])
          .map((e) => Answer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Answer {
  final String id;
  final String answerText;
  final String answerLabel;
  final String isCorrect; // API gives "string", we coerce to bool

  Answer({
    required this.id,
    required this.answerText,
    required this.answerLabel,
    required this.isCorrect,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    
    return Answer(
      id: json['id'] as String? ?? '',
      answerText: json['answer_text'] as String? ?? '',
      answerLabel: json['answer_label'] as String? ?? '',
      isCorrect: json['is_correct'] as String? ?? '',
    );
  }
}


class QuestionsApi {
  Map<String, String> _headersWithUserToken(String token) => {
      'Authorization': 'Bearer $token', // user token after OTP login
      'Accept': 'application/json',
    };

    Future<QuestionsResponse> getQuestionsWithAnswers({required String userToken, required String categoryId }) async {
      final uri = Uri.parse('${AppConstants.apiBase}/api/Product/getQuestionsByCategoryId',).replace(queryParameters: {'categoryId': categoryId});

      final response = await http.get(uri, headers: _headersWithUserToken(userToken)).timeout(
              const Duration(seconds: 15),
            );
      
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }

      final body = json.decode(response.body) as Map<String, dynamic>;
      final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
      if (!ok) {
        throw Exception(body['resultMessage']?.toString() ?? 'Failed to load questions');
      }

      return QuestionsResponse.fromJson(body);
  }

  Future<QuestionsResponse> getQuestionsWithAnswers_test({required String userToken, required String categoryId, required String randomCount }) async {
      final uri = Uri.parse('${AppConstants.apiBase}/api/Product/getQuestionsByCategoryIdWithLimitRandom',).replace(queryParameters: {'categoryId': categoryId, 'randomCount': randomCount});

      final response = await http.get(uri, headers: _headersWithUserToken(userToken)).timeout(
              const Duration(seconds: 15),
            );
      
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
      print("aaaaaaaaaaaaaaaa");

      final body = json.decode(response.body) as Map<String, dynamic>;
      final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
      if (!ok) {
        throw Exception(body['resultMessage']?.toString() ?? 'Failed to load questions');
      }

      return QuestionsResponse.fromJson(body);
  }
}

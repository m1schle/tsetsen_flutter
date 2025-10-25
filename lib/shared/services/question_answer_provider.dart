import 'package:flutter/foundation.dart'; // for @immutable (optional)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart' show tokenStorageProvider;
import 'package:tsetsen_flutter/shared/services/question_answer_services.dart';

/// Service provider
final questionWithAnswerProvider = Provider<QuestionsApi>((ref) => QuestionsApi());

/// Normal (non-random) questions by category
final getQuestionsWithAnswerByCategoryId =
    FutureProvider.family<QuestionsResponse, String>((ref, categoryId) async {
  final svc = ref.read(questionWithAnswerProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    return QuestionsResponse(
      isSuccess: false,
      errorCode: 'NO_TOKEN',
      resultMessage: 'Missing auth token',
      questions: const [],
    );
  }

  return svc.getQuestionsWithAnswers(userToken: token, categoryId: categoryId);
});

/// ---------- FIX: make family param value-equal ----------
@immutable
class QuestionParams {
  final String categoryId;
  final String randomCount;

  const QuestionParams(this.categoryId, this.randomCount);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionParams &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          randomCount == other.randomCount;

  @override
  int get hashCode => Object.hash(categoryId, randomCount);

  @override
  String toString() => 'QuestionParams(catId: $categoryId, count: $randomCount)';
}

/// Random questions with limit
final getQuestionsWithAnswerByCategoryId_test =
    FutureProvider.family<QuestionsResponse, QuestionParams>((ref, params) async {
  final svc = ref.read(questionWithAnswerProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    return QuestionsResponse(
      isSuccess: false,
      errorCode: 'NO_TOKEN',
      resultMessage: 'Missing auth token',
      questions: const [],
    );
  }

  return svc.getQuestionsWithAnswers_test(
    userToken: token,
    categoryId: params.categoryId,
    randomCount: params.randomCount,
  );
});

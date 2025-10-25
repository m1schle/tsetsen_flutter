import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:tsetsen_flutter/app/constants.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/test_review.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart' show tokenStorageProvider;

import 'package:tsetsen_flutter/shared/services/question_answer_provider.dart' as qa
    show getQuestionsWithAnswerByCategoryId_test, QuestionParams;
import 'package:tsetsen_flutter/shared/services/question_answer_services.dart'
    show QuestionsResponse, Question, Answer;

/// Arguments passed to the quiz review page
class QuizReviewArgs {
  final List<Question> questions;
  final Map<String, String> selected; // questionId -> selectedAnswerId
  const QuizReviewArgs({required this.questions, required this.selected});
}

class Template01Page03Page extends ConsumerStatefulWidget {
  final String catId;
  final String count; // random count as String

  const Template01Page03Page({
    super.key,
    required this.catId,
    required this.count,
  });

  @override
  ConsumerState<Template01Page03Page> createState() => _Template01Page03PageState();
}

class _Template01Page03PageState extends ConsumerState<Template01Page03Page> {
  final _pageController = PageController();
  int _currentIndex = 0;

  /// questionId -> selectedAnswerId
  final Map<String, String> _selected = {};

  bool _submitting = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Enable Submit when at least one answer is chosen
  bool _anyAnswered(List<Question> qs) {
    for (final q in qs) {
      final pick = _selected[q.id];
      if (pick != null && pick.isNotEmpty) return true;
    }
    return false;
  }

  bool _isCorrectString(String s) {
    final v = s.toLowerCase().trim();
    return v == 'true' || v == '1' || v == 'yes';
  }

  ({int answered, int correct, int wrong, int percent}) _computeStats(List<Question> qs) {
    int answered = 0;
    int correct = 0;
    for (final q in qs) {
      final pick = _selected[q.id];
      if (pick == null || pick.isEmpty) continue;
      answered++;
      final selectedAnswer = q.answers.firstWhere(
        (a) => a.id == pick,
        orElse: () => q.answers.first,
      );
      if (_isCorrectString(selectedAnswer.isCorrect)) correct++;
    }
    final wrong = answered - correct;
    final percent = answered == 0 ? 0 : ((correct / answered) * 100).round();
    return (answered: answered, correct: correct, wrong: wrong, percent: percent);
  }

  Future<void> _showResultDialog({
    required int correct,
    required int wrong,
    required int percent,
    required List<Question> questions,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Results'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Correct: $correct'),
            Text('Wrong: $wrong'),
            const SizedBox(height: 8),
            Text('Score: $percent%'),
          ],
        ),
        actions: [
          // Exit to homepage
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // close dialog
              if (!mounted) return;
              context.goNamed('home');       // <- uses your 'home' named route
              // or: context.go('/home');
            },
            child: const Text('Exit to Home'),
          ),
          // Review quiz
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // close dialog
              if (!mounted) return;
              context.pushNamed(
                TestReviewPage.routeName,     // 'quizReview'
                extra: QuizReviewArgs(
                  questions: questions,
                  selected: Map<String, String>.from(_selected),
                ),
              );
            },
            child: const Text('Review'),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    await ref.refresh(
      qa.getQuestionsWithAnswerByCategoryId_test(
        qa.QuestionParams(widget.catId, widget.count),
      ).future,
    );

    if (!mounted) return;
    setState(() {
      _selected.clear();
      _currentIndex = 0;
    });
    _pageController.jumpToPage(0);
  }

  void _goPrev(int total) {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _goNext(int total) {
    if (_currentIndex < total - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _submit(List<Question> questions) async {
    final token = await ref.read(tokenStorageProvider).read();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auth token missing. Please login again.')),
      );
      return;
    }

    // Build payload: [{question_id, is_correct}, ...]
    final payload = <Map<String, dynamic>>[];
    for (final q in questions) {
      final selectedAnswerId = _selected[q.id];
      if (selectedAnswerId == null) continue;

      final selectedAnswer = q.answers.firstWhere(
        (a) => a.id == selectedAnswerId,
        orElse: () => q.answers.first,
      );

      final isCorrect = _isCorrectString(selectedAnswer.isCorrect);
      final qidAsInt = int.tryParse(q.id);

      payload.add({
        'question_id': qidAsInt ?? q.id, // prefer int when possible
        'is_correct': isCorrect,
      });
    }

    if (payload.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer at least one question.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final uri = Uri.parse(
        // Or use '${AppConstants.apiBase}/api/Product/receiveUserTestHistory'
        'https://tsetsen-mobile-api.gerte.mn/api/Product/receiveUserTestHistory',
      );

      final res = await http
          .post(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}: ${res.body}');
      }

      final stats = _computeStats(questions);
      await _showResultDialog(
        correct: stats.correct,
        wrong: stats.wrong,
        percent: stats.percent,
        questions: questions,
      );
      if (!mounted) return;
      // Do NOT pop the page here—user chooses from dialog.
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncResp = ref.watch(
      qa.getQuestionsWithAnswerByCategoryId_test(
        qa.QuestionParams(widget.catId, widget.count),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Random: ${widget.count} | Cat: ${widget.catId}'),
        actions: [
          asyncResp.maybeWhen(
            data: (resp) {
              final qs = resp.questions;
              final canSubmit = _anyAnswered(qs) && !_submitting;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: canSubmit ? () async => await _submit(qs) : null,
                  child: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit'),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: asyncResp.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => _ErrorView(
          message: 'Failed to load questions.\n$err',
          onRetry: () => ref.refresh(
            qa.getQuestionsWithAnswerByCategoryId_test(
              qa.QuestionParams(widget.catId, widget.count),
            ),
          ),
        ),
        data: (resp) {
          final questions = resp.questions;

          if (questions.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 160),
                  Center(child: Text('No questions returned. Pull to refresh.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: questions.length,
                  onPageChanged: (i) => setState(() => _currentIndex = i),
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final selectedAnswerId = _selected[q.id];

                    return SafeArea(
                      bottom: false,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Question ${index + 1}/${questions.length}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (q.questionNumber.isNotEmpty)
                                  Text('#${q.questionNumber}',
                                      style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Question text
                            Text(
                              q.questionText,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),

                            if ((q.description ?? '').isNotEmpty) ...[
                              Text(q.description!, style: const TextStyle(height: 1.4)),
                              const SizedBox(height: 12),
                            ],
                            const Divider(),

                            // Answers (single-choice)
                            ...q.answers.map((a) {
                              final isSelected = selectedAnswerId == a.id;
                              return Card(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    width: isSelected ? 2 : .8,
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.black54,
                                  ),
                                ),
                                child: ListTile(
                                  leading: Radio<String>(
                                    value: a.id,
                                    groupValue: selectedAnswerId,
                                    onChanged: (val) {
                                      setState(() {
                                        _selected[q.id] = val!;
                                      });
                                    },
                                  ),
                                  title: Text('${a.answerLabel}. ${a.answerText}'),
                                  onTap: () {
                                    setState(() {
                                      _selected[q.id] = a.id;
                                    });
                                  },
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // Prev / Next FABs
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Show left only if not on first question
                      if (_currentIndex > 0)
                        FloatingActionButton.extended(
                          heroTag: 'prevBtn',
                          onPressed: () => _goPrev(questions.length),
                          label: const Text('Өмнөх'),
                          icon: const Icon(Icons.chevron_left),
                        )
                      else
                        const SizedBox.shrink(),

                      // Show right only if not on last question
                      if (_currentIndex < questions.length - 1)
                        FloatingActionButton.extended(
                          heroTag: 'nextBtn',
                          onPressed: () => _goNext(questions.length),
                          label: const Text('Дараах'),
                          icon: const Icon(Icons.chevron_right),
                        )
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/page_03.dart'
    show QuizReviewArgs;

class TestReviewPage extends StatelessWidget {
  static const routeName = 'quizReview';
  static const path = '/quizReview';

  final QuizReviewArgs? args;
  const TestReviewPage({super.key, required this.args});

  bool _truthy(String s) {
    final v = s.toLowerCase().trim();
    return v == 'true' || v == '1' || v == 'yes';
  }

  @override
  Widget build(BuildContext context) {
    if (args == null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // 🔴 removes back arrow
          title: const Text('Review'),
        ),
        body: const Center(child: Text('No data to review')),
      );
    }

    final questions = args!.questions;
    final selected = args!.selected;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // 🔴 removes back arrow
        title: const Text('Quiz Review'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final q = questions[index];
                final pickedId = selected[q.id];
                final answered = pickedId != null && pickedId.isNotEmpty;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                'Q${index + 1}. ${q.questionText}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: answered
                                    ? Colors.blueGrey.withOpacity(0.12)
                                    : Colors.orange.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: answered
                                      ? Colors.blueGrey
                                      : Colors.orange,
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                answered ? 'Answered' : 'Not answered',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: answered
                                      ? Colors.blueGrey.shade800
                                      : Colors.orange.shade800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...q.answers.map((a) {
                          final isPicked = answered && a.id == pickedId;
                          final isCorrect = _truthy(a.isCorrect);

                          Color? tileColor;
                          if (answered) {
                            if (isPicked && isCorrect) {
                              tileColor = Colors.green.withOpacity(0.12);
                            } else if (isPicked && !isCorrect) {
                              tileColor = Colors.red.withOpacity(0.12);
                            }
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: tileColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isPicked
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.black26,
                                width: isPicked ? 1.8 : .8,
                              ),
                            ),
                            child: ListTile(
                              title:
                                  Text('${a.answerLabel}. ${a.answerText}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (answered && isPicked && isCorrect)
                                    const Icon(Icons.check_circle, size: 18),
                                  if (answered && isPicked && !isCorrect)
                                    const Icon(Icons.cancel, size: 18),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ✅ Home button at the bottom
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text('Go Home'),
                onPressed: () {
                  context.goNamed('home'); // << go_router to Home tab
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

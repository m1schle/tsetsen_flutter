import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/question_answer_provider.dart' as qa;
import 'package:tsetsen_flutter/shared/services/question_answer_services.dart';


class Template01Page02Page extends ConsumerStatefulWidget {
  final String catId;
  const Template01Page02Page({super.key, required this.catId});

  @override
  ConsumerState<Template01Page02Page> createState() =>
      _Template01Page02PageState();
}

class _Template01Page02PageState extends ConsumerState<Template01Page02Page> {
  final _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    // re-fetch provider
    await ref.refresh(qa.getQuestionsWithAnswerByCategoryId(widget.catId).future);
    if (!mounted) return;
    setState(() => _currentIndex = 0);
    _pageController.jumpToPage(0);
  }

  bool _isCorrectString(String s) {
    final v = s.toLowerCase();
    return v == 'true' || v == '1' || v == 'yes';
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

  @override
  Widget build(BuildContext context) {
    final asyncResp =
        ref.watch(qa.getQuestionsWithAnswerByCategoryId(widget.catId));

    return Scaffold(
      appBar: AppBar(title: Text('Category: ${widget.catId}, номын тестын дагуу')),
      body: asyncResp.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => _ErrorView(
          message: 'Асуулт ачааллахад алдаа гарлаа.\n$err',
          onRetry: () =>
              ref.refresh(qa.getQuestionsWithAnswerByCategoryId(widget.catId)),
        ),
        data: (resp) {
          // 👇 Unwrap questions from QuestionsResponse
          final questions = resp.questions;

          if (questions.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 160),
                  Center(
                    child: Text(
                      'Асуулт олдсонгүй. Доороос доош татаж шинэчилнэ үү.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Stack(
              children: [
                // Swipeable pages
                PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(), // smoother swipe
                  itemCount: questions.length,
                  onPageChanged: (i) => setState(() => _currentIndex = i),
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    return _QuestionScreen(
                      question: q,
                      index: index,
                      total: questions.length,
                      isCorrectString: _isCorrectString,
                    );
                  },
                ),

                // Optional swipe hint (auto fades)
                const _SwipeHint(),

                // Bottom prev/next controls
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FloatingActionButton.extended(
                        heroTag: 'prevBtn',
                        onPressed:
                            _currentIndex == 0 ? null : () => _goPrev(questions.length),
                        label: const Text('Өмнөх'),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      FloatingActionButton.extended(
                        heroTag: 'nextBtn',
                        onPressed: _currentIndex == questions.length - 1
                            ? null
                            : () => _goNext(questions.length),
                        label: const Text('Дараах'),
                        icon: const Icon(Icons.chevron_right),
                      ),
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

class _QuestionScreen extends StatelessWidget {
  final Question question;
  final int index;
  final int total;
  final bool Function(String) isCorrectString;

  const _QuestionScreen({
    required this.question,
    required this.index,
    required this.total,
    required this.isCorrectString,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: position & number
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Асуулт ${index + 1}/$total',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (question.questionNumber.isNotEmpty)
                  Text('#${question.questionNumber}',
                      style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),

            // Question text
            Text(
              question.questionText,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),

            if ((question.description ?? '').isNotEmpty) ...[
              Text(question.description!, style: const TextStyle(height: 1.4)),
              const SizedBox(height: 12),
            ],

            const Divider(),

            // Answers: correct -> green; wrong -> normal
            ...question.answers.map((a) {
              final isCorrect = isCorrectString(a.isCorrect);
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    width: isCorrect ? 2 : 0.8,
                    color: isCorrect ? Colors.green : Colors.black54,
                  ),
                ),
                child: ListTile(
                  leading: isCorrect
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.radio_button_unchecked),
                  title: Text(
                    '${a.answerLabel}. ${a.answerText}',
                    style: TextStyle(
                      color: isCorrect ? Colors.green : null,
                      fontWeight: isCorrect ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  // No onTap — per your request
                ),
              );
            }),
          ],
        ),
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
            ElevatedButton(onPressed: onRetry, child: const Text('Дахин оролдох')),
          ],
        ),
      ),
    );
  }
}

/// Fades in, then fades out after ~2s to hint swiping
class _SwipeHint extends StatefulWidget {
  const _SwipeHint({super.key});
  @override
  State<_SwipeHint> createState() => _SwipeHintState();
}

class _SwipeHintState extends State<_SwipeHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    lowerBound: 0,
    upperBound: 1,
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _c.reverse();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: true, // let touches pass through
      child: FadeTransition(
        opacity: _c,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 90),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text('Swipe ← → to navigate',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

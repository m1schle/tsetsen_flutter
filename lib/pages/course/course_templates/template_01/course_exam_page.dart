import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/exam_services.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart' show tokenStorageProvider;
import 'package:tsetsen_flutter/shared/services/question_answer_services.dart'
    show Question, QuestionsApi, ExamResponse, Answer;

class ExamArgs {
  final String courseId;            // product_id for submit
  final String courseName;          // for title
  final int durationMinutes;
  final List<Question> questions;

  ExamArgs({
    required this.courseId,
    required this.courseName,
    required this.durationMinutes,
    required this.questions,
  });
}

class CourseExamPage extends ConsumerStatefulWidget {
  final ExamArgs args;
  const CourseExamPage({super.key, required this.args});

  @override
  ConsumerState<CourseExamPage> createState() => _CourseExamPageState();
}

class _CourseExamPageState extends ConsumerState<CourseExamPage> {
  final _pageController = PageController();
  int _currentIndex = 0;
  Timer? _timer;
  late int _secondsLeft;

  final Map<String, String> _selected = {}; // questionId -> answerId
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.args.durationMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 0) {
        t.cancel();
        _autoSubmit();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  String _fmt(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  bool _truthy(String s) {
    final v = s.toLowerCase().trim();
    return v == 'true' || v == '1' || v == 'yes';
  }

  int _countCorrect() {
    int correct = 0;
    for (final q in widget.args.questions) {
      final pick = _selected[q.id];
      if (pick == null) continue;
      final a = q.answers.firstWhere((x) => x.id == pick, orElse: () => q.answers.first);
      if (_truthy(a.isCorrect)) correct++;
    }
    return correct;
  }

  Future<void> _submitExam() async {
    final token = await ref.read(tokenStorageProvider).read();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auth token missing. Please login again.')),
      );
      return;
    }

    final totalCorrect = _countCorrect();
    final totalQuestion = widget.args.questions.length;
    final productId = int.tryParse(widget.args.courseId) ?? 0;

    setState(() => _submitting = true);
    try {
      await QuestionsApi().submitExamHistory(
        userToken: token,
        productId: productId,
        totalQuestion: totalQuestion,
        totalCorrect: totalCorrect,
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Exam submitted'),
          content: Text('Correct: $totalCorrect / $totalQuestion'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                // Back to home or previous screen
                if (!mounted) return;
                Navigator.of(context).pop(); // pop exam page
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _autoSubmit() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Time is up'),
        content: const Text('Submitting your exam automatically.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    await _submitExam();
  }

  void _goPrev() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _goNext() {
    if (_currentIndex < widget.args.questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final qs = widget.args.questions;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.args.courseName} • ${_fmt(_secondsLeft)}'),
        actions: [
          TextButton(
            onPressed: _submitting ? null : _submitExam,
            child: _submitting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Submit'),
          ),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: qs.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (context, index) {
              final q = qs[index];
              final picked = _selected[q.id];

              return SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Question ${index + 1}/${qs.length}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        q.questionText,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      if ((q.description ?? '').isNotEmpty) ...[
                        Text(q.description!, style: const TextStyle(height: 1.4)),
                        const SizedBox(height: 12),
                      ],
                      const Divider(),
                      ...q.answers.map((a) {
                        final isSelected = picked == a.id;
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
                              groupValue: picked,
                              onChanged: (val) => setState(() => _selected[q.id] = val!),
                            ),
                            title: Text('${a.answerLabel}. ${a.answerText}'),
                            onTap: () => setState(() => _selected[q.id] = a.id),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),

          // Prev / Next (hide at ends)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentIndex > 0)
                  FloatingActionButton.extended(
                    heroTag: 'examPrev',
                    onPressed: _goPrev,
                    label: const Text('Өмнөх'),
                    icon: const Icon(Icons.chevron_left),
                  )
                else
                  const SizedBox.shrink(),
                if (_currentIndex < qs.length - 1)
                  FloatingActionButton.extended(
                    heroTag: 'examNext',
                    onPressed: _goNext,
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
  }
}

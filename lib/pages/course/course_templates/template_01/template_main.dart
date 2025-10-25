// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tsetsen_flutter/shared/services/course_services.dart'
    show CourseModel, SubjectNode;

import 'package:tsetsen_flutter/shared/services/course_provider.dart'
    show courseSubjectsProvider;
import 'package:tsetsen_flutter/shared/services/exam_services.dart';

// ---- Exam flow imports ----
import 'package:tsetsen_flutter/shared/services/login_provider.dart'
    show tokenStorageProvider;
import 'package:tsetsen_flutter/shared/services/question_answer_services.dart'
    show QuestionsApi, ExamResponse, Question;
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/course_exam_page.dart'
    show CourseExamPage, ExamArgs;

class Template01 extends ConsumerWidget {
  final CourseModel course;
  const Template01({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(courseSubjectsProvider(course.id));

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text('Failed to load subjects: $e'),
      ),
      data: (res) {
        if (!res.isSuccess) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(res.resultMessage ?? 'Failed to load data'),
          );
        }
        final subjects = res.list;

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          children: [
            _Header(course: course),

            const SizedBox(height: 16),

            if (subjects.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text('No subjects'),
                ),
              )
            else
              ...subjects.map((s) => _SubjectNodeTile(node: s)),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final CourseModel course;
  const _Header({required this.course});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1200)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Adjust to your CourseModel (e.g. course.cover). Using dynamic for flexibility.
    final String? coverUrl = (course as dynamic).photo as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top photo
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: (coverUrl != null && coverUrl.isNotEmpty)
                ? Image.network(coverUrl, fit: BoxFit.cover)
                : Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(Icons.image, size: 48, color: Colors.black38),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),

        // Three buttons (Purchase / Take exam / Show statistics)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Purchase'),
              onPressed: () => _toast(context, 'Purchase: coming soon'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Шалгалт өгөх'),
              onPressed: () => _openExamSheet(context, course),
            ),
            // const SizedBox(height: 10),
            // OutlinedButton.icon(
            //   icon: const Icon(Icons.bar_chart_outlined),
            //   label: const Text('Show statistics'),
            //   onPressed: () => _toast(context, 'Statistics: coming soon'),
            // ),
          ],
        ),

        const SizedBox(height: 8),
        const Divider(height: 24),
        Text(
          'Current quizzes',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

/// Recursive tile for SubjectNode with nested children
class _SubjectNodeTile extends StatelessWidget {
  final SubjectNode node;
  const _SubjectNodeTile({required this.node});

  bool get hasChildren => (node.child != null && node.child!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final questionCount = (node.count != null) ? node.count!.toString() : "";
    if (!hasChildren) {
      return ListTile(
        title: Text('${node.name} - $questionCount'),
        onTap: () {
          _showMainActionsBottomSheet(
            context: context,
            name: node.name,
            catId: node.id,
            maxCount: int.tryParse(node.count!) ?? 0,
          );
        },
      );
    }

    // Expandable branch
    return ExpansionTile(
      title: Text(
        node.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      children: [
        for (final c in node.child!) _SubjectNodeTile(node: c),
      ],
    );
  }
}

/// Main actions bottom sheet (3 buttons) — original navs intact
Future<void> _showMainActionsBottomSheet({
  required BuildContext context,
  required String name,
  required String catId,
  required int maxCount,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.4,
        minChildSize: 0.25,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 1) Хариулт цээжлэх аргачлал
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // close bottom sheet
                      context.pushNamed(
                        'courseTemplate01Page01',
                        pathParameters: {'id': catId},
                      );
                    },
                    child: const Text("Хариулт цээжлэх аргачлал"),
                  ),
                  const SizedBox(height: 12),

                  // 2) Номны дарааллын дагуу тест ажиллах
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.pushNamed(
                        'courseTemplate01Page02',
                        pathParameters: {'id': catId},
                      );
                    },
                    child: const Text("Номны дарааллын дагуу тест ажиллах"),
                  ),
                  const SizedBox(height: 12),

                  // 3) Randomized quiz with count picker
                  ElevatedButton(
                    onPressed: () async {
                      final chosen = await _showQuizCountPicker(
                        context: context,
                        maxCount: maxCount,
                      );
                      if (chosen != null) {
                        Navigator.pop(context);
                        context.pushNamed(
                          'courseTemplate01Page03',
                          pathParameters: {'id': catId, 'count': '$chosen'},
                        );
                      }
                    },
                    child: const Text("Random questions"),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Secondary bottom sheet to pick question count (slider + -/+ buttons)
Future<int?> _showQuizCountPicker({
  required BuildContext context,
  required int maxCount,
}) async {
  // Guard against zero or negative counts
  final safeMax = (maxCount <= 0) ? 1 : maxCount;
  int current = 1;

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Text(
                  'Санамсаргүй тестийн тоо',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '1 - $safeMax',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 16),

                // Current value display
                Text(
                  '$current',
                  style:
                      const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                // Slider
                Slider(
                  value: current.toDouble(),
                  min: 1,
                  max: safeMax.toDouble(),
                  divisions: (safeMax > 1) ? (safeMax - 1) : 1,
                  label: '$current',
                  onChanged: (v) => setState(() => current = v.round()),
                ),

                // - / + row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      icon: const Icon(Icons.remove),
                      onPressed: current > 1
                          ? () => setState(() => current = current - 1)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add),
                      onPressed: current < safeMax
                          ? () => setState(() => current = current + 1)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop<int?>(context, null),
                        child: const Text('Болих'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop<int>(context, current),
                        child: const Text('Эхлэх'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Open exam bottom sheet (fetches API, shows stats, then Start -> Exam page)
Future<void> _openExamSheet(BuildContext context, CourseModel course) async {
  // Need a ref to read token in a non-Consumer widget -> use ProviderScope
  final container = ProviderScope.containerOf(context);
  final token = await container.read(tokenStorageProvider).read();

  if (token == null || token.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please login first.')),
    );
    return;
  }

  ExamResponse exam;
  try {
    exam = await QuestionsApi().getExamDataByCourseId(
      userToken: token,
      courseId: course.id, // Ensure course.id is string; adjust if int: '${course.id}'
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load exam: $e')),
    );
    return;
  }

  if (!context.mounted) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              course.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (exam.description.isNotEmpty)
              Text(exam.description, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'Total questions',
                    value: '${exam.totalQuestion}',
                    icon: Icons.help_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    label: 'Duration (min)',
                    value: '${exam.totalDurationMinutes}',
                    icon: Icons.timer_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start'),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CourseExamPage(
                      args: ExamArgs(
                        courseId: course.id,            // product_id for submit
                        courseName: course.name,
                        durationMinutes: exam.totalDurationMinutes,
                        questions: exam.list,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

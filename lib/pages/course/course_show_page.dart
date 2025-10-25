import 'package:flutter/material.dart';
import 'package:tsetsen_flutter/shared/services/course_services.dart' show CourseModel;
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/template_main.dart';

/// Renders the course page differently depending on course.template.
/// We receive the CourseModel via GoRouter's state.extra.
class CourseShowPage extends StatelessWidget {
  final Object? courseExtra;
  const CourseShowPage({super.key, required this.courseExtra});

  CourseModel get _course {
    if (courseExtra is CourseModel) return courseExtra as CourseModel;
    throw ArgumentError('CourseShowPage requires CourseModel in state.extra');
  }

  @override
  Widget build(BuildContext context) {
    final course = _course;
    final template = (course.template ?? '').trim().toLowerCase();

    Widget body;
    switch (template) {
      case '1':
        body = Template01(course: course);
        break;

      default:
        body = _UnknownTemplateView(course: course);
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(course.name, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
            // Navigator.of(context).pop(); // or context.pop() with GoRouter
          },
        ),
      ),
      body: SafeArea(child: body),
    );
  }
}



/// ----------------------
/// Unknown / fallback
/// ----------------------
class _UnknownTemplateView extends StatelessWidget {
  final CourseModel course;
  const _UnknownTemplateView({required this.course});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Unknown template: "${course.template}"',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text('We will use a generic layout for now.'),
      ],
    );
  }
}



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tsetsen_flutter/shared/services/course_services.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart';
import 'package:tsetsen_flutter/shared/services/course_provider.dart';
    

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedId = ref.watch(selectedCategoryIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Нүүр'),
        actions: [
          
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerLeft, 
              child: Padding(padding: EdgeInsets.only(left: 12, top: 10),
                child: Text('Ангилал',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              )
            ),
            SizedBox(
              height: 54,
              child: categoriesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Failed to load categories: $e'),
                  ),
                ),
                data: (res) {
                  if (!res.isSuccess) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(res.resultMessage ?? 'Could not load categories'),
                      ),
                    );
                  }
                  final cats = res.list;
                  if (cats.isEmpty) {
                    return const Center(child: Text('No categories'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: cats.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final CategoryModel c = cats[index];
                      final bool isSelected = c.id == selectedId;
                      return ChoiceChip(
                        label: Text(
                          c.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: isSelected,
                        onSelected: (_) {
                          ref.read(selectedCategoryIdProvider.notifier).state = c.id;
                        },
                      );
                    },
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // ---------- Courses (vertical) ----------
            Expanded(
              child: Builder(
                builder: (context) {
                  final sel = selectedId;
                  if (sel == null || sel.isEmpty) {
                    return const Center(child: Text('Select a category'));
                  }

                  final coursesAsync = ref.watch(coursesByCategoryProvider(sel));
                  return coursesAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text('Failed to load courses: $e'),
                      ),
                    ),
                    data: (courses) {
                      if (courses.isEmpty) {
                        return const Center(child: Text('No courses'));
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: courses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final course = courses[index];
                          return _CourseTile(course: course);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        )
        )
    );
  }
}

class _CourseTile extends StatelessWidget {
  final CourseModel course;
  const _CourseTile({required this.course});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.symmetric(vertical: 10),
      child: InkWell(
        onTap: () {
          context.pushNamed('course', extra: course);
        },
        borderRadius: BorderRadius.circular(12), // same radius for ripple
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white, 
            border: Border.all(
              color: Colors.indigo, 
              width: 1.0,   
            ),
            borderRadius: BorderRadius.circular(12), 
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
      
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  child: course.photo != null && course.photo!.isNotEmpty
                      ? Image.network(course.photo!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.grey.shade200,
                          child: const Center(child: Icon(Icons.image, size: 28)),
                        ),
                ),
              ),
              SizedBox(height: 10,),
              Text(
                course.name,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,),
              SizedBox(height: 10,),
              Text(
                course.description!,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,),
              SizedBox(height: 30,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // 👈 button left, price right
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      print('Button clicked!');
                    },
                    icon: Text(
                      'Худалдан авах',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    label: Icon(Icons.arrow_forward, size: 20), // 👈 arrow icon
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Text(
                    '₮ ${course.price}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
      
              SizedBox(height: 10,),
            ],
          )
        ),
      ),
    );
  }
}

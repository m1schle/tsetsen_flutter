// lib/shared/services/course_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tsetsen_flutter/shared/services/course_services.dart' show CourseService, CategoryResponseModel, CategoryModel, CourseModel, CourseSubjectsResponseModel;

import 'package:tsetsen_flutter/shared/services/login_provider.dart' show tokenStorageProvider; // uses your existing TokenStorage provider

/// Service provider
final courseServiceProvider = Provider<CourseService>((ref) => CourseService());

/// Currently selected category id on Home screen
final selectedCategoryIdProvider = StateProvider<String?>((ref) => null);

/// Fetch categories (returns full CategoryResponseModel)
final categoriesProvider = FutureProvider<CategoryResponseModel>((ref) async {
  final svc = ref.read(courseServiceProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    // Return a graceful "not authorized" response instead of throwing
    return CategoryResponseModel(
      isSuccess: false,
      errorCode: 'NO_TOKEN',
      resultMessage: 'Missing auth token',
      list: const [],
    );
  }

  final res = await svc.getCategories(token);

  // Auto-select first category only when success and none selected yet
  final selected = ref.read(selectedCategoryIdProvider);
  if (res.isSuccess && (selected == null) && res.list.isNotEmpty) {
    // microtask to avoid setState during build
    Future.microtask(() {
      ref.read(selectedCategoryIdProvider.notifier).state = res.list.first.id;
    });
  }

  return res; // caller can read res.isSuccess / res.resultMessage / res.list
});

/// Courses by category (family)
final coursesByCategoryProvider =
    FutureProvider.family<List<CourseModel>, String>((ref, categoryId) async {
  final svc = ref.read(courseServiceProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    // Return empty list on missing token; UI can show a friendly message
    return const <CourseModel>[];
  }

  return svc.fetchCoursesByCategory(token: token, categoryId: categoryId);
});

/// Fetch subject tree for a given product (course) id.
final courseSubjectsProvider =
    FutureProvider.family<CourseSubjectsResponseModel, String>((ref, productId) async {
  final svc = ref.read(courseServiceProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    return CourseSubjectsResponseModel(
      isSuccess: false,
      errorCode: 'NO_TOKEN',
      resultMessage: 'Missing auth token',
      product: null,
      list: const [],
    );
  }

  return svc.fetchCourseSubjects(token: token, productId: productId);
});


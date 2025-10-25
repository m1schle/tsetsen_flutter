import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tsetsen_flutter/app/constants.dart';

/// --------------------
/// Models
/// --------------------
class CategoryModel {
  final String id;
  final String name;
  final int? ordering;

  CategoryModel({
    required this.id,
    required this.name,
    this.ordering,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> j) {
    final rawOrdering = j['ordering'];
    final parsedOrdering = rawOrdering is int
        ? rawOrdering
        : int.tryParse(rawOrdering?.toString() ?? '');

    return CategoryModel(
      id: j['id']?.toString() ?? '',
      name: j['name']?.toString() ?? '',
      ordering: parsedOrdering,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ordering': ordering,
      };

  @override
  String toString() =>
      'CategoryModel(id:$id, name:$name, ordering:$ordering)';
}

class CategoryResponseModel {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final List<CategoryModel> list;

  CategoryResponseModel({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    required this.list,
  });

  @override
  String toString() =>
      'CategoryResponseModel(isSuccess:$isSuccess, errorCode:$errorCode, '
      'resultMessage:$resultMessage, list:$list)';
}


class CourseModel {
  final String id;
  final String name;
  final String? ordering;
  final String? mainCategoryId;
  final String? photo;
  final String? price;
  final String? template;
  final String? description;

  CourseModel({
    required this.id,
    required this.name,
    this.ordering,
    this.mainCategoryId,
    this.photo,
    this.price,
    this.template,
    this.description,
  });

  factory CourseModel.fromJson(Map<String, dynamic> j) => CourseModel(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        ordering: j['ordering']?.toString(),
        mainCategoryId: j['main_category_id']?.toString(),
        photo: j['photo']?.toString(),
        price: j['price']?.toString(),
        template: j['template']?.toString(),
        description: j['description']?.toString(),
      );

  @override
  String toString() =>
      'CourseModel(id:$id, name:$name, ordering:$ordering, mainCategoryId:$mainCategoryId, price:$price, template:$template), template:$description)';
}

// ===== Subject tree models (for Template 01) =====
class SubjectNode {
  final String id;
  final String name;
  final int? ordering;
  final String? count;
  final List<SubjectNode>? child;

  SubjectNode({
    required this.id,
    required this.name,
    this.ordering,
    this.count,
    this.child,
  });

  factory SubjectNode.fromJson(Map<String, dynamic> j) {
    final rawOrdering = j['ordering'];
    final parsedOrdering = rawOrdering is int
        ? rawOrdering
        : int.tryParse(rawOrdering?.toString() ?? '');

    final rawChild = j['child'];
    List<SubjectNode>? children;
    if (rawChild is List) {
      children = rawChild
          .map((e) => SubjectNode.fromJson(e as Map<String, dynamic>))
          .toList();
      // sort children by ordering if present
      children.sort((a, b) => (a.ordering ?? 1 << 30).compareTo(b.ordering ?? 1 << 30));
    } else if (rawChild == null) {
      children = null;
    } else {
      children = const [];
    }

    return SubjectNode(
      id: j['id']?.toString() ?? '',
      name: j['name']?.toString() ?? '',
      ordering: parsedOrdering,
      count: j['count']?.toString() ?? '',
      child: children,
    );
  }

  @override
  String toString() =>
      'SubjectNode(id:$id, name:$name, ordering:$ordering, count:$count, childLen:${child?.length ?? 0})';
}

class CourseSubjectsResponseModel {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final CourseModel? product;           // the course itself (from "product")
  final List<SubjectNode> list;         // subject tree (from "list")

  CourseSubjectsResponseModel({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    required this.product,
    required this.list,
  });

  @override
  String toString() =>
      'CourseSubjectsResponseModel(isSuccess:$isSuccess, errorCode:$errorCode, resultMessage:$resultMessage, product:$product, listLen:${list.length})';
}



/// --------------------
/// Service
/// --------------------
class CourseService {
  Map<String, String> _headersWithUserToken(String token) => {
      'Authorization': 'Bearer $token', // user token after OTP login
      'Accept': 'application/json',
    };

  Future<CategoryResponseModel> getCategories(String userToken) async {
    final url = Uri.parse('${AppConstants.apiBase}/api/Product/getMainCategoryLists');

    final response = await http
        .get(url, headers: _headersWithUserToken(userToken))
        .timeout(const Duration(seconds: 15));

    // StatusCode шалгах
    if (response.statusCode != 200) {
      return CategoryResponseModel(
        isSuccess: false,
        errorCode: response.statusCode.toString(),
        resultMessage: 'HTTP ${response.statusCode}: ${response.body}',
        list: const [],
      );
    }

    final body = json.decode(response.body) as Map<String, dynamic>;

    final bool isSuccess = body['isSuccess'] == true;
    final String? errorCode = body['errorCode']?.toString();
    final String? resultMessage = body['resultMessage']?.toString();

    // Map JSON list -> List<CategoryModel>
    final List lists = (body['list'] as List?) ?? const [];
    final List<CategoryModel> categoryList = lists
      .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
      .toList();

    if(isSuccess == true)
    {
      return CategoryResponseModel(
        isSuccess: isSuccess,
        errorCode: errorCode,
        resultMessage: resultMessage,
        list: categoryList,
      );
    }
    else
    {
      return CategoryResponseModel(
        isSuccess: false,
        errorCode: errorCode,
        resultMessage: resultMessage,
        list: [],
      );
    }

  }

  /// Courses by categoryId: returns { isSuccess, errorCode, resultMessage, list: [...] }
  Future<List<CourseModel>> fetchCoursesByCategory({required String token, required String categoryId, }) async 
  {
    final uri = Uri.parse(
        '${AppConstants.apiBase}/api/Product/getProductListsByCat',
      ).replace(queryParameters: {'categoryId': categoryId});

    final res =
        await http.get(uri, headers: _headersWithUserToken(token)).timeout(
              const Duration(seconds: 15),
            );

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
    if (!ok) {
      throw Exception(body['resultMessage']?.toString() ?? 'Failed to load courses');
    }

    final List list = (body['list'] as List?) ?? const [];
    return list.map((e) => CourseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  // inside class CourseService
Future<CourseSubjectsResponseModel> fetchCourseSubjects({
    required String token,
    required String productId,
  }) async {
    final uri = Uri.parse(
      '${AppConstants.apiBase}/api/Product/getProductShow',
    ).replace(queryParameters: {'productId': productId});

    final res = await http
        .get(uri, headers: _headersWithUserToken(token))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) {
      return CourseSubjectsResponseModel(
        isSuccess: false,
        errorCode: res.statusCode.toString(),
        resultMessage: 'HTTP ${res.statusCode}: ${res.body}',
        product: null,
        list: const [],
      );
    }

    Map<String, dynamic> body;
    try {
      body = json.decode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return CourseSubjectsResponseModel(
        isSuccess: false,
        errorCode: 'PARSE_ERROR',
        resultMessage: 'Invalid JSON from server',
        product: null,
        list: const [],
      );
    }

    final ok = body['isSuccess'] == true || body['errorCode']?.toString() == '200';
    final errorCode = body['errorCode']?.toString();
    final resultMessage = body['resultMessage']?.toString();

    // product → CourseModel
    CourseModel? product;
    if (body['product'] is Map<String, dynamic>) {
      product = CourseModel.fromJson(body['product'] as Map<String, dynamic>);
    }

    // list → List<SubjectNode>
    final List raw = (body['list'] as List?) ?? const [];
    final subjects = raw
        .map((e) => SubjectNode.fromJson(e as Map<String, dynamic>))
        .toList();

    // sort top-level by ordering if present
    subjects.sort((a, b) => (a.ordering ?? 1 << 30).compareTo(b.ordering ?? 1 << 30));

    return CourseSubjectsResponseModel(
      isSuccess: ok,
      errorCode: errorCode,
      resultMessage: resultMessage,
      product: product,
      list: subjects,
    );
  }

}
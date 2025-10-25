import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart' show tokenStorageProvider;
import 'package:tsetsen_flutter/shared/services/news_services.dart';

final newsApiProvider = Provider<NewsApi>((ref) => NewsApi());

final newsListProvider = FutureProvider<NewsResponse>((ref) async {
  final svc = ref.read(newsApiProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    return NewsResponse(
      isSuccess: false,
      errorCode: 'NO_TOKEN',
      resultMessage: 'Missing auth token',
      news: const [],
    );
  }

  return svc.getNews(userToken: token);
});

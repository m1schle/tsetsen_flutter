import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/app/theme.dart';
import 'package:tsetsen_flutter/app/router.dart';
import 'package:tsetsen_flutter/app/constants.dart';

class TsetsenApp extends ConsumerWidget {
  const TsetsenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}

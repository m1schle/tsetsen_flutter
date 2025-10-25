import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/system_services.dart';

final systemServiceProvider = Provider<SystemService>((ref) => SystemService());

final latestVersionProvider = FutureProvider<VersionInfo>((ref) async {
  final service = ref.read(systemServiceProvider);
  return service.getSystemVersion();
});



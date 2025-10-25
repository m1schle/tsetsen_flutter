import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart' show tokenStorageProvider;
import 'package:tsetsen_flutter/shared/services/profile_services.dart';

/// Replace with your real user source if you have one
@immutable
class CurrentUser {
  final String userId;
  final String mobile;
  final String photoUrl;
  const CurrentUser({required this.userId, required this.mobile, required this.photoUrl});
}

/// If you already keep user info elsewhere, wire this provider to that.
final currentUserProvider = Provider<CurrentUser>((ref) {
  // TODO: inject real user info; placeholders for now
  return const CurrentUser(userId: '—', mobile: '—', photoUrl: '');
});

final profileApiProvider = Provider<ProfileApi>((ref) => ProfileApi());

final profileLinksProvider = FutureProvider<ProfileLinksResponse>((ref) async {
  final api = ref.read(profileApiProvider);
  final storage = ref.read(tokenStorageProvider);
  final token = await storage.read();

  if (token == null || token.isEmpty) {
    return ProfileLinksResponse(
      isSuccess: false,
      errorCode: 'NO_TOKEN',
      resultMessage: 'Missing auth token',
      linkPrivacy: '',
      linkTerms: '',
      linkAbout: '',
    );
  }
  return api.getLinks(token: token);
});

/// Callable from UI to delete account
final deleteProfileControllerProvider =
    Provider<Future<DeleteProfileResponse> Function()>((ref) {
  return () async {
    final api = ref.read(profileApiProvider);
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.read();
    if (token == null || token.isEmpty) {
      throw Exception('Missing auth token');
    }
    return api.deleteProfile(token: token);
  };
});

/// Logout helper
final logoutControllerProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final storage = ref.read(tokenStorageProvider);
    await storage.clear(); // or clear()
  };
});

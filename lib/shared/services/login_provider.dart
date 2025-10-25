import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tsetsen_flutter/shared/services/login_services.dart';
import 'package:tsetsen_flutter/shared/services/token_storage.dart';

final authServiceProvider = Provider<LoginService>((ref) => LoginService());
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());


/// Send OTP command
final sendOtpControllerProvider = AutoDisposeAsyncNotifierProvider<
    SendOtpController, void>(SendOtpController.new);

class SendOtpController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {
    // no-op
  }

  Future<String?> sendOtp(String phone) async {
    state = const AsyncLoading();
    final auth = ref.read(authServiceProvider);
    final res = await auth.sendOtp(phone: phone);
    if (!res.isSuccess) {
      state = AsyncError(res.resultMessage ?? 'Failed', StackTrace.current);
      return res.resultMessage;
    }
    state = const AsyncData(null);
    return null; // null means success
  }
}

/// Verify OTP command (returns token on success and saves it)
final verifyOtpControllerProvider = AutoDisposeAsyncNotifierProvider<
    VerifyOtpController, void>(VerifyOtpController.new);

class VerifyOtpController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<String?> verify(String phone, String code) async {
    state = const AsyncLoading();
    final auth = ref.read(authServiceProvider);
    final store = ref.read(tokenStorageProvider);

    final res = await auth.verifyOtp(phone: phone, code: code);
    if (!res.isSuccess || (res.token == null)) {
      state = AsyncError(res.resultMessage ?? 'Invalid OTP', StackTrace.current);
      return res.resultMessage ?? 'Invalid OTP';
    }

    await store.save(res.token!);
    state = const AsyncData(null);
    return null; // success
  }
}

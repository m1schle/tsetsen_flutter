import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tsetsen_flutter/app/constants.dart';

class LoginResponseModel<T> {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  LoginResponseModel({required this.isSuccess, this.errorCode, this.resultMessage});
}

class OtpVerifyResponseModel {
  final bool isSuccess;
  final String? errorCode;
  final String? resultMessage;
  final bool? isNew;
  final String? token;
  final String? userId;

  OtpVerifyResponseModel({
    required this.isSuccess,
    this.errorCode,
    this.resultMessage,
    this.isNew,
    this.token,
    this.userId,
  });

  @override
  String toString() =>
      'OtpVerifyResponseModel(isSuccess: $isSuccess, errorCode: $errorCode, '
      'resultMessage: $resultMessage, isNew: $isNew, token: $token, userId: $userId)';
}

class LoginService {
  
  Map<String, String> _headersWithConstantToken() => {
    'Authorization': 'Bearer ${AppConstants.constantToken}',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<LoginResponseModel<void>> sendOtp({required String phone}) async {
    final uri = Uri.parse('${AppConstants.apiBase}/api/Otp/sendOTP/$phone');

    final headers = {
      'Authorization': 'Bearer ${AppConstants.constantToken}',
      'Accept': 'application/json',
    };

    final res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final isSuccess = body['isSuccess'] == true && (body['errorCode']?.toString() == '200');

    if(isSuccess == true)
    {
        final msg = body['resultMessage']?.toString();
        final errorCode = body['errorCode']?.toString();

        return LoginResponseModel<void>(isSuccess: isSuccess, resultMessage: msg, errorCode: errorCode);
    }
    else
    {
        final msg = body['resultMessage']?.toString();
        final errorCode = body['errorCode']?.toString();

        return LoginResponseModel<void>(isSuccess: isSuccess, resultMessage: msg, errorCode: errorCode);
    }
  }

  Future<OtpVerifyResponseModel> verifyOtp({required String phone, required String code}) async {
    final uri = Uri.parse('${AppConstants.apiBase}/api/Otp/receiveOTP?phone=$phone&code=$code',);

    final headers = {
      'Authorization': 'Bearer ${AppConstants.constantToken}',
      'Accept': 'application/json',
    };

    final res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final body = json.decode(res.body) as Map<String, dynamic>;
    final isSuccess = body['isSuccess'] == true && (body['errorCode']?.toString() == '200');

    if(isSuccess == true)
    {
        final msg = body['resultMessage']?.toString();
        final errorCode = body['errorCode']?.toString();
        final token = body['token']?.toString();
        final userId = body['userId']?.toString();

        return OtpVerifyResponseModel(isSuccess: isSuccess, resultMessage: msg, errorCode: errorCode, isNew: body['isNew'], token: token, userId: userId);
    }
    else
    {
        final msg = body['resultMessage']?.toString();
        final errorCode = body['errorCode']?.toString();

        return OtpVerifyResponseModel(isSuccess: false, resultMessage: msg, errorCode: errorCode, isNew: false, token: null, userId: null);
    }
  }

}

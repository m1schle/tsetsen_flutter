import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _errorMessage;



  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();

    final form = _formKey.currentState;
    if (form == null) return;
    if (!form.validate()) return;

    final phone = _controller.text.trim();

    final error = await ref.read(sendOtpControllerProvider.notifier).sendOtp(phone);

    if (!mounted) return;

    if (error == null) {
      setState(() => _errorMessage = null);
      context.goNamed('otp', queryParameters: {'phone': phone});
    } else {
      // isSuccess == false
      setState(() => _errorMessage = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sending = ref.watch(sendOtpControllerProvider).isLoading;

    return Scaffold(
      // appBar: AppBar(title: const Text('Login page')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey, // <-- IMPORTANT
            child: Column(
              children: [
                Image.asset(
                  'assets/tsetsen_logo.png',
                  width: 250,
                  height: 250,
                  fit: BoxFit.cover,
                ),
                Text("Цахим сорил сургалтын төв"),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _controller, // <-- IMPORTANT
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Гар утасны дугаар',
                    hintText: 'жишээ 99112233',
                    border: OutlineInputBorder(),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, 
                    LengthLimitingTextInputFormatter(8),
                  ],
                  validator: (v) {
                    final s = (v ?? '').trim();
                    if (s.isEmpty) return 'Та гар утасны дугаараа оруулна уу';
                    if (s.length != 8) return 'Гар утасны дугаар 8 оронтой байхыг анхаарна уу';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0055D1), // button color
                      foregroundColor: Colors.white, // text/icon color
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8), // rounded corners
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14), // height padding
                    ),
                    onPressed: sending ? null : _sendOtp,
                    child: sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Нэвтрэх',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                          ),
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

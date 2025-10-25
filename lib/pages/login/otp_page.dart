import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tsetsen_flutter/shared/services/login_provider.dart';

class OtpPage extends ConsumerStatefulWidget {
  final String phone;
  const OtpPage({super.key, required this.phone});

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _codeCtl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeCtl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final code = _codeCtl.text.trim();

    final error = await ref.read(verifyOtpControllerProvider.notifier)
        .verify(widget.phone, code);

    if (error == null) {
      if (!mounted) return;
      context.go('/home');
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final verifying = ref.watch(verifyOtpControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Мессеж баталгаажуулалт')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Center(
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(10), 
                    child: Text('Таны ${widget.phone} дугаарт илгээгдсэн нэг удаагын нууц кодыг оруулна уу',style: Theme.of(context).textTheme.bodyMedium)
                    )
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _codeCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Баталгаажуулах код',
                    // hintText: '4 оронтой код',
                    border: OutlineInputBorder(),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, 
                  ],
                  validator: (v) {
                    final s = (v ?? '').trim();
                    if (s.isEmpty) return 'Баталгаажуулах код оруулна уу';
                    if (s.length < 4) return '';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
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
                    onPressed: verifying ? null : _verify,
                    child: verifying
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Баталгаажуулах',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                          ),
                  ),
                ),
                // SizedBox(
                //   width: double.infinity,
                //   child: ElevatedButton(
                //     onPressed: verifying ? null : _verify,
                //     child: verifying
                //         ? const SizedBox(
                //             width: 18, height: 18,
                //             child: CircularProgressIndicator(strokeWidth: 2),
                //           )
                //         : const Text('Verify'),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

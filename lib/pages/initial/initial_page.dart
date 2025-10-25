import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:tsetsen_flutter/app/constants.dart';
import 'package:tsetsen_flutter/shared/services/system_provider.dart';
import 'package:tsetsen_flutter/shared/utils/versioning.dart';

class InitialPage extends ConsumerStatefulWidget {
  const InitialPage({super.key});
  @override
  ConsumerState<InitialPage> createState() => _InitialPageState();
}

class _InitialPageState extends ConsumerState<InitialPage> {
  bool _dialogOpen = false;

  Future<void> _openUpdateUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  void _showRetryDialog(Object error) {
    if (_dialogOpen) return;
    _dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: const Text('Version check failed'),
          content: Text('$error'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _dialogOpen = false;
                ref.refresh(latestVersionProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showForceDialog(String latest, String? storeUrl) {
    if (_dialogOpen) return;
    _dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => WillPopScope(
        onWillPop: () async => false, // block back
        child: AlertDialog(
          title: const Text('Update required'),
          content: Text(
            'A newer version is available.\n\n'
            'Current: ${AppConstants.version}\n'
            'Latest:  $latest\n\n'
            'Please update to continue.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => _openUpdateUrl(storeUrl),
              child: const Text('Update now'),
            ),
          ],
        ),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final latestAsync = ref.watch(latestVersionProvider);

    latestAsync.when(
      data: (info) {
        // Compare API version vs local static version
        final comparedStatus = compareSemver(AppConstants.version, info.latestVersion);
        
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (comparedStatus >= 0) {
            context.go('/login');
          } else {
            _showForceDialog(info.latestVersion, info.storeUrl);
          }
        });
      },
      error: (e, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showRetryDialog(e);
        });
      },
      loading: () {}, // keep showing static layout
    );

    // Your approved layout: logo + slogan centered; version at bottom center
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    // Replace with Image.asset('assets/logo.png', width: 140)
                    Text('LOGO', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w700)),
                    SizedBox(height: 12),
                    Text(AppConstants.slogan, textAlign: TextAlign.center, style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'system version ${AppConstants.version}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black.withOpacity(0.6)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

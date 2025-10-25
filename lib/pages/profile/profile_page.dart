import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tsetsen_flutter/shared/services/profile_provider.dart'
    show currentUserProvider, profileLinksProvider, deleteProfileControllerProvider, logoutControllerProvider;

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final linksAsync = ref.watch(profileLinksProvider);

    Future<void> _openWeb(String title, String url) async {
      // You preferred pathParameters → encode URL
      context.pushNamed(
        'newsWebView',
        pathParameters: {
          'title': title,
          'url': Uri.encodeComponent(url),
        },
      );
    }

    Future<void> _confirmDelete() async {
      final decision = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Профайл устгах уу?'),
          content: const Text('Энэ үйлдлийг буцаах боломжгүй. Та итгэлтэй байна уу?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Үгүй')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Тийм')),
          ],
        ),
      );
      if (decision != true) return;

      try {
        final deleteProfile = ref.read(deleteProfileControllerProvider);
        final resp = await deleteProfile();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.resultMessage ?? 'Амжилттай устгалаа')),
          );
        }
        // Logout after delete
        final logout = ref.read(logoutControllerProvider);
        await logout();
        if (context.mounted) context.go('/login'); // change to your login route
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Алдаа: $e')));
        }
      }
    }

    Future<void> _logout() async {
      final logout = ref.read(logoutControllerProvider);
      await logout();
      if (context.mounted) context.go('/login'); // change to your login route
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: linksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text('Мэдээлэл ачааллахад алдаа гарлаа.\n$err', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ref.refresh(profileLinksProvider),
                  child: const Text('Дахин оролдох'),
                ),
              ],
            ),
          ),
        ),
        data: (links) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundImage: user.photoUrl.isNotEmpty ? NetworkImage(user.photoUrl) : null,
                    child: user.photoUrl.isEmpty ? const Icon(Icons.person, size: 36) : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _kv('User ID', user.userId),
                        const SizedBox(height: 6),
                        _kv('Mobile', user.mobile),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Text('Links', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policys'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: links.linkPrivacy.isEmpty
                          ? null
                          : () => _openWeb('Privacy Policy', links.linkPrivacy),
                    ),
                    const Divider(height: 0),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Terms & Conditions'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap:
                          links.linkTerms.isEmpty ? null : () => _openWeb('Terms & Conditions', links.linkTerms),
                    ),
                    const Divider(height: 0),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('About'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: links.linkAbout.isEmpty ? null : () => _openWeb('About', links.linkAbout),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const Text('Account', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),

              // Logout
              ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Гарах'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
              ),
              const SizedBox(height: 12),

              // Delete profile
              OutlinedButton.icon(
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete_forever, color: Colors.red),
                label: const Text('Профайл устгах', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size.fromHeight(44),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kv(String k, String v) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black87),
        children: [
          TextSpan(text: '$k: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(text: v.isEmpty ? '—' : v),
        ],
      ),
    );
  }
}

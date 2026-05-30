import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback onLanguageChanged;
  const SettingsPage({super.key, required this.onLanguageChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late String _selectedLang;
  bool _signingIn = false;

  @override
  void initState() {
    super.initState();
    _selectedLang = AppStrings.currentLang;
  }

  void _changeLang(String lang) async {
    await AppStrings.setLanguage(lang);
    setState(() => _selectedLang = lang);
    widget.onLanguageChanged();
  }

  void _signIn() async {
    if (!AuthService.isFirebaseReady) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Firebase not configured yet. Run: flutterfire configure')),
      );
      return;
    }
    setState(() => _signingIn = true);
    final user = await AuthService.signInWithGoogle();
    setState(() => _signingIn = false);
    if (user == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in cancelled or failed')),
      );
    }
  }

  void _signOut() async {
    await AuthService.signOut();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.settings)),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // Account section
          _sectionHeader(AppStrings.currentLang == 'id' ? 'Akun' : 'Account'),
          if (user != null)
            ListTile(
              leading: CircleAvatar(
                backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                child: user.photoURL == null ? const Icon(Icons.person) : null,
              ),
              title: Text(user.displayName ?? 'User'),
              subtitle: Text(user.email ?? ''),
              trailing: TextButton(onPressed: _signOut, child: const Text('Logout')),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: OutlinedButton.icon(
                onPressed: _signingIn ? null : _signIn,
                icon: _signingIn
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.login),
                label: Text(_signingIn ? 'Signing in...' : 'Sign in with Google'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          if (user == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppStrings.currentLang == 'id'
                    ? 'Login opsional. App tetap bisa dipakai tanpa login.'
                    : 'Login is optional. App works without signing in.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
          const Divider(height: 32),

          // Language section
          _sectionHeader(AppStrings.language),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('English'),
            trailing: _selectedLang == 'en' ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
            onTap: () => _changeLang('en'),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Bahasa Indonesia'),
            trailing: _selectedLang == 'id' ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
            onTap: () => _changeLang('id'),
          ),
          const Divider(height: 32),

          // About section
          _sectionHeader(AppStrings.about),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Org Chart Builder'),
            subtitle: Text('${AppStrings.version} 1.0.0'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
 
import '../../services/auth_service.dart';
import '../auth/auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  String _email = '';
  bool _editing = false;
  bool _saving = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final u = FirebaseAuth.instance.currentUser;
    _email = u?.email ?? '';
    _fetchProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u != null) {
      final data = await AuthService().getUserProfile(u.uid);
      final name = (data?['name'] as String?) ?? (u.displayName ?? '');
      _nameController.text = name;
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await AuthService().updateDisplayName(_nameController.text.trim());
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Display name updated')));
      setState(() { _editing = false; });
    }
  }

  Future<void> _updatePassword() async {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    final current = TextEditingController();
    final next = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Update Password'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Email: $email'),
          const SizedBox(height: 8),
          TextField(controller: current, obscureText: true, decoration: const InputDecoration(labelText: 'Current Password')),
          const SizedBox(height: 8),
          TextField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: 'New Password')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () async {
            try {
              final u = FirebaseAuth.instance.currentUser;
              if (u == null || u.email == null) throw 'Not signed in';
              final cred = EmailAuthProvider.credential(email: u.email!, password: current.text.trim());
              await u.reauthenticateWithCredential(cred);
              await u.updatePassword(next.text.trim());
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated')));
              }
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
            }
          }, child: const Text('Update')),
        ],
      ),
    );
    current.dispose();
    next.dispose();
  }

  Future<void> _logout() async {
    await AuthService().signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = _nameController.text.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(radius: 32, backgroundColor: Colors.green.shade200, child: Text(((display.isNotEmpty ? display : _email).isNotEmpty ? (display.isNotEmpty ? display[0] : _email[0]) : 'U').toUpperCase())),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(display.isNotEmpty ? display : 'Set display name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(_email, style: const TextStyle(color: Colors.black54)),
                          ]),
                        ),
                        IconButton(
                          onPressed: _editing ? (_saving ? null : _save) : () => setState(() => _editing = true),
                          icon: Icon(_editing ? Icons.check : Icons.edit),
                        ),
                      ],
                    ),
                    if (_loading) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (_editing) ...[
                      const SizedBox(height: 12),
                      TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Display Name')),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: ElevatedButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'))),
                        const SizedBox(width: 8),
                        Expanded(child: OutlinedButton(onPressed: () => setState(() => _editing = false), child: const Text('Cancel'))),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                ListTile(leading: const Icon(Icons.lock_outline), title: const Text('Update Password'), subtitle: const Text('Change your account password'), trailing: const Icon(Icons.chevron_right), onTap: () async { if (!mounted) return; await _updatePassword(); }),
              ]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

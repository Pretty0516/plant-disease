import 'package:flutter/material.dart';
 

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  bool _running = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() { _running = true; _error = null; });
    try {
      final code = _code.text.trim();
      final pwd = _newPassword.text.trim();
      if (code.isEmpty || pwd.isEmpty) { throw 'Enter code and new password'; }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset successful. Please log in.')));
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      if (mounted) setState(() { _running = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')), 
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Email: ${widget.email}'),
          const SizedBox(height: 12),
          const Text('Open the reset link from your email. Copy the code parameter (oobCode) and paste here.'),
          const SizedBox(height: 12),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
          TextField(controller: _code, decoration: const InputDecoration(labelText: 'Reset Code (oobCode)', prefixIcon: Icon(Icons.vpn_key))),
          const SizedBox(height: 12),
          TextField(controller: _newPassword, obscureText: true, decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock))),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _running ? null : _confirm, child: _running ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Confirm Reset')),
        ]),
      ),
    );
  }
}

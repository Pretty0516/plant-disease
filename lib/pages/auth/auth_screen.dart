import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
 
import '../home/home_screen.dart';
import 'forgot_password_verify_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _isRegister = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().signIn(_email.text.trim(), _password.text.trim());
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = '${e.code}: ${e.message ?? 'Authentication failed'}';
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _signup() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().signUp(_email.text.trim(), _password.text.trim());
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          final name = _name.text.trim();
          if (name.isNotEmpty) {
            await AuthService().updateDisplayName(name);
          }
          await AuthService().createUserProfile(user.uid, name.isNotEmpty ? name : (user.email ?? ''), user.email ?? '');
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created. Profile save will retry later.')));
          }
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Successfully registered. Please sign in.')));
        setState(() {
          _isRegister = false;
          _password.clear();
        });
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = '${e.code}: ${e.message ?? 'Registration failed'}';
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  

  @override
  Widget build(BuildContext context) {
    final title = _isRegister ? 'Create Account' : 'Welcome Back!';
    final actionLabel = _isRegister ? 'Register' : 'Sign In';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 220,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFDFF5E3), Color(0xFFBFECC9)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
                ),
                child: Stack(
                  children: [
                    Positioned(top: 24, left: 16, child: Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
                    Positioned(bottom: 12, right: 24, child: Icon(Icons.eco, size: 72, color: Colors.green.shade700)),
                    Positioned(bottom: 40, left: 24, child: Icon(Icons.spa, size: 48, color: Colors.green.shade400)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                    ),
                    const SizedBox(height: 12),
                    if (_isRegister)
                      TextField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person)),
                      ),
                    if (_isRegister) const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: !_showPassword,
                      decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock), suffixIcon: IconButton(icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _showPassword = !_showPassword))),
                    ),
                    const SizedBox(height: 8),
                    if (!_isRegister)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(onPressed: _loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordVerifyScreen())), child: const Text('Forgot password?')),
                      ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loading ? null : (_isRegister ? _signup : _login),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: _loading ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(actionLabel),
                    ),
                    const SizedBox(height: 12),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_isRegister ? 'Have an account?' : "Don't have an account?"),
                        TextButton(onPressed: _loading ? null : () => setState(() => _isRegister = !_isRegister), child: Text(_isRegister ? 'Sign In' : 'Register')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton(
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen())),
          child: const Text('Continue without login (Preview)')),
      ),
    );
  }
}

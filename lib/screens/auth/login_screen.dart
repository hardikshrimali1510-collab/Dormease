import 'package:flutter/material.dart';

import '../../services/dorm_service.dart';
import '../../services/local_store.dart';
import '../../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final DormService _dormService = DormService();

  bool _isAdmin = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberEmail = true;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  void _loadRememberedEmail() {
    try {
      final savedEmail =
      LocalStore.getString('dormease_remembered_login');

      if (savedEmail != null && savedEmail.isNotEmpty) {
        _emailController.text = savedEmail;
      }
    } catch (_) {
      // Continue without a saved email if storage is unavailable.
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
    });

    try {
      if (_rememberEmail) {
        LocalStore.setString('dormease_remembered_login', email);
      } else {
        LocalStore.setString('dormease_remembered_login', '');
      }

      final LoginResult result;

      if (_isAdmin) {
        result = await _dormService.loginAdminWithFirebase(
          email,
          password,
        );
      } else {
        result = await _dormService.loginStudentWithFirebase(
          email,
          password,
        );
      }

      if (!mounted) return;

      switch (result) {
        case LoginResult.success:
          _showMessage('Login successful!');

          await Future<void>.delayed(
            const Duration(milliseconds: 300),
          );

          if (!mounted) return;

          Navigator.pushNamedAndRemoveUntil(
            context,
            _isAdmin ? '/admin-dashboard' : '/student-dashboard',
                (route) => false,
          );
          break;

        case LoginResult.invalidDomain:
          _showMessage(
            'Please use your @dormease.com email address.',
          );
          break;

        case LoginResult.noAccountFound:
          _showMessage(
            'Account/profile not found. Please contact the admin.',
          );
          break;

        case LoginResult.incorrectPassword:
          _showMessage(
            'Incorrect email or password. Please try again.',
          );
          break;

        case LoginResult.invalidAdminCredentials:
          _showMessage('Invalid admin email or password.');
          break;
      }
    } catch (e) {
      _showMessage('Login failed. Please check your connection and try again.');
      debugPrint('Login error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: AppTheme.cardBorderColor,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.apartment_rounded,
                          size: 54,
                          color: Color(0xFF2563EB),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'DormEase',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isAdmin
                              ? 'Admin Portal'
                              : 'Student Login',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.slateText,
                          ),
                        ),
                        const SizedBox(height: 28),

                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('Student'),
                              icon: Icon(Icons.school_outlined),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('Admin'),
                              icon: Icon(Icons.admin_panel_settings_outlined),
                            ),
                          ],
                          selected: {_isAdmin},
                          onSelectionChanged: _isLoading
                              ? null
                              : (selection) {
                            setState(() {
                              _isAdmin = selection.first;
                              _emailController.clear();
                              _passwordController.clear();
                            });
                          },
                        ),

                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            hintText: _isAdmin
                                ? 'admin@dormease.com'
                                : 'example@dormease.com',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';

                            if (email.isEmpty) {
                              return 'Please enter your email.';
                            }

                            if (!email.contains('@')) {
                              return 'Please enter a valid email.';
                            }

                            if (!_isAdmin &&
                                !email.toLowerCase().endsWith(
                                  '@dormease.com',
                                )) {
                              return 'Use your @dormease.com email.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          maxLength: 8,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleLogin(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Enter password',
                            counterText: '',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password.';
                            }

                            if (value.length > 8) {
                              return 'Password cannot exceed 8 characters.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 8),

                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Remember email'),
                          value: _rememberEmail,
                          onChanged: _isLoading
                              ? null
                              : (value) {
                            setState(() {
                              _rememberEmail = value ?? false;
                            });
                          },
                        ),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                              Navigator.pushNamed(
                                context,
                                '/forgot-password',
                              );
                            },
                            child: const Text('Forgot Password?'),
                          ),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                                : const Text(
                              'LOGIN',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        if (!_isAdmin) ...[
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Flexible(
                                child: Text(
                                  "Don't have an account? ",
                                ),
                              ),
                              TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                  Navigator.pushNamed(
                                    context,
                                    '/signup',
                                  );
                                },
                                child: const Text('Sign Up'),

                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

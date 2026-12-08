
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmVisible = false;
  bool _acceptTerms = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _rollNoController.dispose();
    _phoneController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  Future<void> _handleSignUp() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    if (!_acceptTerms) {
      _showMessage(
        'Please accept the hostel terms & regulations.',
        Colors.orange,
      );
      return;
    }

    final password = _passwordController.text;

    // Firebase Authentication requires a password of at least
    // 6 characters. The existing form allows up to 8.
    if (password.length < 6) {
      _showMessage(
        'Password must contain at least 6 characters.',
        Colors.red,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await DormService().signupStudentWithFirebase(
        name: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        password: password,
        rollNumber: _rollNoController.text.trim(),
        phone: _phoneController.text.trim(),
        emergencyContact: _emergencyController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        _showMessage(
          'Account created successfully. Please login.',
          Colors.green,
        );

        Navigator.pop(context);
      } else {
        _showMessage(
          'Registration failed. Email may already exist, or Firebase could not save your profile. Check the debug console for details.',
          Colors.red,
        );
      }
    } catch (e) {
      debugPrint('Signup screen error: $e');

      if (!mounted) return;

      _showMessage(
        'Could not create account. Please check your connection and try again.',
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Registration'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Join DormEase Hostel',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavyText,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Register your profile using your @dormease.com email',
                  style: TextStyle(color: AppTheme.slateText),
                ),
                const SizedBox(height: 24),

                // Full name
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    hintText: 'Karan Sharma',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your full name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Institutional email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Institutional Email Address *',
                    hintText: 'example@dormease.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email.';
                    }

                    final email = value.trim().toLowerCase();

                    if (!email.endsWith('@dormease.com') ||
                        email.indexOf('@') != email.lastIndexOf('@') ||
                        email.contains(' ')) {
                      return 'Use your @dormease.com email address.';
                    }

                    final parts = email.split('@');
                    if (parts.length != 2 ||
                        parts[0].isEmpty ||
                        !parts[1].contains('.')) {
                      return 'Enter a valid email address.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  maxLength: 8,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(8),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Password *',
                    hintText: '6–8 characters',
                    counterText: '',
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password.';
                    }
                    if (value.length < 6 || value.length > 8) {
                      return 'Password must be 6–8 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Confirm password
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_isConfirmVisible,
                  maxLength: 8,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(8),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Confirm Password *',
                    hintText: 'Enter password again',
                    counterText: '',
                    prefixIcon: const Icon(Icons.lock_clock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmVisible = !_isConfirmVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password.';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Roll number and phone
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _rollNoController,
                        decoration: const InputDecoration(
                          labelText: 'Roll Number',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Phone Number *',
                          counterText: '',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter phone number.';
                          }
                          if (value.trim().length != 10) {
                            return 'Enter 10 digits.';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Emergency contact
                TextFormField(
                  controller: _emergencyController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Emergency Contact Number',
                    counterText: '',
                    prefixIcon: Icon(Icons.contact_phone_outlined),
                  ),
                  validator: (value) {
                    if (value != null &&
                        value.isNotEmpty &&
                        value.length != 10) {
                      return 'Enter a valid 10-digit number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Terms and regulations
                Row(
                  children: [
                    Checkbox(
                      value: _acceptTerms,
                      activeColor: AppTheme.primaryBlue,
                      onChanged: _isLoading
                          ? null
                          : (value) {
                        setState(() {
                          _acceptTerms = value ?? false;
                        });
                      },
                    ),
                    const Expanded(
                      child: Text(
                        'I accept the DormEase Hostel Rules & Regulations',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Create account
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  child: _isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Create Account'),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? '),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text('Log In'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

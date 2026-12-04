import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/auth/data/auth_service.dart';
import 'package:imrabo/features/devices/data/device_registration_service.dart';
import 'package:imrabo/routes.dart';

enum _AuthMode { login, register, verify, forgot, reset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _otp = TextEditingController();
  _AuthMode _mode = _AuthMode.login;
  bool _busy = false;
  bool _obscure = true;
  String? _notice;

  AuthService get _auth => locator<AuthService>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _error(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['detail'] is String) {
        return data['detail'] as String;
      }
      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }
      if (error.response == null) {
        return 'Unable to reach the ImRabo API. Check your connection and API URL configuration.';
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      switch (_mode) {
        case _AuthMode.login:
          await _auth.login(email: _email.text, password: _password.text);
          try {
            await locator<DeviceRegistrationService>().registerCurrentDevice();
          } catch (_) {
            /* Device sync must not block sign-in. */
          }
          if (mounted) {
            unawaited(
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.permissions, (_) => false),
            );
          }
          break;
        case _AuthMode.register:
          await _auth.register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            phoneNumber: _phone.text,
          );
          if (mounted) {
            setState(() {
              _mode = _AuthMode.verify;
              _notice = 'A verification code was sent to your email.';
            });
          }
          break;
        case _AuthMode.verify:
          await _auth.verifyEmail(email: _email.text, otp: _otp.text);
          if (mounted) {
            setState(() {
              _mode = _AuthMode.login;
              _notice = 'Email verified. Sign in to continue.';
              _otp.clear();
            });
          }
          break;
        case _AuthMode.forgot:
          await _auth.forgotPassword(_email.text);
          if (mounted) {
            setState(() {
              _mode = _AuthMode.reset;
              _notice =
                  'If the account exists, a password reset code has been sent.';
            });
          }
          break;
        case _AuthMode.reset:
          await _auth.resetPassword(
            email: _email.text,
            otp: _otp.text,
            newPassword: _password.text,
          );
          if (mounted) {
            setState(() {
              _mode = _AuthMode.login;
              _notice = 'Password updated. Sign in with your new password.';
              _otp.clear();
              _password.clear();
            });
          }
          break;
      }
    } catch (error) {
      if (mounted) setState(() => _notice = _error(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _title => switch (_mode) {
    _AuthMode.login => 'Sign in to ImRabo',
    _AuthMode.register => 'Create your account',
    _AuthMode.verify => 'Verify your email',
    _AuthMode.forgot => 'Reset your password',
    _AuthMode.reset => 'Choose a new password',
  };

  String get _action => switch (_mode) {
    _AuthMode.login => 'Sign in',
    _AuthMode.register => 'Create account',
    _AuthMode.verify => 'Verify email',
    _AuthMode.forgot => 'Send reset code',
    _AuthMode.reset => 'Update password',
  };

  Widget _field(
    TextEditingController controller,
    String label, {
    bool secret = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: secret && _obscure,
        keyboardType: keyboard,
        validator:
            validator ??
            (value) => value == null || value.trim().isEmpty
                ? '$label is required.'
                : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: secret
              ? IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    Icon(Icons.auto_awesome, size: 44, color: scheme.primary),
                    const SizedBox(height: 18),
                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Use your ImRabo account to sync your workspace and access cloud features.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    if (_mode == _AuthMode.register) ...[
                      _field(_name, 'Full name'),
                      _field(
                        _phone,
                        'Phone number',
                        keyboard: TextInputType.phone,
                        validator: (_) => null,
                      ),
                    ],
                    if (_mode != _AuthMode.verify && _mode != _AuthMode.reset)
                      _field(
                        _email,
                        'Email address',
                        keyboard: TextInputType.emailAddress,
                        validator: (value) =>
                            value == null || !value.contains('@')
                            ? 'Enter a valid email address.'
                            : null,
                      ),
                    if (_mode == _AuthMode.login ||
                        _mode == _AuthMode.register ||
                        _mode == _AuthMode.reset)
                      _field(
                        _password,
                        _mode == _AuthMode.reset ? 'New password' : 'Password',
                        secret: true,
                        validator: (value) => value == null || value.length < 8
                            ? 'Use at least 8 characters.'
                            : null,
                      ),
                    if (_mode == _AuthMode.verify || _mode == _AuthMode.reset)
                      _field(
                        _otp,
                        '6-digit verification code',
                        keyboard: TextInputType.number,
                        validator: (value) =>
                            value == null ||
                                !RegExp(r'^\d{6}$').hasMatch(value.trim())
                            ? 'Enter the 6-digit code.'
                            : null,
                      ),
                    if (_notice != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _notice!,
                          style: TextStyle(color: scheme.onSurface),
                        ),
                      ),
                    ],
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: _busy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_action),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_mode == _AuthMode.login) ...[
                      TextButton(
                        onPressed: () => setState(() {
                          _mode = _AuthMode.register;
                          _notice = null;
                        }),
                        child: const Text('Create an account'),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _mode = _AuthMode.forgot;
                          _notice = null;
                        }),
                        child: const Text('Forgot password?'),
                      ),
                    ] else if (_mode == _AuthMode.verify) ...[
                      TextButton(
                        onPressed: () async {
                          try {
                            await _auth.resendVerification(_email.text);
                            if (mounted) {
                              setState(
                                () => _notice =
                                    'A new verification code was requested.',
                              );
                            }
                          } catch (e) {
                            if (mounted) setState(() => _notice = _error(e));
                          }
                        },
                        child: const Text('Resend verification code'),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _mode = _AuthMode.login;
                          _notice = null;
                        }),
                        child: const Text('Back to sign in'),
                      ),
                    ] else if (_mode == _AuthMode.reset) ...[
                      TextButton(
                        onPressed: () => setState(() {
                          _mode = _AuthMode.forgot;
                          _notice = null;
                        }),
                        child: const Text('Request another code'),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _mode = _AuthMode.login;
                          _notice = null;
                        }),
                        child: const Text('Back to sign in'),
                      ),
                    ] else ...[
                      TextButton(
                        onPressed: () => setState(() {
                          _mode = _AuthMode.login;
                          _notice = null;
                        }),
                        child: const Text('Back to sign in'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

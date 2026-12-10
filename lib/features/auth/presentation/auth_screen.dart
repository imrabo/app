import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/theme/app_components.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_event.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_state.dart';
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
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    switch (_mode) {
      case _AuthMode.login:
        bloc.add(AuthLoginRequested(email: _email.text.trim(), password: _password.text));
      case _AuthMode.register:
        bloc.add(AuthRegisterRequested(name: _name.text.trim(), email: _email.text.trim(), password: _password.text, phoneNumber: _phone.text.trim()));
      case _AuthMode.verify:
        bloc.add(AuthEmailVerificationRequested(email: _email.text.trim(), otp: _otp.text.trim()));
      case _AuthMode.forgot:
        bloc.add(AuthPasswordResetCodeRequested(_email.text.trim()));
      case _AuthMode.reset:
        bloc.add(AuthPasswordResetRequested(email: _email.text.trim(), otp: _otp.text.trim(), newPassword: _password.text));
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

  void _changeMode(_AuthMode mode) {
    context.read<AuthBloc>().add(const AuthNoticeCleared());
    setState(() => _mode = mode);
  }

  Widget _field(TextEditingController controller, String label, {bool secret = false, TextInputType? keyboard, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: secret && _obscure,
        keyboardType: keyboard,
        textInputAction: TextInputAction.next,
        validator: validator ?? (value) => value == null || value.trim().isEmpty ? '$label is required.' : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: secret ? IconButton(
            tooltip: _obscure ? 'Show password' : 'Hide password',
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          ) : null,
        ),
      ),
    );
  }

  void _onState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.success && state.isAuthenticated) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.permissions, (_) => false);
      return;
    }
    if (state.status != AuthStatus.success || state.message == null) return;
    setState(() {
      switch (_mode) {
        case _AuthMode.register:
          _mode = _AuthMode.verify;
        case _AuthMode.verify:
          if (state.message == 'Email verified. Sign in to continue.') {
            _mode = _AuthMode.login;
            _otp.clear();
          }
        case _AuthMode.forgot:
          _mode = _AuthMode.reset;
        case _AuthMode.reset:
          _mode = _AuthMode.login;
          _otp.clear();
          _password.clear();
        case _AuthMode.login:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _onState,
      builder: (context, state) {
        final busy = state.status == AuthStatus.loading;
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
                        Text(_title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text('Use your ImRabo account to sync your workspace and access cloud features.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 28),
                        if (_mode == _AuthMode.register) ...[
                          _field(_name, 'Full name'),
                          _field(_phone, 'Phone number', keyboard: TextInputType.phone, validator: (_) => null),
                        ],
                        if (_mode != _AuthMode.verify && _mode != _AuthMode.reset)
                          _field(_email, 'Email address', keyboard: TextInputType.emailAddress, validator: (value) => value == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim()) ? 'Enter a valid email address.' : null),
                        if (_mode == _AuthMode.login || _mode == _AuthMode.register || _mode == _AuthMode.reset)
                          _field(_password, _mode == _AuthMode.reset ? 'New password' : 'Password', secret: true, validator: (value) => value == null || value.length < 8 ? 'Use at least 8 characters.' : null),
                        if (_mode == _AuthMode.verify || _mode == _AuthMode.reset)
                          _field(_otp, '6-digit verification code', keyboard: TextInputType.number, validator: (value) => value == null || !RegExp(r'^\d{6}$').hasMatch(value.trim()) ? 'Enter the 6-digit code.' : null),
                        if (state.message != null) ...[
                          AppSurface(
                            padding: const EdgeInsets.all(12),
                            color: state.status == AuthStatus.failure ? scheme.errorContainer : scheme.surfaceContainerHighest,
                            child: Text(state.message!, style: TextStyle(color: state.status == AuthStatus.failure ? scheme.onErrorContainer : scheme.onSurface)),
                          ),
                          const SizedBox(height: 14),
                        ],
                        AppButton(label: _action, onPressed: busy ? null : _submit, isLoading: busy, expand: true),
                        const SizedBox(height: 12),
                        if (_mode == _AuthMode.login) ...[
                          TextButton(onPressed: busy ? null : () => _changeMode(_AuthMode.register), child: const Text('Create an account')),
                          TextButton(onPressed: busy ? null : () => _changeMode(_AuthMode.forgot), child: const Text('Forgot password?')),
                        ] else if (_mode == _AuthMode.verify) ...[
                          TextButton(onPressed: busy ? null : () => context.read<AuthBloc>().add(AuthVerificationResendRequested(_email.text.trim())), child: const Text('Resend verification code')),
                          TextButton(onPressed: busy ? null : () => _changeMode(_AuthMode.login), child: const Text('Back to sign in')),
                        ] else if (_mode == _AuthMode.reset) ...[
                          TextButton(onPressed: busy ? null : () => _changeMode(_AuthMode.forgot), child: const Text('Request another code')),
                          TextButton(onPressed: busy ? null : () => _changeMode(_AuthMode.login), child: const Text('Back to sign in')),
                        ] else
                          TextButton(onPressed: busy ? null : () => _changeMode(_AuthMode.login), child: const Text('Back to sign in')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

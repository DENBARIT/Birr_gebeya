import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_state.dart';
import '../services/email_otp_service.dart';
import '../services/supabase_app_repository.dart';
import '../theme/design_system.dart';
import 'connect_telebirr_screen.dart';
import 'dashboard_screen.dart';
import 'otp_verification_screen.dart';
import 'splash_screen.dart';

enum AuthAction { signIn, signUp, resetPassword }

enum AuthMethod { phone, email }

class PhoneAuthScreen extends StatefulWidget {
  final AuthAction initialAction;
  final AuthMethod initialMethod;

  const PhoneAuthScreen({
    super.key,
    this.initialAction = AuthAction.signUp,
    this.initialMethod = AuthMethod.phone,
  });

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late AuthAction _authAction;
  late AuthMethod _authMethod;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _authAction = widget.initialAction;
    _authMethod =
        _authAction == AuthAction.signIn ||
            _authAction == AuthAction.resetPassword
        ? AuthMethod.email
        : widget.initialMethod;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _buildAuthEmail(String contactValue) {
    if (_authMethod == AuthMethod.email) {
      return contactValue;
    }

    final digitsOnly = contactValue.replaceAll(RegExp(r'\D'), '');
    return 'phone_$digitsOnly@birrgebeya.local';
  }

  String _buildDisplayName(String contactValue) {
    if (_authMethod == AuthMethod.email) {
      return contactValue.split('@').first;
    }

    final digitsOnly = contactValue.replaceAll(RegExp(r'\D'), '');
    final tail = digitsOnly.length <= 4
        ? digitsOnly
        : digitsOnly.substring(digitsOnly.length - 4);
    return 'User $tail';
  }

  void _startPasswordReset() {
    setState(() {
      _authAction = AuthAction.resetPassword;
      _authMethod = AuthMethod.email;
      _phoneController.clear();
      _passwordController.clear();
      _obscurePassword = true;
    });
  }

  void _backToSignIn() {
    setState(() {
      _authAction = AuthAction.signIn;
      _authMethod = AuthMethod.email;
      _phoneController.clear();
      _passwordController.clear();
      _obscurePassword = true;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) {
      return;
    }

    final contactValue = _authMethod == AuthMethod.phone
        ? '+251 ${_phoneController.text.trim()}'
        : _emailController.text.trim();
    final authEmail = _buildAuthEmail(contactValue);
    final password = _passwordController.text.trim();

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_authAction == AuthAction.signUp) {
        final verificationCode = EmailOtpService.generateOtp();

        if (_authMethod == AuthMethod.email) {
          final sendResult = await EmailOtpService.sendOtp(
            recipientEmail: _emailController.text.trim(),
            otpCode: verificationCode,
          );

          if (!sendResult.success) {
            throw AuthException(sendResult.message);
          }
        }

        if (!mounted) {
          return;
        }

        final otpResult = await Navigator.of(context).push<bool?>(
          MaterialPageRoute(
            builder: (_) => OtpVerificationScreen(
              phoneNumber: _authMethod == AuthMethod.phone ? contactValue : '',
              email: _authMethod == AuthMethod.email ? contactValue : '',
              contactValue: contactValue,
              channel: _authMethod == AuthMethod.email ? 'email' : 'phone',
              initialOtp: verificationCode,
              authEmail: authEmail,
              password: password,
              isPasswordReset: false,
            ),
          ),
        );

        // If OTP verification failed or was cancelled, stop submission.
        if (otpResult != true) {
          setState(() {
            _isSubmitting = false;
          });
          return;
        }

        if (_authAction == AuthAction.resetPassword) {
          final verificationCode = EmailOtpService.generateOtp();
          final sendResult = await EmailOtpService.sendOtp(
            recipientEmail: _emailController.text.trim(),
            otpCode: verificationCode,
          );

          if (!sendResult.success) {
            throw AuthException(sendResult.message);
          }

          if (!mounted) {
            return;
          }

          final otpResult = await Navigator.of(context).push<bool?>(
            MaterialPageRoute(
              builder: (_) => OtpVerificationScreen(
                phoneNumber: '',
                email: _emailController.text.trim(),
                contactValue: _emailController.text.trim(),
                channel: 'email',
                initialOtp: verificationCode,
                authEmail: authEmail,
                password: '',
                isPasswordReset: true,
              ),
            ),
          );

          if (otpResult == true) {
            if (!mounted) {
              return;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Password updated successfully. Please sign in.'),
                backgroundColor: BirrTheme.primary,
              ),
            );
            _backToSignIn();
          }
          return;
        }

        // OTP succeeded. Create the Supabase auth user and sign in.
        final supabase = Supabase.instance.client;
        try {
          try {
            await supabase.auth.signUp(email: authEmail, password: password);
          } catch (e) {
            final err = e.toString();
            // If the user already exists, try signing in instead of failing.
            if (err.contains('user_already_exists') ||
                err.contains('User already registered') ||
                err.contains('user already exists')) {
              try {
                await supabase.auth.signInWithPassword(
                  email: authEmail,
                  password: password,
                );
              } catch (signInErr) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to sign in existing user: $signInErr',
                    ),
                    backgroundColor: BirrTheme.error,
                  ),
                );
                setState(() {
                  _isSubmitting = false;
                });
                return;
              }
            } else {
              rethrow;
            }
          }

          // Ensure we are signed in. If signUp succeeded above, try signing in.
          try {
            await supabase.auth.signInWithPassword(
              email: authEmail,
              password: password,
            );
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Account created. Please confirm your email before signing in.',
                ),
                backgroundColor: BirrTheme.error,
              ),
            );
            setState(() {
              _isSubmitting = false;
            });
            return;
          }

          final currentUser = supabase.auth.currentUser;
          final currentSession = supabase.auth.currentSession;
          if (currentUser == null || currentSession == null) {
            throw const AuthException(
              'Invalid email or password. Please try again.',
            );
          }

          final repository = SupabaseAppRepository();
          await repository.saveProfile(
            userName: _buildDisplayName(contactValue),
            telebirrNumber: _authMethod == AuthMethod.phone
                ? contactValue
                : null,
            email: _authMethod == AuthMethod.email ? contactValue : null,
            phoneNumber: _authMethod == AuthMethod.phone ? contactValue : null,
          );

          if (!mounted) {
            return;
          }

          await context.read<AppState>().refreshFromSupabase();

          if (!mounted) {
            return;
          }

          if (_authMethod == AuthMethod.phone) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) =>
                    ConnectTelebirrScreen(phoneNumber: contactValue),
              ),
              (route) => false,
            );
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
              (route) => false,
            );
          }
          return;
        } catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Authentication failed: $error'),
              backgroundColor: BirrTheme.error,
            ),
          );
          setState(() {
            _isSubmitting = false;
          });
          return;
        }
      }

      await Supabase.instance.client.auth.signInWithPassword(
        email: authEmail,
        password: password,
      );

      final currentUser = Supabase.instance.client.auth.currentUser;
      final currentSession = Supabase.instance.client.auth.currentSession;
      if (currentUser == null || currentSession == null) {
        throw const AuthException(
          'Invalid email or password. Please try again.',
        );
      }

      if (_authAction == AuthAction.signIn) {
        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login successfully'),
            backgroundColor: BirrTheme.primary,
          ),
        );

        await Future.delayed(const Duration(milliseconds: 300));

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppNavigationShell()),
          (route) => false,
        );

        context.read<AppState>().refreshFromSupabase();
        return;
      }

      final repository = SupabaseAppRepository();
      await repository.saveProfile(
        userName: _buildDisplayName(contactValue),
        telebirrNumber: _authMethod == AuthMethod.phone ? contactValue : null,
        email: _authMethod == AuthMethod.email ? contactValue : null,
        phoneNumber: _authMethod == AuthMethod.phone ? contactValue : null,
      );

      if (!mounted) {
        return;
      }

      await context.read<AppState>().refreshFromSupabase();

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: BirrTheme.error,
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Authentication failed: $error'),
          backgroundColor: BirrTheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildSegmentedButton({
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? BirrTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : BirrTheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: BirrTheme.getLabelBold(context).copyWith(
                  color: selected ? Colors.white : BirrTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BirrTheme.onSurface),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SplashScreen()),
              (route) => false,
            );
          },
        ),
        title: Text(
          'ብር Gebeya',
          style: BirrTheme.getHeadlineLgMobile(
            context,
          ).copyWith(color: BirrTheme.primary, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24.0),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: BirrTheme.surfaceContainerLow,
                        shape: BoxShape.circle,
                        image: const DecorationImage(
                          image: AssetImage('lib/assets/Logo Files.jpeg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32.0),
                  Text(
                    _authAction == AuthAction.signIn
                        ? 'Sign in to your account'
                        : 'Enter your credentials',
                    style: BirrTheme.getHeadlineLg(
                      context,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    _authAction == AuthAction.signIn
                        ? 'Use the email address and password you already created.'
                        : _authAction == AuthAction.resetPassword
                        ? 'Verify your email with a one-time code and set a new password.'
                        : 'Create your account and verify it with a one-time code.',
                    style: BirrTheme.getBodyMd(
                      context,
                    ).copyWith(color: BirrTheme.onSurfaceVariant, height: 1.4),
                  ),
                  if (_authAction == AuthAction.signIn) ...[
                    const SizedBox(height: 8.0),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _startPasswordReset,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  ],
                  if (_authAction == AuthAction.resetPassword) ...[
                    const SizedBox(height: 8.0),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _backToSignIn,
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Back to sign in'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32.0),
                  if (_authAction == AuthAction.signUp) ...[
                    const SizedBox(height: 16.0),
                    Text(
                      'Verification Method',
                      style: BirrTheme.getLabelBold(
                        context,
                      ).copyWith(color: BirrTheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8.0),
                    Container(
                      decoration: BoxDecoration(
                        color: BirrTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: BirrTheme.outlineVariant),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          _buildSegmentedButton(
                            selected: _authMethod == AuthMethod.phone,
                            icon: Icons.phone_android,
                            label: 'Mobile Number',
                            onTap: () {
                              setState(() {
                                _authMethod = AuthMethod.phone;
                              });
                            },
                          ),
                          _buildSegmentedButton(
                            selected: _authMethod == AuthMethod.email,
                            icon: Icons.alternate_email,
                            label: 'Email',
                            onTap: () {
                              setState(() {
                                _authMethod = AuthMethod.email;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),
                  ],
                  Text(
                    _authMethod == AuthMethod.phone ? 'Mobile Number' : 'Email',
                    style: BirrTheme.getLabelBold(
                      context,
                    ).copyWith(color: BirrTheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8.0),
                  if (_authAction == AuthAction.signUp &&
                      _authMethod == AuthMethod.phone)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: BirrTheme.outlineVariant),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '+251',
                            style: BirrTheme.getBodyLg(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: BirrTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            maxLength: 9,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your phone number';
                              }
                              if (value.length < 9) {
                                return 'Enter a valid 9-digit number';
                              }
                              if (!value.startsWith('9')) {
                                return 'Should start with 9';
                              }
                              return null;
                            },
                            style: BirrTheme.getBodyLg(
                              context,
                            ).copyWith(fontWeight: FontWeight.w600),
                            decoration: const InputDecoration(
                              hintText: '9XX XXX XXX',
                              counterText: '',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 18.0,
                              ),
                              hintStyle: TextStyle(color: Color(0x993F4944)),
                            ),
                          ),
                        ),
                      ],
                    )
                  else if (_authAction != AuthAction.resetPassword)
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) {
                          return 'Please enter your email';
                        }
                        final emailRegex = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        );
                        if (!emailRegex.hasMatch(email)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                      style: BirrTheme.getBodyLg(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 18.0,
                        ),
                        hintStyle: TextStyle(color: Color(0x993F4944)),
                      ),
                    ),
                  const SizedBox(height: 16.0),
                  if (_authAction != AuthAction.resetPassword) ...[
                    Text(
                      'Password',
                      style: BirrTheme.getLabelBold(
                        context,
                      ).copyWith(color: BirrTheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8.0),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      validator: (value) {
                        final password = value?.trim() ?? '';
                        if (password.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (password.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      style: BirrTheme.getBodyLg(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 18.0,
                        ),
                        hintStyle: const TextStyle(color: Color(0x993F4944)),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: BirrTheme.onSurfaceVariant,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                  ],
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: BirrTheme.primary,
                      ),
                      const SizedBox(width: 6.0),
                      Expanded(
                        child: Text(
                          _authAction == AuthAction.signIn
                              ? 'Enter your email and password to sign in.'
                              : _authAction == AuthAction.resetPassword
                              ? 'Use the code sent to your email, then create a new password.'
                              : 'Send a verification code to continue your sign-up.',
                          style: BirrTheme.getLabelMd(
                            context,
                          ).copyWith(color: BirrTheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24.0),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BirrTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _authAction == AuthAction.signIn
                                  ? 'Sign In'
                                  : _authAction == AuthAction.resetPassword
                                  ? 'Send reset code'
                                  : 'Send verification code',
                              style: BirrTheme.getHeadlineMdMobile(context)
                                  .copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

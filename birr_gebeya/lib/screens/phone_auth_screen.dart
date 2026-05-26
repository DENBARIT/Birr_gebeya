import 'package:flutter/material.dart';
import '../theme/design_system.dart';
import 'otp_verification_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final phoneNumber = '+251 ${_phoneController.text.trim()}';
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpVerificationScreen(phoneNumber: phoneNumber),
        ),
      );
    }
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'ብር Gebeya',
          style: BirrTheme.getHeadlineLgMobile(context).copyWith(
            color: BirrTheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24.0),
                
                // Illustration / Icon Hero
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: BirrTheme.surfaceContainerLow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.phone_android,
                      size: 40,
                      color: BirrTheme.primary,
                    ),
                  ),
                ),
                
                const SizedBox(height: 32.0),
                
                // Title and description
                Text(
                  'Enter your mobile number',
                  style: BirrTheme.getHeadlineLg(context).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  'Verify your identity with a secure OTP to start investing.',
                  style: BirrTheme.getBodyMd(context).copyWith(
                    color: BirrTheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                
                const SizedBox(height: 32.0),
                
                // Input phone number with +251 prefix
                Text(
                  'Mobile Number',
                  style: BirrTheme.getLabelBold(context).copyWith(
                    color: BirrTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8.0),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prefix +251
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
                    
                    // Phone text input field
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
                        style: BirrTheme.getBodyLg(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          hintText: '9XX XXX XXX',
                          counterText: '',
                          contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16.0),
                
                // Information box
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: BirrTheme.primary,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      'We will send a 6-digit OTP code to verify',
                      style: BirrTheme.getLabelMd(context).copyWith(
                        color: BirrTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                
                const Spacer(),
                
                // Action send verification code
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BirrTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Send Verification Code',
                      style: BirrTheme.getHeadlineMdMobile(context).copyWith(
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
    );
  }
}

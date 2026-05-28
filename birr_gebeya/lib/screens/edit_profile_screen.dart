import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/design_system.dart';
import '../models/app_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  EditProfileScreen
//  Lets the user update their display name, email, and TIN number.
//  Avatar initials are derived from the name in AppState.
//  On save, AppState.userName is updated and the screen pops with a
//  success snackbar.
// ─────────────────────────────────────────────────────────────────────────────

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _tinCtrl;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    _nameCtrl = TextEditingController(text: appState.userName);
    _emailCtrl = TextEditingController(text: appState.email ?? '');
    _tinCtrl = TextEditingController(text: appState.tinNumber ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _tinCtrl.dispose();
    super.dispose();
  }

  // ── Derived initials for avatar ──────────────────────────────────
  String get _initials {
    final parts = _nameCtrl.text.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  // ── Save handler ─────────────────────────────────────────────────
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final appState = context.read<AppState>();
    appState.userName = _nameCtrl.text.trim();
    appState.email = _emailCtrl.text.trim().isEmpty
        ? null
        : _emailCtrl.text.trim();
    appState.tinNumber = _tinCtrl.text.trim().isEmpty
        ? null
        : _tinCtrl.text.trim();

    setState(() => _isSaving = false);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Profile updated successfully',
            style: BirrTheme.getLabelBold().copyWith(color: Colors.white),
          ),
          backgroundColor: BirrTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        backgroundColor: BirrTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BirrTheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Edit Profile', style: BirrTheme.getHeadlineMd(context)),
        actions: [
          // Save text button in AppBar for quick tap
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: Text(
              'Save',
              style: BirrTheme.getLabelBold().copyWith(
                color: BirrTheme.primary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Avatar ──────────────────────────────────────────
              Center(
                child: Stack(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: BirrTheme.primary.withAlpha(
                          (0.12 * 255).round(),
                        ),
                        border: Border.all(
                          color: BirrTheme.primary.withAlpha(
                            (0.3 * 255).round(),
                          ),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _initials,
                          style: GoogleFonts.inter(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: BirrTheme.primary,
                          ),
                        ),
                      ),
                    ),
                    // Camera icon badge
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: BirrTheme.primary,
                          border: Border.all(
                            color: BirrTheme.background,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Tap to change photo',
                  style: BirrTheme.getLabelMd().copyWith(
                    color: BirrTheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Section: Personal Info ──────────────────────────
              _SectionHeader(title: 'Personal Information'),
              const SizedBox(height: 16),

              _ProfileField(
                controller: _nameCtrl,
                label: 'Full Name',
                hint: 'e.g. Abebe Girma',
                icon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Name is required';
                  if (v.trim().length < 3) return 'Enter your full name';
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              _ProfileField(
                controller: _emailCtrl,
                label: 'Email Address (Optional)',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null; // optional
                  final emailRx = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if (!emailRx.hasMatch(v.trim())) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // ── Section: Tax / Compliance ────────────────────────
              _SectionHeader(title: 'Tax & Compliance'),
              const SizedBox(height: 8),
              _InfoBanner(
                icon: Icons.info_outline,
                text:
                    'Your TIN is required for NBE-regulated investments. It is kept encrypted and never shared.',
              ),
              const SizedBox(height: 16),

              _ProfileField(
                controller: _tinCtrl,
                label: 'TIN Number (Optional)',
                hint: '0000000000',
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  if (v.trim().length < 9) return 'TIN must be 9–10 digits';
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // ── Section: Linked Accounts (read-only) ────────────
              _SectionHeader(title: 'Linked Accounts'),
              const SizedBox(height: 16),
              Consumer<AppState>(
                builder: (context, appState, child) => _LinkedAccountTile(
                  icon: Icons.phone_android_outlined,
                  title: 'Telebirr',
                  subtitle: appState.telebirrNumber ?? 'Not linked',
                  isLinked: appState.telebirrNumber != null,
                ),
              ),
              const SizedBox(height: 12),
              _LinkedAccountTile(
                icon: Icons.verified_user_outlined,
                title: 'KYC Status',
                subtitle: 'Verified',
                isLinked: true,
                badgeColor: const Color(0xFF1A7A52),
              ),
              const SizedBox(height: 40),

              // ── Save Button ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: BirrTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        BirrTheme.radiusLarge,
                      ),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Save Changes',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Danger Zone ──────────────────────────────────────
              Center(
                child: TextButton(
                  onPressed: () => _showDeleteDialog(context),
                  child: Text(
                    'Delete Account',
                    style: BirrTheme.getLabelBold().copyWith(
                      color: BirrTheme.error,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: BirrTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BirrTheme.radiusLarge),
        ),
        title: Text(
          'Delete Account?',
          style: BirrTheme.getHeadlineMd(
            context,
          ).copyWith(color: BirrTheme.error),
        ),
        content: Text(
          'This will permanently remove all your data, investments and history. This action cannot be undone.',
          style: BirrTheme.getBodyMd(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: BirrTheme.getLabelBold().copyWith(
                color: BirrTheme.onSurfaceVariant,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(backgroundColor: BirrTheme.error),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable sub-widgets ───────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title.toUpperCase(),
        style: BirrTheme.getLabelBold().copyWith(
          color: BirrTheme.onSurfaceVariant,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const _ProfileField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      validator: validator,
      onChanged: onChanged,
      style: BirrTheme.getBodyLg(context),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: BirrTheme.onSurfaceVariant, size: 20),
        hintStyle: BirrTheme.getBodyMd(
          context,
        ).copyWith(color: BirrTheme.outlineVariant),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoBanner({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BirrTheme.primary.withAlpha((0.07 * 255).round()),
        borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
        border: Border.all(
          color: BirrTheme.primary.withAlpha((0.2 * 255).round()),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: BirrTheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: BirrTheme.getLabelMd())),
        ],
      ),
    );
  }
}

class _LinkedAccountTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLinked;
  final Color? badgeColor;

  const _LinkedAccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isLinked,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        badgeColor ?? (isLinked ? BirrTheme.primary : BirrTheme.error);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: BirrTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
        border: Border.all(
          color: BirrTheme.outlineVariant.withAlpha((0.5 * 255).round()),
        ),
        boxShadow: BirrTheme.softShadow,
      ),
      child: Row(
        children: [
          Icon(icon, color: BirrTheme.onSurfaceVariant, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: BirrTheme.getLabelBold().copyWith(
                    color: BirrTheme.onSurface,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: BirrTheme.getLabelMd()),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withAlpha((0.1 * 255).round()),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isLinked ? 'Linked ✓' : 'Not Linked',
              style: BirrTheme.getLabelBold().copyWith(
                color: color,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

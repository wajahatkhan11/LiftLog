import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'profile_setup_screen.dart';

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
  final ApiService _api = ApiService();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorText;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _nameRegex = RegExp(r"^[A-Za-z][A-Za-z\s'.-]{1,59}$");

  bool get _hasMinLength => _passwordController.text.length >= 8;
  bool get _hasLetter => RegExp(r'[A-Za-z]').hasMatch(_passwordController.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_passwordController.text);
  bool get _hasNoSpaces => _passwordController.text.isNotEmpty && !_passwordController.text.contains(' ');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final result = await _api.register({
      "name": _nameController.text.trim(),
      "email": _emailController.text.trim().toLowerCase(),
      "password": _passwordController.text,
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result["success"] == true) {
      // New users have empty height/weight/age -> prompt them to complete their body stats
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
        (route) => false,
      );
    } else {
      setState(() => _errorText = result["message"]?.toString() ?? "Could not create account.");
    }
  }

  Widget _checkRow(String label, bool passed) {
    final active = AppTheme.accent(context);
    final muted = AppTheme.inkMuted(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 15,
            color: passed ? active : muted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: passed ? active : muted,
                fontSize: 12,
                fontWeight: passed ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [ServerSettingsButton(), ThemeToggleButton(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: LiftLogLogo(size: 56, showWordmark: true),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppTheme.card(context),
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      border: Border.all(color: AppTheme.border(context)),
                      boxShadow: AppTheme.shadow(context),
                    ),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "Create your account",
                            style: TextStyle(
                              color: AppTheme.ink(context),
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Start logging workouts, macros, and body progress.",
                            style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5),
                          ),
                          const SizedBox(height: 18),
                          if (_errorText != null) ...[
                            ErrorMessage(message: _errorText!),
                            const SizedBox(height: 14),
                          ],
                          InputField(
                            controller: _nameController,
                            label: "Full name",
                            hint: "e.g. Ali Raza",
                            prefixIcon: Icons.person_outline,
                            validator: (val) {
                              final v = val?.trim() ?? "";
                              if (v.isEmpty) return "Full name is required.";
                              if (v.length < 2) return "Name must be at least 2 characters.";
                              if (!_nameRegex.hasMatch(v)) {
                                return "Enter a valid name using letters only.";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          InputField(
                            controller: _emailController,
                            label: "Email address",
                            hint: "you@example.com",
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              final v = val?.trim() ?? "";
                              if (v.isEmpty) return "Email address is required.";
                              if (v.contains(' ')) return "Email cannot contain spaces.";
                              if (!_emailRegex.hasMatch(v)) {
                                return "Enter a valid email (e.g. name@domain.com).";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          InputField(
                            controller: _passwordController,
                            label: "Password",
                            hint: "Min 8 chars, letters & numbers",
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscurePassword,
                            onChanged: (_) => setState(() {}),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppTheme.textMuted,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return "Password is required.";
                              if (val.contains(' ')) return "Password cannot contain spaces.";
                              if (val.length < 8) return "Password must be at least 8 characters.";
                              if (!RegExp(r'[A-Za-z]').hasMatch(val) ||
                                  !RegExp(r'[0-9]').hasMatch(val)) {
                                return "Include at least one letter and one number.";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 6),
                          // Live Password Strength Checklist
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.cardAlt(context),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                            child: Column(
                              children: [
                                _checkRow("At least 8 characters", _hasMinLength),
                                _checkRow("Contains a letter (A–Z)", _hasLetter),
                                _checkRow("Contains a number (0–9)", _hasNumber),
                                _checkRow("No spaces", _hasNoSpaces),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          InputField(
                            controller: _confirmPasswordController,
                            label: "Confirm password",
                            hint: "Re-enter your password",
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscureConfirm,
                            onSubmitted: (_) => _handleSignUp(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppTheme.textMuted,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Please confirm your password.";
                              }
                              if (val != _passwordController.text) {
                                return "Passwords do not match.";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: "Create Account",
                            isLoading: _isLoading,
                            onPressed: _handleSignUp,
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                "Already have an account? ",
                                style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Text(
                                  "Sign In",
                                  style: TextStyle(
                                    color: AppTheme.accent(context),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

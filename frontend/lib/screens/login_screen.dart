import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'main_navigation_screen.dart';
import 'profile_setup_screen.dart';
import 'signup_screen.dart';
import 'onboarding_tutorial_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final ApiService _api = ApiService();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorText;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final result = await _api.login(_emailController.text, _passwordController.text);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result["success"] == true) {
      final Widget next = _api.needsProfileSetup
          ? const ProfileSetupScreen()
          : const MainNavigationScreen();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => next),
      );
    } else {
      setState(() => _errorText = result["message"]?.toString() ?? "Sign in failed.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: const [ServerSettingsButton(), ThemeToggleButton(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: LiftLogLogo(
                      size: 64,
                      showWordmark: true,
                      showTagline: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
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
                            "Welcome back",
                            style: TextStyle(
                              color: AppTheme.ink(context),
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Sign in to continue tracking your workouts and nutrition.",
                            style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5),
                          ),
                          const SizedBox(height: 20),
                          if (_errorText != null) ...[
                            ErrorMessage(message: _errorText!),
                            const SizedBox(height: 16),
                          ],
                          InputField(
                            controller: _emailController,
                            label: "Email address",
                            hint: "you@example.com",
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              final v = val?.trim() ?? "";
                              if (v.isEmpty) {
                                return "Email address is required.";
                              }
                              if (v.contains(' ')) {
                                return "Email cannot contain spaces.";
                              }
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
                            hint: "Enter your password",
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscurePassword,
                            onSubmitted: (_) => _handleLogin(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                color: AppTheme.textMuted,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Password is required.";
                              }
                              if (val.contains(' ')) {
                                return "Password cannot contain spaces.";
                              }
                              if (val.length < 6) {
                                return "Password must be at least 6 characters.";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          PrimaryButton(
                            label: "Sign In",
                            isLoading: _isLoading,
                            onPressed: _handleLogin,
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                                  );
                                },
                                child: Text(
                                  "Sign Up",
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
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.limeTint(context),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: AppTheme.primaryLime),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 18, color: AppTheme.accent(context)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Demo account: wajahat@liftlog.com / password123",
                            style: TextStyle(
                              color: AppTheme.ink(context),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const OnboardingTutorialScreen(isReplay: true),
                          ),
                        );
                      },
                      icon: Icon(Icons.play_circle_outline_rounded, size: 18, color: AppTheme.ink(context)),
                      label: Text(
                        "View App Tutorial & Demo",
                        style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700),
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

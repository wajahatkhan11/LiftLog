import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'main_navigation_screen.dart';

/// Prompts new users to enter their initial body stats (Age, Weight, Height,
/// Gender, Activity Level, and Fitness Goal) so nothing is pre-filled with fake defaults.
class ProfileSetupScreen extends StatefulWidget {
  final bool fromDashboardPrompt;

  const ProfileSetupScreen({super.key, this.fromDashboardPrompt = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final ApiService _api = ApiService();

  String? _gender;
  String? _activityLevel;
  String? _fitnessGoal;
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveStats() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final ok = await _api.updateUserProfile({
      "age": int.parse(_ageCtrl.text.trim()),
      "weightKg": double.parse(_weightCtrl.text.trim()),
      "heightCm": double.parse(_heightCtrl.text.trim()),
      "gender": _gender ?? "Male",
      "activityLevel": _activityLevel ?? "moderate",
      "fitnessGoal": _fitnessGoal ?? "muscle_gain",
    });

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      if (widget.fromDashboardPrompt) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          (route) => false,
        );
      }
    } else {
      setState(() => _errorText = "Could not save your stats. Please check your connection.");
    }
  }

  void _skipForNow() {
    if (widget.fromDashboardPrompt) {
      Navigator.of(context).pop(false);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _api.userName.trim().isNotEmpty
        ? _api.userName.trim().split(' ').first
        : "Athlete";

    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: widget.fromDashboardPrompt,
        actions: [
          const ThemeToggleButton(),
          TextButton(
            onPressed: _skipForNow,
            child: Text(
              "Skip for now",
              style: TextStyle(color: AppTheme.inkSecondary(context), fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: LiftLogLogo(size: 52)),
                  const SizedBox(height: 16),
                  Text(
                    "Tell us about yourself, $firstName",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.ink(context),
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Enter your body stats so LiftLog can calculate accurate daily calorie and protein targets for you.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5, height: 1.4),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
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
                          if (_errorText != null) ...[
                            ErrorMessage(message: _errorText!),
                            const SizedBox(height: 14),
                          ],
                          InputField(
                            controller: _ageCtrl,
                            label: "Age (years)",
                            hint: "e.g. 22",
                            prefixIcon: Icons.cake_outlined,
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return "Enter your age.";
                              final n = int.tryParse(val.trim());
                              if (n == null || n < 12 || n > 100) {
                                return "Enter a valid age (12–100).";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: InputField(
                                  controller: _weightCtrl,
                                  label: "Weight (kg)",
                                  hint: "e.g. 72",
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) return "Required";
                                    final n = double.tryParse(val.trim());
                                    if (n == null || n < 25 || n > 300) return "25–300 kg";
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InputField(
                                  controller: _heightCtrl,
                                  label: "Height (cm)",
                                  hint: "e.g. 175",
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) return "Required";
                                    final n = double.tryParse(val.trim());
                                    if (n == null || n < 100 || n > 250) return "100–250 cm";
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _gender,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: "Gender",
                              hintText: "Select gender",
                            ),
                            items: const [
                              DropdownMenuItem(value: "Male", child: Text("Male")),
                              DropdownMenuItem(value: "Female", child: Text("Female")),
                            ],
                            onChanged: (v) => setState(() => _gender = v),
                            validator: (v) => v == null ? "Please select gender." : null,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _activityLevel,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: "Activity Level",
                              hintText: "Select activity level",
                            ),
                            items: const [
                              DropdownMenuItem(value: "sedentary", child: Text("Sedentary (desk job)")),
                              DropdownMenuItem(value: "light", child: Text("Light (1–3 days/wk)")),
                              DropdownMenuItem(value: "moderate", child: Text("Moderate (3–5 days/wk)")),
                              DropdownMenuItem(value: "very_active", child: Text("Very Active (6–7 days/wk)")),
                            ],
                            onChanged: (v) => setState(() => _activityLevel = v),
                            validator: (v) => v == null ? "Please select activity level." : null,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _fitnessGoal,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: "Fitness Goal",
                              hintText: "Select your goal",
                            ),
                            items: const [
                              DropdownMenuItem(value: "muscle_gain", child: Text("Muscle Gain")),
                              DropdownMenuItem(value: "maintenance", child: Text("Maintain Weight")),
                              DropdownMenuItem(value: "fat_loss", child: Text("Fat Loss")),
                            ],
                            onChanged: (v) => setState(() => _fitnessGoal = v),
                            validator: (v) => v == null ? "Please select your fitness goal." : null,
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: "Save & Continue",
                            icon: Icons.check_rounded,
                            isLoading: _isSaving,
                            onPressed: _saveStats,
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

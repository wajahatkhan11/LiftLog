import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const ProfileScreen({super.key, this.onOpenDrawer});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _api = ApiService();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isServerOnline = false;

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _calorieTargetCtrl = TextEditingController();
  final _proteinTargetCtrl = TextEditingController();
  final _baseUrlCtrl = TextEditingController();

  String _email = "";
  String _fitnessGoal = "muscle_gain";

  @override
  void initState() {
    super.initState();
    _baseUrlCtrl.text = _api.baseUrl;
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _calorieTargetCtrl.dispose();
    _proteinTargetCtrl.dispose();
    _baseUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _api.checkHealth(),
      _api.getUserProfile(),
    ]);

    if (!mounted) return;
    final online = results[0] as bool;
    final user = results[1] as Map<String, dynamic>?;

    if (user != null) {
      _nameCtrl.text = (user["name"] ?? "").toString();
      _email = (user["email"] ?? _api.userEmail).toString();
      _ageCtrl.text = user["age"] != null ? user["age"].toString() : "";
      _weightCtrl.text = user["weightKg"] != null ? user["weightKg"].toString() : "";
      _heightCtrl.text = user["heightCm"] != null ? user["heightCm"].toString() : "";
      _calorieTargetCtrl.text = user["dailyCalorieTarget"] != null ? user["dailyCalorieTarget"].toString() : "";
      _proteinTargetCtrl.text = user["dailyProteinTarget"] != null ? user["dailyProteinTarget"].toString() : "";
      _fitnessGoal = (user["fitnessGoal"] ?? "muscle_gain").toString();
    }

    setState(() {
      _isServerOnline = online;
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (_nameCtrl.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name must be at least 2 characters.")),
      );
      return;
    }

    setState(() => _isSaving = true);
    final payload = <String, dynamic>{
      "name": _nameCtrl.text.trim(),
      "fitnessGoal": _fitnessGoal,
    };
    final parsedAge = int.tryParse(_ageCtrl.text.trim());
    final parsedWeight = double.tryParse(_weightCtrl.text.trim());
    final parsedHeight = double.tryParse(_heightCtrl.text.trim());
    final parsedCal = int.tryParse(_calorieTargetCtrl.text.trim());
    final parsedPro = int.tryParse(_proteinTargetCtrl.text.trim());
    if (parsedAge != null && parsedAge > 0) payload["age"] = parsedAge;
    if (parsedWeight != null && parsedWeight > 0) payload["weightKg"] = parsedWeight;
    if (parsedHeight != null && parsedHeight > 0) payload["heightCm"] = parsedHeight;
    if (parsedCal != null && parsedCal > 0) payload["dailyCalorieTarget"] = parsedCal;
    if (parsedPro != null && parsedPro > 0) payload["dailyProteinTarget"] = parsedPro;

    final ok = await _api.updateUserProfile(payload);

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? "Profile & targets updated!" : "Failed to save profile.")),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscure = true;
    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text("Change Password", style: TextStyle(fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorMsg != null) ...[
                  ErrorMessage(message: errorMsg!),
                  const SizedBox(height: 10),
                ],
                InputField(
                  controller: currentCtrl,
                  label: "Current password",
                  obscureText: obscure,
                ),
                const SizedBox(height: 10),
                InputField(
                  controller: newCtrl,
                  label: "New password (min 8 chars)",
                  obscureText: obscure,
                ),
                const SizedBox(height: 10),
                InputField(
                  controller: confirmCtrl,
                  label: "Confirm new password",
                  obscureText: obscure,
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text("Show passwords", style: TextStyle(fontSize: 13)),
                  value: !obscure,
                  onChanged: (v) => setDialogState(() => obscure = !(v ?? false)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            PrimaryButton(
              label: "Update",
              fullWidth: false,
              onPressed: () async {
                if (newCtrl.text != confirmCtrl.text) {
                  setDialogState(() => errorMsg = "New passwords do not match.");
                  return;
                }
                final res = await _api.changePassword(currentCtrl.text, newCtrl.text);
                if (res["success"] == true) {
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Password updated securely.")),
                    );
                  }
                } else {
                  setDialogState(() => errorMsg = res["message"]?.toString());
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    await _api.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                tooltip: "Open Menu",
                icon: const Icon(Icons.menu_rounded),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text("Profile & Settings"),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout_rounded, color: AppTheme.errorRed),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: "Loading profile...")
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      // Profile Header Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.charcoal,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: AppTheme.primaryLime,
                              child: Text(
                                _nameCtrl.text.isNotEmpty ? _nameCtrl.text[0].toUpperCase() : "L",
                                style: const TextStyle(
                                  color: AppTheme.charcoal,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _nameCtrl.text.isNotEmpty ? _nameCtrl.text : "LiftLog Athlete",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _email,
                                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: (_isServerOnline ? AppTheme.primaryLime : AppTheme.errorRed)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 7,
                                    color: _isServerOnline ? AppTheme.primaryLime : AppTheme.errorRed,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _isServerOnline ? "Online" : "Offline",
                                    style: TextStyle(
                                      color: _isServerOnline ? AppTheme.primaryLime : AppTheme.errorRed,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Profile & Targets Form
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.card(context),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.border(context)),
                          boxShadow: AppTheme.shadow(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              "Personal Details & Daily Targets",
                              style: TextStyle(color: AppTheme.ink(context), fontSize: 15.5, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 14),
                            InputField(controller: _nameCtrl, label: "Full Name", prefixIcon: Icons.person_outline),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: InputField(controller: _ageCtrl, label: "Age", keyboardType: TextInputType.number)),
                                const SizedBox(width: 8),
                                Expanded(child: InputField(controller: _weightCtrl, label: "Weight (kg)", keyboardType: TextInputType.number)),
                                const SizedBox(width: 8),
                                Expanded(child: InputField(controller: _heightCtrl, label: "Height (cm)", keyboardType: TextInputType.number)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: ["muscle_gain", "fat_loss", "maintenance"].contains(_fitnessGoal)
                                  ? _fitnessGoal
                                  : "muscle_gain",
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: "Fitness Goal"),
                              items: const [
                                DropdownMenuItem(value: "muscle_gain", child: Text("Muscle Gain")),
                                DropdownMenuItem(value: "maintenance", child: Text("Maintenance")),
                                DropdownMenuItem(value: "fat_loss", child: Text("Fat Loss")),
                              ],
                              onChanged: (v) => setState(() => _fitnessGoal = v ?? "muscle_gain"),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: InputField(
                                    controller: _calorieTargetCtrl,
                                    label: "Calorie Target",
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: InputField(
                                    controller: _proteinTargetCtrl,
                                    label: "Protein (g)",
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: "Save Changes",
                              isLoading: _isSaving,
                              onPressed: _saveProfile,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Appearance (Light / Dark Mode)
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.card(context),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.border(context)),
                        ),
                        child: SwitchListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
                          secondary: Icon(
                            isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                            color: AppTheme.accent(context),
                          ),
                          title: Text("Dark Mode", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            isDark ? "Using dark theme" : "Using light theme",
                            style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
                          ),
                          activeThumbColor: AppTheme.charcoal,
                          activeTrackColor: AppTheme.primaryLime,
                          value: isDark,
                          onChanged: (val) => ThemeController.setDarkMode(val),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Security
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.card(context),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.border(context)),
                        ),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
                          leading: Icon(Icons.lock_reset_rounded, color: AppTheme.ink(context)),
                          title: Text("Change Password", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700)),
                          subtitle: Text("Update your bcrypt-secured account password", style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12)),
                          trailing: Icon(Icons.chevron_right, color: AppTheme.inkMuted(context)),
                          onTap: _showChangePasswordDialog,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Backend Server Configuration
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.card(context),
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          border: Border.all(color: AppTheme.border(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text("API Server Connection", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w800, fontSize: 14.5)),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: InputField(
                                    controller: _baseUrlCtrl,
                                    label: "Backend URL",
                                    hint: "http://localhost:5000",
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SecondaryButton(
                                  label: "Test",
                                  fullWidth: false,
                                  onPressed: () async {
                                    await _api.setBaseUrl(_baseUrlCtrl.text);
                                    await _loadProfile();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      OutlinedButton.icon(
                        onPressed: _handleLogout,
                        icon: const Icon(Icons.logout_rounded, color: AppTheme.errorRed),
                        label: const Text("Log Out", style: TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.w700)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.errorRed),
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

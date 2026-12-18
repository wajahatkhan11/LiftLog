import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';
import '../screens/exercise_library_screen.dart';
import '../screens/store_screen.dart';
import '../screens/onboarding_tutorial_screen.dart';
import '../screens/login_screen.dart';

/// Shared LiftLog Navigation Drawer containing Exercise Library, GymStore,
/// App Tutorial / Demo, Dark Mode switch, and Logout.
class LiftLogDrawer extends StatelessWidget {
  const LiftLogDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();
    final name = api.userName.isNotEmpty ? api.userName : "LiftLog Athlete";
    final email = api.userEmail.isNotEmpty ? api.userEmail : "Signed in";
    final isDark = AppTheme.isDark(context);

    return Drawer(
      backgroundColor: AppTheme.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Branded Header (always dark charcoal with lime accents)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkBackground : AppTheme.charcoal,
                borderRadius: const BorderRadius.only(topRight: Radius.circular(20)),
                border: isDark
                    ? const Border(bottom: BorderSide(color: AppTheme.darkDivider))
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const LiftLogLogo(size: 42, darkSurface: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                ),
                                children: [
                                  TextSpan(text: "Lift", style: TextStyle(color: Colors.white)),
                                  TextSpan(text: "Log", style: TextStyle(color: AppTheme.primaryLime)),
                                ],
                              ),
                            ),
                            const Text(
                              "Train Smarter. Track Everything.",
                              style: TextStyle(color: Colors.white60, fontSize: 11.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppTheme.primaryLime,
                          child: Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppTheme.charcoal,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                email,
                                style: const TextStyle(color: Colors.white60, fontSize: 11.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Drawer Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Text(
                      "MODULES",
                      style: TextStyle(
                        color: AppTheme.inkMuted(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.fitness_center_rounded,
                    title: "Exercise Library",
                    subtitle: "Browse, search & add exercises",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  _drawerItem(
                    context,
                    icon: Icons.storefront_rounded,
                    title: "GymStore",
                    subtitle: "Supplements, gear & PKR budget plan",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StoreScreen()),
                      );
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    child: Divider(height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Text(
                      "APPEARANCE & GUIDE",
                      style: TextStyle(
                        color: AppTheme.inkMuted(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    secondary: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.limeTint(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: AppTheme.accent(context),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      "Dark Mode",
                      style: TextStyle(
                        color: AppTheme.ink(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    subtitle: Text(
                      isDark ? "Dark theme active" : "Light theme active",
                      style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
                    ),
                    activeThumbColor: AppTheme.charcoal,
                    activeTrackColor: AppTheme.primaryLime,
                    value: isDark,
                    onChanged: (val) => ThemeController.setDarkMode(val),
                  ),
                  const SizedBox(height: 4),
                  _drawerItem(
                    context,
                    icon: Icons.play_circle_outline_rounded,
                    title: "App Tutorial & Demo",
                    subtitle: "Quick walkthrough of LiftLog features",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OnboardingTutorialScreen(isReplay: true),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Footer Logout
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(context);
                  await api.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout_rounded, color: AppTheme.errorRed, size: 18),
                label: const Text(
                  "Log Out",
                  style: TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.errorRed.withValues(alpha: 0.45)),
                  minimumSize: const Size(double.infinity, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.limeTint(context),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.accent(context), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: AppTheme.ink(context),
          fontWeight: FontWeight.w700,
          fontSize: 14.5,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: AppTheme.inkMuted(context), size: 20),
      onTap: onTap,
    );
  }
}

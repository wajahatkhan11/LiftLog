import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

/// Quick Server URL Settings button (allows phones on Wi-Fi to point to laptop IP before login).
class ServerSettingsButton extends StatelessWidget {
  const ServerSettingsButton({super.key});

  Future<void> _openServerDialog(BuildContext context) async {
    final api = ApiService();
    final ctrl = TextEditingController(text: api.baseUrl);
    String? statusText;
    bool? isOk;
    bool testing = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.card(ctx),
          title: Text(
            "Server Connection",
            style: TextStyle(color: AppTheme.ink(ctx), fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Enter your laptop's Wi-Fi IP and port (e.g. http://192.168.18.157:5000) so accounts and data sync live with MongoDB.",
                  style: TextStyle(color: AppTheme.inkSecondary(ctx), fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                InputField(
                  controller: ctrl,
                  label: "Backend Server URL",
                  hint: "http://192.168.18.157:5000",
                  prefixIcon: Icons.dns_outlined,
                ),
                if (statusText != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        isOk == true ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                        size: 16,
                        color: isOk == true ? AppTheme.successGreen : AppTheme.errorRed,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          statusText!,
                          style: TextStyle(
                            color: isOk == true ? AppTheme.successGreen : AppTheme.errorRed,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Close"),
            ),
            PrimaryButton(
              label: "Save & Test",
              isLoading: testing,
              fullWidth: false,
              onPressed: () async {
                setDialogState(() {
                  testing = true;
                  statusText = null;
                });
                await api.setBaseUrl(ctrl.text);
                final ok = await api.checkHealth();
                setDialogState(() {
                  testing = false;
                  isOk = ok;
                  statusText = ok
                      ? "Connected to LiftLog MongoDB server!"
                      : "Could not reach server. Check Wi-Fi & firewall.";
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: "Server URL Settings",
      icon: Icon(Icons.wifi_tethering_rounded, color: AppTheme.ink(context)),
      onPressed: () => _openServerDialog(context),
    );
  }
}

/// Reusable 1-tap Light / Dark Mode toggle icon button.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return IconButton(
      tooltip: dark ? "Switch to Light Mode" : "Switch to Dark Mode",
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: Icon(
          dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(dark),
          color: dark ? AppTheme.primaryLime : AppTheme.charcoal,
        ),
      ),
      onPressed: () => ThemeController.toggleTheme(),
    );
  }
}

/// Official LiftLog vector logo mark + optional wordmark & tagline.
/// Automatically adapts to Light & Dark mode so it is always clearly visible.
class LiftLogLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool showTagline;
  final bool? darkSurface;

  const LiftLogLogo({
    super.key,
    this.size = 44,
    this.showWordmark = false,
    this.showTagline = false,
    this.darkSurface,
  });

  @override
  Widget build(BuildContext context) {
    final onDark = darkSurface ?? AppTheme.isDark(context);

    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: onDark
            ? Border.all(color: AppTheme.primaryLime.withValues(alpha: 0.45), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: onDark ? 0.35 : 0.16),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.7, size * 0.7),
          painter: _LiftLogMarkPainter(),
        ),
      ),
    );

    if (!showWordmark && !showTagline) return mark;

    final titleColor = onDark ? Colors.white : AppTheme.charcoal;
    final subColor = onDark ? Colors.white70 : AppTheme.lightTextSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        if (showWordmark) ...[
          SizedBox(height: size * 0.2),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: (size * 0.42).clamp(18.0, 34.0),
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
              ),
              children: [
                TextSpan(text: "Lift", style: TextStyle(color: titleColor)),
                const TextSpan(text: "Log", style: TextStyle(color: AppTheme.primaryLime)),
              ],
            ),
          ),
        ],
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            "Train Smarter. Track Everything.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: subColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ],
    );
  }
}

class _LiftLogMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lime = Paint()..color = AppTheme.primaryLime;
    final white = Paint()..color = Colors.white;

    final w = size.width;
    final h = size.height;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.36, w * 0.12, h * 0.28),
        Radius.circular(w * 0.04),
      ),
      lime,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.84, h * 0.36, w * 0.12, h * 0.28),
        Radius.circular(w * 0.04),
      ),
      lime,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.19, h * 0.22, w * 0.14, h * 0.56),
        Radius.circular(w * 0.05),
      ),
      lime,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.67, h * 0.22, w * 0.14, h * 0.56),
        Radius.circular(w * 0.05),
      ),
      lime,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.33, h * 0.43, w * 0.34, h * 0.14),
        Radius.circular(w * 0.04),
      ),
      white,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.14), w * 0.06, lime);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppTheme.charcoal,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppTheme.charcoal),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.charcoal,
                  ),
                ),
              ),
            ],
          );

    final btn = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryLime,
        foregroundColor: AppTheme.charcoal,
        disabledBackgroundColor: AppTheme.primaryLime.withValues(alpha: 0.45),
        elevation: 0,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
      ),
      child: child,
    );

    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final ink = AppTheme.ink(context);
    final btn = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: AppTheme.card(context),
        side: BorderSide(color: AppTheme.border(context), width: 1.2),
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: ink),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14.5,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;

  const InputField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      style: TextStyle(color: AppTheme.ink(context), fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppTheme.inkMuted(context), size: 19)
            : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class LoadingIndicator extends StatelessWidget {
  final String? message;

  const LoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.accent(context),
              backgroundColor: AppTheme.limeTint(context),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5),
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorMessage({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final errColor = isDark ? const Color(0xFFFCA5A5) : AppTheme.errorRed;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.errorRed.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: errColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: errColor, fontSize: 13.5, fontWeight: FontWeight.w500),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text("Retry", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = product["productName"] ?? "Food Item";
    final brand = product["brand"] ?? "Generic";
    final category = product["category"] ?? "Food";
    final servingLabel = product["servingSizeLabel"] ?? "${product["servingSizeGrams"] ?? 100}g";
    final calories = product["calories"] ?? product["perServing"]?["calories"] ?? 0;
    final protein = product["protein"] ?? product["perServing"]?["protein"] ?? 0;
    final carbs = product["carbohydrates"] ?? product["perServing"]?["carbohydrates"] ?? 0;
    final fat = product["fat"] ?? product["perServing"]?["fat"] ?? 0;
    final price = product["price"];
    final currency = product["currency"] ?? "PKR";

    final ink = AppTheme.ink(context);
    final accent = AppTheme.accent(context);

    return Material(
      color: AppTheme.card(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(color: AppTheme.border(context)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.limeTint(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.restaurant_menu, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 15),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "$brand  •  $servingLabel",
                        style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 12.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.isDark(context) ? AppTheme.primaryLime : AppTheme.charcoal,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "$calories kcal",
                    style: TextStyle(
                      color: AppTheme.isDark(context) ? AppTheme.charcoal : AppTheme.primaryLime,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _macroChip("P: ${protein}g", accent),
                _macroChip("C: ${carbs}g", AppTheme.accentBlue),
                _macroChip("F: ${fat}g", AppTheme.warningOrange),
                _macroChip(category, AppTheme.inkSecondary(context)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  price != null ? "$currency $price" : "Price unavailable",
                  style: TextStyle(
                    color: price != null ? ink : AppTheme.inkMuted(context),
                    fontSize: 12,
                    fontWeight: price != null ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_circle, color: accent, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      "Add to Log",
                      style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _macroChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class NutritionCard extends StatelessWidget {
  final int consumedCalories;
  final int targetCalories;
  final double protein;
  final double targetProtein;
  final double carbs;
  final double targetCarbs;
  final double fat;
  final double targetFat;
  final VoidCallback? onAddFood;
  final VoidCallback? onScanFood;

  const NutritionCard({
    super.key,
    required this.consumedCalories,
    required this.targetCalories,
    required this.protein,
    required this.targetProtein,
    required this.carbs,
    required this.targetCarbs,
    required this.fat,
    required this.targetFat,
    this.onAddFood,
    this.onScanFood,
  });

  @override
  Widget build(BuildContext context) {
    final safeTarget = targetCalories > 0 ? targetCalories : 2400;
    final progress = (consumedCalories / safeTarget).clamp(0.0, 1.0);
    final remaining = (safeTarget - consumedCalories).clamp(0, safeTarget);
    final ink = AppTheme.ink(context);
    final accent = AppTheme.accent(context);

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: AppTheme.shadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Daily Nutrition",
                      style: TextStyle(
                        color: AppTheme.inkSecondary(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "$consumedCalories",
                              style: TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.w900),
                            ),
                            TextSpan(
                              text: " / $safeTarget kcal",
                              style: TextStyle(
                                color: AppTheme.inkMuted(context),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.limeTint(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$remaining left",
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppTheme.cardAlt(context),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryLime),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _macroBar(context, "Protein", protein, targetProtein, accent)),
              const SizedBox(width: 12),
              Expanded(child: _macroBar(context, "Carbs", carbs, targetCarbs, AppTheme.accentBlue)),
              const SizedBox(width: 12),
              Expanded(child: _macroBar(context, "Fat", fat, targetFat, AppTheme.warningOrange)),
            ],
          ),
          if (onAddFood != null || onScanFood != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (onScanFood != null)
                  Expanded(
                    child: PrimaryButton(
                      label: "Scan Food",
                      icon: Icons.qr_code_scanner,
                      onPressed: onScanFood,
                    ),
                  ),
                if (onScanFood != null && onAddFood != null) const SizedBox(width: 10),
                if (onAddFood != null)
                  Expanded(
                    child: SecondaryButton(
                      label: "Search Food",
                      icon: Icons.search,
                      onPressed: onAddFood,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _macroBar(BuildContext context, String label, double value, double target, Color color) {
    final safeTarget = target > 0 ? target : 100;
    final pct = (value / safeTarget).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(
          "${value.toStringAsFixed(0)}g / ${safeTarget.toStringAsFixed(0)}g",
          style: TextStyle(color: AppTheme.ink(context), fontSize: 12, fontWeight: FontWeight.w700),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: AppTheme.cardAlt(context),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class WorkoutCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String volumeText;
  final String durationText;
  final VoidCallback? onTap;

  const WorkoutCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.volumeText,
    required this.durationText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.card(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(color: AppTheme.border(context)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.isDark(context) ? AppTheme.darkSurfaceSecondary : AppTheme.charcoal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.fitness_center, color: AppTheme.primaryLime, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  volumeText,
                  style: TextStyle(color: AppTheme.accent(context), fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  durationText,
                  style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class ScannerOverlay extends StatelessWidget {
  final String instruction;

  const ScannerOverlay({
    super.key,
    this.instruction = "Place the product barcode or QR code inside the frame",
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 260,
              height: 170,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryLime, width: 3),
              ),
              child: Center(
                child: Container(
                  height: 2,
                  width: 220,
                  color: AppTheme.primaryLime.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.charcoal.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  instruction,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

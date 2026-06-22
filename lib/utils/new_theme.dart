// lib/utils/lux_theme.dart
//
// AsthmaGuard — Global Luxury Minimalist Design System
// Single source of truth for every colour, spacing, and style constant used
// across ALL screens.  Import this file anywhere you need a design token.

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// COLOUR PALETTE
// ─────────────────────────────────────────────────────────────────────────────

class LuxColors {
  LuxColors._();

  // Surface / background
  static const Color ivoryBase  = Color(0xFFFAF8F5);
  static const Color ivoryDeep  = Color(0xFFF0ECE4);
  static const Color softSilver = Color(0xFFE8E6E1);
  static const Color cloudWhite = Color(0xFFFFFFFF);

  // Text
  static const Color obsidian   = Color(0xFF1C1C1E);   // primary text
  static const Color slateText  = Color(0xFF4A4A58);   // secondary text
  static const Color mutedText  = Color(0xFF8E8E98);   // captions / labels

  // Brand accent — restrained teal
  static const Color teal       = Color(0xFF00A9A5);
  static const Color tealDark   = Color(0xFF0D7377);

  // Risk tones — desaturated for premium feel
  static const Color riskLow      = Color(0xFF2D6A4F);
  static const Color riskModerate = Color(0xFFA0522D);
  static const Color riskHigh     = Color(0xFF8B3A3A);
  static const Color riskCritical = Color(0xFF6B1A1A);

  // Status helpers
  static const Color successGreen = Color(0xFF2D6A4F);
  static const Color alertAmber   = Color(0xFFA0522D);
  static const Color dangerRed    = Color(0xFF8B3A3A);

  // Dark-mode surface override
  static const Color darkSurface  = Color(0xFF1E1E20);
  static const Color darkCard     = Color(0xFF2A2A2C);
  static const Color darkBorder   = Color(0xFF3A3A3C);

  // Returns the correct risk colour for any [RiskLevel] value
  // (imported from prediction_provider.dart — no circular dep needed here
  //  because we just pass a Color in from the caller)
  static Color riskTint(Color base) => base; // identity pass-through; callers
                                             // use the named constants above.
}

// ─────────────────────────────────────────────────────────────────────────────
// SPACING SCALE
// ─────────────────────────────────────────────────────────────────────────────

class LuxSpacing {
  LuxSpacing._();

  static const double xs   =  4.0;
  static const double sm   =  8.0;
  static const double md   = 16.0;
  static const double lg   = 24.0;
  static const double xl   = 32.0;
  static const double xxl  = 48.0;

  // Standard screen padding
  static const EdgeInsets screenPadding =
      EdgeInsets.fromLTRB(16, 16, 16, 100);
  static const EdgeInsets formPadding   = EdgeInsets.all(16);
}

// ─────────────────────────────────────────────────────────────────────────────
// BORDER RADII
// ─────────────────────────────────────────────────────────────────────────────

class LuxRadius {
  LuxRadius._();

  static const double sm  = 10.0;
  static const double md  = 14.0;
  static const double lg  = 20.0;
  static const double pill= 30.0;

  static BorderRadius get card    => BorderRadius.circular(md);
  static BorderRadius get panel   => BorderRadius.circular(lg);
  static BorderRadius get chip    => BorderRadius.circular(pill);
  static BorderRadius get button  => BorderRadius.circular(sm);
}

// ─────────────────────────────────────────────────────────────────────────────
// SHADOW / ELEVATION
// ─────────────────────────────────────────────────────────────────────────────

class LuxShadow {
  LuxShadow._();

  static List<BoxShadow> get card => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get elevated => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 6),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// COMMON WIDGET HELPERS
// ─────────────────────────────────────────────────────────────────────────────

/// A clean divider with the silver border colour — use everywhere instead of
/// a raw [Divider] so the whole app stays consistent.
class LuxDivider extends StatelessWidget {
  const LuxDivider({super.key, this.indent = 0});
  final double indent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(
      height: 1,
      thickness: 1,
      indent: indent,
      color: isDark ? LuxColors.darkBorder : LuxColors.softSilver,
    );
  }
}

/// Section header with fine letter-spacing — replaces every ad-hoc
/// `titleLarge + Divider` pattern.
class LuxSectionHeader extends StatelessWidget {
  const LuxSectionHeader(this.title, {super.key, this.topPadding = 24});
  final String title;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
          color: isDark ? LuxColors.mutedText : LuxColors.slateText,
        ),
      ),
    );
  }
}

/// Reusable luxury card container — ivory background, subtle border.
class LuxCard extends StatelessWidget {
  const LuxCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg    = isDark ? LuxColors.darkCard  : LuxColors.cloudWhite;
    final border= isDark ? LuxColors.darkBorder: LuxColors.softSilver;

    return Material(
      color: bg,
      borderRadius: LuxRadius.card,
      child: InkWell(
        borderRadius: LuxRadius.card,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: LuxRadius.card,
            border: Border.all(color: border),
            boxShadow: isDark ? null : LuxShadow.card,
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// One-line info row used in profile, treatment detail, etc.
class LuxInfoRow extends StatelessWidget {
  const LuxInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String   label;
  final String   value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              size: 15,
              color: isDark ? LuxColors.mutedText : LuxColors.slateText),
          const SizedBox(width: 8),
          Text('$label: ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : LuxColors.obsidian,
              )),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? LuxColors.mutedText
                    : LuxColors.slateText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Primary CTA button — dark fill, rounded corners, no elevation.
class LuxPrimaryButton extends StatelessWidget {
  const LuxPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String      label;
  final VoidCallback? onPressed;
  final bool        isLoading;
  final IconData?   icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: LuxColors.obsidian,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: LuxRadius.button),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : icon != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18),
                      const SizedBox(width: 8),
                      Text(label,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  )
                : Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }
}

/// Outlined ghost button — used for secondary actions.
class LuxOutlineButton extends StatelessWidget {
  const LuxOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
  });

  final String      label;
  final VoidCallback? onPressed;
  final IconData?   icon;
  final bool        destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? LuxColors.dangerRed : LuxColors.obsidian;
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.4)),
          shape: RoundedRectangleBorder(borderRadius: LuxRadius.button),
        ),
        child: icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16),
                  const SizedBox(width: 8),
                  Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              )
            : Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
      ),
    );
  }
}

/// Luxury AppBar — returns a [PreferredSizeWidget] to drop straight into
/// Scaffold's appBar parameter.
PreferredSizeWidget luxAppBar({
  required BuildContext context,
  required String title,
  List<Widget>? actions,
  bool showBack = true,
  Color? backgroundColor,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final bg = backgroundColor ??
      (isDark ? LuxColors.darkSurface : LuxColors.ivoryBase);

  return AppBar(
    backgroundColor: bg,
    foregroundColor: isDark ? Colors.white : LuxColors.obsidian,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    automaticallyImplyLeading: showBack,
    title: Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: isDark ? Colors.white : LuxColors.obsidian,
      ),
    ),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: isDark ? LuxColors.darkBorder : LuxColors.softSilver,
      ),
    ),
    actions: actions,
  );
}

/// Luxury input decoration — ivory fill, silver border, tight padding.
InputDecoration luxInputDecoration({
  required String label,
  String? hint,
  Widget? prefix,
  bool isDark = false,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    filled: true,
    fillColor: isDark ? LuxColors.darkCard : LuxColors.ivoryBase,
    labelStyle: TextStyle(
      fontSize: 13,
      color: isDark ? LuxColors.mutedText : LuxColors.slateText,
    ),
    hintStyle: TextStyle(
      fontSize: 13,
      color: isDark ? LuxColors.darkBorder : LuxColors.mutedText,
    ),
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: LuxRadius.button,
      borderSide: BorderSide(
          color: isDark ? LuxColors.darkBorder : LuxColors.softSilver),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: LuxRadius.button,
      borderSide: const BorderSide(color: LuxColors.teal, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: LuxRadius.button,
      borderSide: const BorderSide(color: LuxColors.dangerRed),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: LuxRadius.button,
      borderSide:
          const BorderSide(color: LuxColors.dangerRed, width: 1.5),
    ),
  );
}
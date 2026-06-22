import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/providers/subscription_provider.dart';
import 'package:asthmaguard2/utils/theme.dart';

// ── Backend configuration ─────────────────────────────────────────────────────
// Replace XX with your machine's LAN IP while developing.
// Switch to your production domain before releasing to the store.
const String _kCheckoutEndpoint =
    'http://192.168.1.XX:8000/api/payments/checkout';

// ─────────────────────────────────────────────────────────────────────────────
// Entry-point: wraps any child screen behind a premium gate.
//
// Usage (drop-in replacement everywhere PredictionScreen is pushed):
//
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => const PremiumGate(child: PredictionScreen()),
//   ));
//
// ─────────────────────────────────────────────────────────────────────────────
class PremiumGate extends StatelessWidget {
  const PremiumGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isPremium = context.watch<SubscriptionProvider>().isPremium;
    return isPremium ? child : const PaywallScreen();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Paywall screen
// ─────────────────────────────────────────────────────────────────────────────
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen>
    with SingleTickerProviderStateMixin {
  /// Which plan is currently highlighted: 0 = monthly, 1 = yearly.
  int _selectedPlan = 0;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Colours ────────────────────────────────────────────────────────────────

  static const Color _gold = Color(0xFFFFBF00);
  static const Color _goldDark = Color(0xFFFFD54F);
  static const Color _primary = AppTheme.primaryColor;

  Color _accentColor(bool isDark) => isDark ? _goldDark : _gold;

  // Light-mode hero gradient: deep teal → rich teal
  // Dark-mode hero gradient: very deep navy-teal → almost-black teal
  List<Color> _heroGradient(bool isDark) => isDark
      ? const [Color(0xFF012E2D), Color(0xFF001A1A)]
      : const [Color(0xFF007C79), Color(0xFF00A9A5)];

  // ── Payment flow ──────────────────────────────────────────────────────────

  /// Locks the UI, hits the Chargily checkout endpoint, then either opens the
  /// secure browser payment page or surfaces a bilingual error to the user.
  Future<void> _onSubscribe() async {
    final l10n = AppLocalizations.of(context)!;
    final planType = _selectedPlan == 0 ? 'monthly' : 'yearly';

    // ── 1. Show native loading dialog ────────────────────────────────────────
    // Use a local navigator key so we can pop the dialog even if the widget
    // is no longer the top route by the time the response arrives.
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false, // user cannot dismiss manually
      builder: (_) => const _LoadingDialog(),
    );

    try {
      // ── 2. POST to backend ─────────────────────────────────────────────────
      final response = await http.post(
        Uri.parse(_kCheckoutEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'plan_type': planType}),
      );

      // ── 3a. Dismiss the loading dialog ─────────────────────────────────────
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      // ── 3b. Handle response ────────────────────────────────────────────────
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final checkoutUrl = body['checkout_url'] as String?;

        if (checkoutUrl == null || checkoutUrl.isEmpty) {
          _showErrorSnackBar(l10n);
          return;
        }

        final uri = Uri.parse(checkoutUrl);
        final canOpen = await canLaunchUrl(uri);
        if (canOpen) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          if (!mounted) return;
          _showErrorSnackBar(l10n);
        }
      } else {
        // Server returned a non-200 status (4xx / 5xx).
        _showErrorSnackBar(l10n);
      }
    } catch (e) {
      // ── 4. Catch network / parsing exceptions ──────────────────────────────
      // Always dismiss the dialog before showing any error UI.
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _showErrorSnackBar(l10n);
      }
    }
  }

  /// Shows a bilingual (FR / AR) error SnackBar.
  void _showErrorSnackBar(AppLocalizations l10n) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Erreur de connexion au serveur\nخطأ في الاتصال بالخادم',
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      // Transparent AppBar — just a back chevron
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
            color: theme.colorScheme.onSurface,
            size: 20,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Hero banner ───────────────────────────────────────────────
              _HeroBanner(
                isDark: isDark,
                gradient: _heroGradient(isDark),
                accentColor: _accentColor(isDark),
                l10n: l10n,
              ),

              const SizedBox(height: 28),

              // ── Feature list ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _FeatureList(
                  isDark: isDark,
                  accentColor: _accentColor(isDark),
                  l10n: l10n,
                ),
              ),

              const SizedBox(height: 28),

              // ── Plan selector ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _PlanSelector(
                  selectedPlan: _selectedPlan,
                  isDark: isDark,
                  accentColor: _accentColor(isDark),
                  theme: theme,
                  l10n: l10n,
                  onPlanChanged: (v) => setState(() => _selectedPlan = v),
                ),
              ),

              const SizedBox(height: 28),

              // ── CTA button ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _CtaButton(
                  selectedPlan: _selectedPlan,
                  l10n: l10n,
                  onTap: _onSubscribe,
                ),
              ),

              const SizedBox(height: 16),

              // ── Restore link ──────────────────────────────────────────────
              Center(
                child: TextButton(
                  onPressed: () {
                    // TODO: implement restore logic
                  },
                  child: Text(
                    l10n.paywallRestore,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ── Payment methods footer ────────────────────────────────────
              _PaymentFooter(isDark: isDark, l10n: l10n, theme: theme),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero banner
// ─────────────────────────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.isDark,
    required this.gradient,
    required this.accentColor,
    required this.l10n,
  });

  final bool isDark;
  final List<Color> gradient;
  final Color accentColor;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        // Gently round the bottom edge only
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Crown icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.workspace_premium_rounded,
                color: accentColor, size: 40),
          ),
          const SizedBox(height: 16),
          // Title
          Text(
            l10n.paywallTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 12),
          // Subtitle
          Text(
            l10n.paywallSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature list
// ─────────────────────────────────────────────────────────────────────────────
class _FeatureList extends StatelessWidget {
  const _FeatureList({
    required this.isDark,
    required this.accentColor,
    required this.l10n,
  });

  final bool isDark;
  final Color accentColor;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final features = [
      (Icons.query_stats_rounded, l10n.paywallFeature1),
      (Icons.calendar_month_rounded, l10n.paywallFeature2),
      (Icons.eco_rounded, l10n.paywallFeature3),
      (Icons.history_rounded, l10n.paywallFeature4),
    ];

    return Column(
      children: features
          .map((f) => _FeatureRow(
                icon: f.$1,
                text: f.$2,
                accentColor: accentColor,
                isDark: isDark,
              ))
          .toList(),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.text,
    required this.accentColor,
    required this.isDark,
  });

  final IconData icon;
  final String text;
  final Color accentColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(isDark ? 0.12 : 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          Icon(Icons.check_circle_rounded,
              color: AppTheme.primaryColor, size: 20),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Plan selector (Monthly / Yearly cards)
// ─────────────────────────────────────────────────────────────────────────────
class _PlanSelector extends StatelessWidget {
  const _PlanSelector({
    required this.selectedPlan,
    required this.isDark,
    required this.accentColor,
    required this.theme,
    required this.l10n,
    required this.onPlanChanged,
  });

  final int selectedPlan;
  final bool isDark;
  final Color accentColor;
  final ThemeData theme;
  final AppLocalizations l10n;
  final ValueChanged<int> onPlanChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Monthly
        _PlanCard(
          isSelected: selectedPlan == 0,
          isDark: isDark,
          accentColor: accentColor,
          theme: theme,
          planLabel: l10n.paywallMonthlyLabel,
          price: l10n.paywallMonthlyPrice,
          badgeText: l10n.paywallMonthlyBadge,
          badgeIsHighlight: false,
          onTap: () => onPlanChanged(0),
        ),
        const SizedBox(height: 12),
        // Yearly
        _PlanCard(
          isSelected: selectedPlan == 1,
          isDark: isDark,
          accentColor: accentColor,
          theme: theme,
          planLabel: l10n.paywallYearlyLabel,
          price: l10n.paywallYearlyPrice,
          badgeText: l10n.paywallYearlyBadge,
          badgeIsHighlight: true,
          mostPopularLabel: l10n.paywallMostPopular,
          onTap: () => onPlanChanged(1),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.isSelected,
    required this.isDark,
    required this.accentColor,
    required this.theme,
    required this.planLabel,
    required this.price,
    required this.badgeText,
    required this.badgeIsHighlight,
    required this.onTap,
    this.mostPopularLabel,
  });

  final bool isSelected;
  final bool isDark;
  final Color accentColor;
  final ThemeData theme;
  final String planLabel;
  final String price;
  final String badgeText;
  final bool badgeIsHighlight;
  final VoidCallback onTap;
  final String? mostPopularLabel;

  Color get _cardBg => isDark ? const Color(0xFF1E2A2A) : Colors.white;

  Color get _selectedBorder => AppTheme.primaryColor;

  @override
  Widget build(BuildContext context) {
    final border = isSelected
        ? Border.all(color: _selectedBorder, width: 2)
        : Border.all(
            color: theme.dividerColor.withOpacity(0.5),
            width: 1.5,
          );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? const Color(0xFF00A9A5).withOpacity(0.1)
                  : AppTheme.primaryColor.withOpacity(0.05))
              : _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: border,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            // Radio indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : theme.colorScheme.onSurface.withOpacity(0.35),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),

            // Plan label + price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: label + "most popular" chip
                  Row(
                    children: [
                      Text(
                        planLabel,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (mostPopularLabel != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            mostPopularLabel!,
                            style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    price,
                    style: TextStyle(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : theme.colorScheme.onSurface.withOpacity(0.65),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Badge
            _PlanBadge(
              text: badgeText,
              isHighlight: badgeIsHighlight,
              accentColor: accentColor,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({
    required this.text,
    required this.isHighlight,
    required this.accentColor,
    required this.isDark,
  });

  final String text;
  final bool isHighlight;
  final Color accentColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    // Highlight badge (yearly "Save 25%") → amber/gold tones
    // Standard badge (monthly free trial) → primary teal tones
    final bg = isHighlight
        ? accentColor.withOpacity(isDark ? 0.18 : 0.15)
        : AppTheme.primaryColor.withOpacity(isDark ? 0.18 : 0.12);
    final fg = isHighlight ? accentColor : AppTheme.primaryColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CTA button
// Accepts an async callback so the button can disable itself while the
// network request is in flight — preventing double-taps.
// ─────────────────────────────────────────────────────────────────────────────
class _CtaButton extends StatefulWidget {
  const _CtaButton({
    required this.selectedPlan,
    required this.l10n,
    required this.onTap,
  });

  final int selectedPlan;
  final AppLocalizations l10n;
  final Future<void> Function() onTap;

  @override
  State<_CtaButton> createState() => _CtaButtonState();
}

class _CtaButtonState extends State<_CtaButton> {
  bool _busy = false;

  Future<void> _handleTap() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        // Passing null disables the button and shows the system disabled style.
        onPressed: _busy ? null : _handleTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.55),
          elevation: 4,
          shadowColor: AppTheme.primaryColor.withOpacity(0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                widget.selectedPlan == 0
                    ? widget.l10n.paywallCta
                    : widget.l10n.paywallCtaYearly,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Payment methods footer
// ─────────────────────────────────────────────────────────────────────────────
class _PaymentFooter extends StatelessWidget {
  const _PaymentFooter({
    required this.isDark,
    required this.l10n,
    required this.theme,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final ThemeData theme;

  // Surface colours that read clearly in both light and dark
  Color get _chipBg =>
      isDark ? const Color(0xFF1E2A2A) : const Color(0xFFF0F4F4);
  Color get _chipBorder =>
      isDark ? const Color(0xFF2E4040) : const Color(0xFFD0E0E0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Terms line
          Text(
            l10n.paywallTerms,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.45),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          // Payment brand chips row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PaymentChip(
                label: 'EDAHABIA',
                sublabel: 'Algérie Poste',
                icon: Icons.credit_card_rounded,
                iconColor: const Color(0xFF006A4E), // Algeria Post green
                chipBg: _chipBg,
                chipBorder: _chipBorder,
                theme: theme,
              ),
              const SizedBox(width: 10),
              _PaymentChip(
                label: 'CIB',
                sublabel: 'Carte Interbancaire',
                icon: Icons.account_balance_rounded,
                iconColor: const Color(0xFF0057A8), // CIB corporate blue
                chipBg: _chipBg,
                chipBorder: _chipBorder,
                theme: theme,
              ),
              const SizedBox(width: 10),
              // Chargily secure badge
              _PaymentChip(
                label: 'Chargily',
                sublabel: 'Paiement sécurisé',
                icon: Icons.verified_user_rounded,
                iconColor: AppTheme.primaryColor,
                chipBg: _chipBg,
                chipBorder: _chipBorder,
                theme: theme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentChip extends StatelessWidget {
  const _PaymentChip({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.iconColor,
    required this.chipBg,
    required this.chipBorder,
    required this.theme,
  });

  final String label;
  final String sublabel;
  final IconData icon;
  final Color iconColor;
  final Color chipBg;
  final Color chipBorder;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: chipBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: chipBorder, width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            sublabel,
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.45),
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading dialog — shown while the checkout POST is in flight.
// barrierDismissible is set to false at the showDialog call-site so this
// cannot be accidentally dismissed by a back-swipe or tap outside.
// ─────────────────────────────────────────────────────────────────────────────
class _LoadingDialog extends StatelessWidget {
  const _LoadingDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor:
          isDark ? const Color(0xFF1E2A2A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              strokeWidth: 3,
            ),
            const SizedBox(height: 20),
            Text(
              'Connexion sécurisée…',
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
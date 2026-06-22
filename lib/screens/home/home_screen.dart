import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/providers/subscription_provider.dart';
import 'package:asthmaguard2/screens/air_quality/air_quality_screen.dart';
import 'package:asthmaguard2/screens/home/dashboard_screen.dart';
import 'package:asthmaguard2/screens/prediction/prediction_history_screen.dart';
import 'package:asthmaguard2/screens/prediction/prediction_screen.dart';
import 'package:asthmaguard2/screens/traitement/traitement_list_screen.dart';
import 'package:asthmaguard2/screens/profile/profile_screen.dart';
import 'package:asthmaguard2/screens/settings/settings_screen.dart';
import 'package:asthmaguard2/screens/subscription/paywall_screen.dart';
import 'package:asthmaguard2/screens/watch/watch_connection_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/screens/medical_record/medical_record_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bottomNavIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const AirQualityScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isPremium = context.watch<SubscriptionProvider>().isPremium;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            SvgPicture.asset(
              'assets/images/app_icon.png',
              height: 32,
              colorFilter:
                  const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
            const SizedBox(width: 8),
            Text(l10n.appTitle),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _bottomNavIndex,
        children: _screens,
      ),

       bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: (index) {
          setState(() {
            _bottomNavIndex = index;
          });
        },
        backgroundColor: theme.colorScheme.surface,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n.dashboard,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map_outlined),
            activeIcon: const Icon(Icons.map),
            label: l10n.airQuality, // Map
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),


      drawer: _AppDrawer(
        currentIndex: _bottomNavIndex,
        isPremium: isPremium,
        userName: user?.userName ?? 'User',
        userEmail: user?.email ?? '',
        onTabChanged: (index) {
          setState(() => _bottomNavIndex = index);
          Navigator.pop(context);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawer widget — extracted for clarity and testability
// ─────────────────────────────────────────────────────────────────────────────

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.currentIndex,
    required this.isPremium,
    required this.userName,
    required this.userEmail,
    required this.onTabChanged,
  });

  final int currentIndex;
  final bool isPremium;
  final String userName;
  final String userEmail;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return Drawer(
      // Drawer background adapts automatically through theme.
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ── User header ──────────────────────────────────────────────────
          _DrawerHeader(
            userName: userName,
            userEmail: userEmail,
            isPremium: isPremium,
            theme: theme,
          ),

          // ── Premium promo card (free users only) ─────────────────────────
          if (!isPremium)
            _PremiumPromoCard(isDark: isDark, l10n: l10n, theme: theme),

          const SizedBox(height: 4),

          // ── Navigation items ─────────────────────────────────────────────
          _DrawerItem(
            icon: Icons.dashboard_outlined,
            label: l10n.dashboard,
            selected: currentIndex == 0,
            onTap: () => onTabChanged(0),
          ),
          _DrawerItem(
            icon: Icons.show_chart_outlined,
            label: l10n.predictionTitle,
            //selected: currentIndex == 1,
            showPremiumBadge: !isPremium,
            badgeLabel: l10n.premiumBadge,
            theme: theme,
            onTap: () {
              Navigator.pop(context);
              if (isPremium) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PredictionScreen(),
                  ),
                );
              } else {
                // Free user — intercept and redirect to the paywall.
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaywallScreen()),
                );
              }
            },
          ),
          _DrawerItem(
            icon: Icons.history_outlined,
            label: l10n.predictionHistory,
            showPremiumBadge: !isPremium,
            badgeLabel: l10n.premiumBadge,
            theme: theme,
            onTap: () {
              Navigator.pop(context);
              if (isPremium) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PredictionHistoryScreen(),
                  ),
                );
              } else {
                // Free user — intercept and redirect to the paywall.
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaywallScreen()),
                );
              }
            },
          ),
          _DrawerItem(
            icon: Icons.medical_services_outlined,
            label: l10n.traitements,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TraitementListScreen()),
              );
            },
          ),

        _DrawerItem(
            icon: Icons.assignment_outlined, // Une icône de dossier/bilan bien adaptée
            label: l10n.medicalRecord,       // Assure-toi d'avoir défini 'medicalRecord' dans ton fichier .arb
            onTap: () {
              Navigator.pop(context); // Ferme le menu latéral proprement
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MedicalRecordScreen(),
                ),
              );
            },
          ),

          _DrawerItem(
            icon: Icons.air_outlined,
            label: l10n.airQuality,
            selected: currentIndex == 1,
            onTap: () => onTabChanged(1),
          ),
        
          _DrawerItem(
            icon: Icons.watch_outlined,
            label: l10n.connectSmartwatch,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WatchConnectionScreen(),
                ),
              );
            },
          ),

        

          const Divider(),

          _DrawerItem(
            icon: Icons.person_outline,
            label: l10n.profile,
            selected: currentIndex == 2,
            onTap: () => onTabChanged(2),
          ),
          _DrawerItem(
            icon: Icons.settings_outlined,
            label: l10n.settings,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          _DrawerItem(
            icon: Icons.logout,
            label: l10n.logout,
            onTap: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
            },
          ),


        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawer header with optional PRO crown
// ─────────────────────────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({
    required this.userName,
    required this.userEmail,
    required this.isPremium,
    required this.theme,
  });

  final String userName;
  final String userEmail;
  final bool isPremium;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final initial =
        userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    return DrawerHeader(
      decoration: BoxDecoration(color: theme.colorScheme.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              if (isPremium)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC107),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.workspace_premium,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            userName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            userEmail,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Premium promotional card
// ─────────────────────────────────────────────────────────────────────────────

class _PremiumPromoCard extends StatelessWidget {
  const _PremiumPromoCard({
    required this.isDark,
    required this.l10n,
    required this.theme,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final ThemeData theme;

  // Gradient shifts cleanly between light and dark.
  // Light: warm teal-to-gold — prominent but not garish.
  // Dark:  deep teal-to-amber — glows against the dark surface without blowing out.
  List<Color> get _gradientColors => isDark
      ? const [Color(0xFF004D4B), Color(0xFF1A3A00)]
      : const [Color(0xFF00A9A5), Color(0xFF5D7C00)];

  Color get _ctaColor =>
      isDark ? const Color(0xFFFFD54F) : const Color(0xFFFFC107);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Material(
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        color: Colors.transparent,
        child: InkWell(
          // TODO: Replace with Navigator push to your PaywallScreen
          onTap: () => _openPaywall(context),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Star / crown icon
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      color: _ctaColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Text column — fills available space and respects RTL
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.upgradeToPro,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.upgradeToProSubtitle,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // CTA chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _ctaColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l10n.upgradeToProCta,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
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

  void _openPaywall(BuildContext context) {
    // Close the drawer first so it slides away cleanly behind the new route.
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaywallScreen()),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single drawer list-tile with optional PRO badge
// ─────────────────────────────────────────────────────────────────────────────

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.showPremiumBadge = false,
    this.badgeLabel,
    this.theme,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool showPremiumBadge;
  final String? badgeLabel;
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = theme ?? Theme.of(context);
    final isDark = resolvedTheme.brightness == Brightness.dark;

    // Badge colors — amber works in both light and dark.
    const Color badgeBg = Color(0xFFFFC107);
    const Color badgeFg = Color(0xFF212121);

    return ListTile(
      leading: Icon(icon),
      selected: selected,
      onTap: onTap,
      title: Row(
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (showPremiumBadge && badgeLabel != null) ...[
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                // Slightly softer in dark mode so it doesn't overpower.
                color: isDark
                    ? badgeBg.withOpacity(0.85)
                    : badgeBg,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                badgeLabel!,
                style: const TextStyle(
                  color: badgeFg,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
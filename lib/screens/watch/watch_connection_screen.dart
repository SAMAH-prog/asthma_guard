import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../models/watch_health_data.dart';
import '../../providers/smartwatch_provider.dart';

class WatchConnectionScreen extends StatelessWidget {
  const WatchConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Consumer<SmartwatchProvider>(
            builder: (context, provider, child) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, l10n),
                    const SizedBox(height: 18),
                    _brandRow(context),
                    const SizedBox(height: 18),
                    _statusCard(context, provider, l10n),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.watch_rounded),
                            label: Text(l10n.connectSmartwatch),
                            onPressed:
                                provider.status ==
                                    SmartwatchProviderStatus.loading
                                ? null
                                : () => provider.connectWatch(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed:
                              provider.status ==
                                  SmartwatchProviderStatus.loading
                              ? null
                              : () => provider.refreshWatchData(),
                          child: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                    if (provider.errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.error.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.errorMessage!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (Platform.isAndroid) ...[
                                  _ActionButton(
                                    label: 'Huawei Health',
                                    icon: Icons.favorite_outline,
                                    onPressed: () => _launchHealthApp(
                                      'com.huawei.health',
                                      'https://play.google.com/store/apps/details?id=com.huawei.health',
                                    ),
                                  ),
                                  _ActionButton(
                                    label: 'Health Connect',
                                    icon: Icons.health_and_safety,
                                    onPressed: () => _openHealthSettings(),
                                  ),
                                  _ActionButton(
                                    label: 'Samsung Health',
                                    icon: Icons.watch,
                                    onPressed: () => _launchHealthApp(
                                      'com.sec.android.app.shealth',
                                      'https://play.google.com/store/apps/details?id=com.sec.android.app.shealth',
                                    ),
                                  ),
                                  _ActionButton(
                                    label: 'Google Fit',
                                    icon: Icons.directions_run,
                                    onPressed: () => _launchHealthApp(
                                      'com.google.android.apps.fitness',
                                      'https://play.google.com/store/apps/details?id=com.google.android.apps.fitness',
                                    ),
                                  ),
                                ] else ...[
                                  _ActionButton(
                                    label: 'Réglages santé',
                                    icon: Icons.settings,
                                    onPressed: () => _openHealthSettings(),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (provider.watchHealthData != null)
                      _dataSummary(context, provider.watchHealthData!, l10n),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.smartwatchConnection,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.authorizeHealthData,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _brandRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _BrandChip(label: l10n.appleWatch, icon: Icons.watch),
        _BrandChip(label: l10n.samsungGalaxyWatch, icon: Icons.sensors),
        _BrandChip(label: l10n.huaweiWatch, icon: Icons.favorite_outline),
        _BrandChip(label: l10n.wearOS, icon: Icons.bluetooth_connected),
      ],
    );
  }

  Widget _statusCard(
    BuildContext context,
    SmartwatchProvider provider,
    AppLocalizations l10n,
  ) {
    final statusText = _statusText(provider.status, l10n);
    final statusColor = provider.status == SmartwatchProviderStatus.connected
        ? const Color(0xFF39B27A)
        : Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
            Theme.of(context).colorScheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              provider.status == SmartwatchProviderStatus.connected
                  ? Icons.check_circle_rounded
                  : Icons.sync_rounded,
              color: statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (provider.watchHealthData != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last sync: ${provider.watchHealthData!.timestamp.toString().split('.')[0]}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (provider.status == SmartwatchProviderStatus.loading)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  String _statusText(SmartwatchProviderStatus status, AppLocalizations l10n) {
    switch (status) {
      case SmartwatchProviderStatus.idle:
        return l10n.watchNotConnected;
      case SmartwatchProviderStatus.loading:
        return l10n.connecting;
      case SmartwatchProviderStatus.connected:
        return l10n.watchConnected;
      case SmartwatchProviderStatus.disconnected:
        return l10n.watchDisconnected;
      case SmartwatchProviderStatus.error:
        return l10n.connectionError;
    }
  }

  Future<void> _openHealthSettings() async {
    if (Platform.isAndroid) {
      final healthConnectUri = Uri.parse(
        'android.settings.HEALTH_CONNECT_SETTINGS',
      );
      if (await canLaunchUrl(healthConnectUri)) {
        await launchUrl(healthConnectUri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    final settingsUri = Uri.parse(
      Platform.isIOS
          ? 'app-settings:'
          : 'android.settings.APPLICATION_DETAILS_SETTINGS',
    );
    if (await canLaunchUrl(settingsUri)) {
      await launchUrl(settingsUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchHealthApp(String packageName, String storeUrl) async {
    final appUri = Uri.parse('android-app://$packageName');
    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
      return;
    }

    final storeUri = Uri.parse(storeUrl);
    if (await canLaunchUrl(storeUri)) {
      await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _dataSummary(
    BuildContext context,
    WatchHealthData data,
    AppLocalizations l10n,
  ) {
    final metrics = [
      _MetricTile(
        label: l10n.avgHeartRate1h,
        value: data.heartRateAverage1h,
        unit: 'bpm',
        color: const Color(0xFF4D84FF),
      ),
      _MetricTile(
        label: l10n.heartRateVariability,
        value: data.heartRateVariability,
        unit: 'ms',
        color: const Color(0xFF1E6F7A),
      ),
      _MetricTile(
        label: l10n.bloodOxygen,
        value: data.spo2,
        unit: '%',
        color: const Color(0xFF39B27A),
      ),
      _MetricTile(
        label: l10n.nocturnalAwakenings,
        value: data.nocturnalAwakenings?.toDouble(),
        unit: '',
        color: const Color(0xFFF5A623),
      ),
      _MetricTile(
        label: l10n.steps30min,
        value: data.stepsLast30Minutes?.toDouble(),
        unit: 'steps',
        color: const Color(0xFF7B61FF),
      ),
      _MetricTile(
        label: l10n.activeMinutes,
        value: data.activeMinutesLast30Minutes?.toDouble(),
        unit: 'min',
        color: const Color(0xFFFF7A3D),
      ),
      _MetricTile(
        label: l10n.stressLevel,
        value: data.stressScore,
        unit: '',
        color: const Color(0xFFE05B5B),
      ),
      _MetricTile(
        label: l10n.sleepDuration,
        value: data.sleepDuration?.inMinutes.toDouble(),
        unit: 'min',
        color: const Color(0xFF9A6BFF),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dataSummary,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) => metrics[index],
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      style: TextButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final double? value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value != null ? value!.toStringAsFixed(value! >= 100 ? 0 : 1) : '-',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (unit.isNotEmpty)
            Text(
              unit,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/device.dart';
import '../state/automation.dart';
import '../state/claim_entry.dart';
import '../state/service_readiness.dart';
import '../theme.dart';
import 'sheet_shell.dart';

Future<void> showToolboxSheet({
  required BuildContext context,
  required RemoteDevice device,
  required VoidCallback onAutomationPressed,
  required VoidCallback onClaimPressed,
  required VoidCallback onUsagePressed,
  required VoidCallback onModelSettingsPressed,
}) {
  return showZrSheet<void>(
    context: context,
    builder: (sheetContext) => ToolboxSheet(
      device: device,
      onAutomationPressed: onAutomationPressed,
      onClaimPressed: onClaimPressed,
      onUsagePressed: onUsagePressed,
      onModelSettingsPressed: onModelSettingsPressed,
    ),
  );
}

class ToolboxSheet extends ConsumerWidget {
  const ToolboxSheet({
    super.key,
    required this.device,
    required this.onAutomationPressed,
    required this.onClaimPressed,
    required this.onUsagePressed,
    required this.onModelSettingsPressed,
  });

  final RemoteDevice device;
  final VoidCallback onAutomationPressed;
  final VoidCallback onClaimPressed;
  final VoidCallback onUsagePressed;
  final VoidCallback onModelSettingsPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zt = context.zt;
    final l10n = AppLocalizations.of(context)!;
    final autoBoard = ref.watch(automationProvider)[device.id];
    final claimReady = ref.watch(claimEntryProvider)[device.id] == true;
    final readiness =
        ref.watch(serviceReadinessProvider)[device.id] ??
        ServiceReadiness.unknown;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.toolboxTitle,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: zt.textHi,
                  ),
                ),
              ),
              _SheetCloseButton(onTap: () => Navigator.pop(context)),
            ],
          ),
        ),
        if (readiness == ServiceReadiness.unavailable)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: zt.warn.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: zt.warn),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.sessionNotReadyHint,
                      style: TextStyle(fontSize: 12, color: zt.textHi),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _ToolGridCard(
                      icon: Icons.model_training_rounded,
                      iconBg: zt.accent,
                      title: l10n.toolboxModel,
                      subtitle: l10n.toolboxModelDesc,
                      onTap: () {
                        Navigator.pop(context);
                        onModelSettingsPressed();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ToolGridCard(
                      icon: Icons.query_stats_rounded,
                      iconBg: const Color(0xFF5856D6),
                      title: l10n.toolboxUsage,
                      subtitle: l10n.toolboxUsageDesc,
                      onTap: () {
                        Navigator.pop(context);
                        onUsagePressed();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ToolGridCard(
                      icon: Icons.auto_mode_rounded,
                      iconBg: zt.warn,
                      title: l10n.toolboxAutomation,
                      subtitle: l10n.toolboxAutomationDesc,
                      badgeText: (autoBoard?.queuedCount ?? 0) > 0
                          ? l10n.toolboxQueued(autoBoard!.queuedCount)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        onAutomationPressed();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ToolGridCard(
                      icon: Icons.card_giftcard_rounded,
                      iconBg: zt.live,
                      title: l10n.toolboxClaim,
                      subtitle: l10n.toolboxClaimDesc,
                      enabled: claimReady,
                      badgeText: claimReady ? l10n.toolboxClaimReady : null,
                      badgeColor: zt.live,
                      onTap: () {
                        Navigator.pop(context);
                        onClaimPressed();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ToolGridCard extends StatelessWidget {
  const _ToolGridCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
    this.badgeText,
    this.badgeColor,
  });

  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;
  final String? badgeText;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? zt.surfaceHi : zt.surface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        splashFactory: NoSplash.splashFactory,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled ? 1.0 : 0.42,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        color: enabled
                            ? iconBg.withValues(alpha: 0.14)
                            : zt.field,
                      ),
                      child: Icon(
                        icon,
                        size: 18,
                        color: enabled ? iconBg : zt.textTertiary,
                      ),
                    ),
                    const Spacer(),
                    if (badgeText != null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: (badgeColor ?? zt.accent)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeText!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: badgeColor ?? zt.accent,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: enabled ? zt.textHi : zt.textLo,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.3,
                    color: enabled ? zt.textLo : zt.textTertiary,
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

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: zt.field,
        ),
        child: Icon(Icons.close_rounded, size: 16, color: zt.textLo),
      ),
    );
  }
}

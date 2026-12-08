import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../services/biometric.dart';
import '../services/keepalive.dart';
import '../state/app_lifecycle.dart';
import '../state/app_update.dart';
import '../state/locale.dart';
import '../state/notification_prefs.dart';
import '../state/keepalive.dart';
import '../state/session_pool.dart';
import '../state/theme_mode.dart';
import '../theme.dart';
import 'section_label.dart';
import 'sheet_shell.dart';
import 'showcase_bits.dart';
import 'tactile_button.dart';

Future<String?> _showOptionSheet({
  required BuildContext context,
  required String title,
  required List<(String value, String label)> options,
  required String current,
}) {
  return showZrSheet<String>(
    context: context,
    builder: (sheetContext) {
      final zt = sheetContext.zt;
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.35,
                color: zt.textHi,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? zt.surfaceHi : zt.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < options.length; i++) ...[
                  if (i > 0)
                    Container(
                      height: 0.5,
                      margin: const EdgeInsets.only(left: 16),
                      color: zt.hairline,
                    ),
                  InkWell(
                    onTap: () => Navigator.pop(sheetContext, options[i].$1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              options[i].$2,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: options[i].$1 == current
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: zt.textHi,
                              ),
                            ),
                          ),
                          if (options[i].$1 == current)
                            Icon(
                              CupertinoIcons.checkmark_alt,
                              size: 20,
                              color: zt.accent,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    },
  );
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            CupertinoIcons.back,
            color: context.zt.accent,
            size: 22,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          l10n.settingsTitle,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.35,
            color: context.zt.textHi,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            SectionLabel(l10n.sectionAppearance),
            const _CardGroup(
              children: [
                _LanguageTile(),
                _GroupDivider(inset: 58),
                _ThemeTile(),
              ],
            ),
            const SizedBox(height: 14),
            SectionLabel(l10n.sectionSecurityKeepalive),
            const _CardGroup(
              children: [
                _BiometricTile(),
                _GroupDivider(inset: 58),
                _KeepAliveTile(),
                _GroupDivider(inset: 58),
                _BatteryTile(),
              ],
            ),
            const SizedBox(height: 14),
            SectionLabel(l10n.sectionNotifications),
            const _NotificationCard(),
            const SizedBox(height: 14),
            SectionLabel(l10n.sectionAboutUpdate),
            const _CardGroup(children: [_UpdateTile()]),
            const _VersionFooter(),
          ],
        ),
      ),
    );
  }
}

class _CardGroup extends StatelessWidget {
  const _CardGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: context.zt.surface,
        borderRadius: BorderRadius.circular(14),
        border: isDark
            ? Border.all(color: context.zt.hairline, width: 0.5)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider({this.inset = 16});

  final double inset;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      margin: EdgeInsets.only(left: inset),
      color: context.zt.hairline,
    );
  }
}

class _TileRow extends StatelessWidget {
  const _TileRow({
    required this.title,
    required this.subtitle,
    this.subtitleColor,
    this.icon,
    this.iconBg,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final IconData? icon;
  final Color? iconBg;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  color: iconBg ?? zt.accent,
                ),
                child: Icon(icon, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                      color: zt.textHi,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: subtitleColor ?? zt.textLo,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends ConsumerWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final setting = ref.watch(localeSettingProvider);
    final current = setting == kLocaleSystem
        ? l10n.languageSystem
        : localeDisplayName(setting);
    return _TileRow(
      title: l10n.languageTitle,
      subtitle: current,
      icon: CupertinoIcons.globe,
      iconBg: context.zt.accent,
      trailing: Icon(
        CupertinoIcons.chevron_forward,
        size: 17,
        color: context.zt.textTertiary,
      ),
      onTap: () => _pick(context, ref),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final setting = ref.read(localeSettingProvider);
    final choice = await _showOptionSheet(
      context: context,
      title: l10n.languageTitle,
      options: [
        (kLocaleSystem, l10n.languageSystem),
        for (final locale in AppLocalizations.supportedLocales)
          (locale.languageCode, localeDisplayName(locale.languageCode)),
      ],
      current: setting,
    );
    if (choice == null || choice == setting) return;
    await ref.read(localeSettingProvider.notifier).set(choice);
  }
}

class _ThemeTile extends ConsumerWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final setting = ref.watch(themeModeSettingProvider);
    final current = switch (setting) {
      kThemeDark => l10n.themeDark,
      kThemeLight => l10n.themeLight,
      _ => l10n.themeSystem,
    };
    return _TileRow(
      title: l10n.themeTitle,
      subtitle: current,
      icon: CupertinoIcons.circle_lefthalf_fill,
      iconBg: const Color(0xFF5856D6),
      trailing: Icon(
        CupertinoIcons.chevron_forward,
        size: 17,
        color: context.zt.textTertiary,
      ),
      onTap: () => _pick(context, ref),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final setting = ref.read(themeModeSettingProvider);
    final choice = await _showOptionSheet(
      context: context,
      title: l10n.themeTitle,
      options: [
        (kThemeSystem, l10n.themeSystem),
        (kThemeDark, l10n.themeDark),
        (kThemeLight, l10n.themeLight),
      ],
      current: setting,
    );
    if (choice == null || choice == setting) return;
    await ref.read(themeModeSettingProvider.notifier).set(choice);
  }
}

class _BiometricTile extends ConsumerWidget {
  const _BiometricTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(biometricProvider);
    final l10n = AppLocalizations.of(context)!;
    return _TileRow(
      title: l10n.biometricLockTitle,
      subtitle: l10n.biometricLockSubtitle,
      icon: CupertinoIcons.lock_shield_fill,
      iconBg: context.zt.live,
      trailing: Switch(
        value: enabled,
        onChanged: (value) => _toggle(context, ref, value),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool value) async {
    final l10n = AppLocalizations.of(context)!;
    void toast(String msg) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }

    if (value) {
      final available = await BiometricService.instance.isAvailable();
      if (!available) {
        if (context.mounted) toast(l10n.biometricUnavailableToast);
        return;
      }
    }

    final bool ok;
    try {
      ok = await BiometricService.instance.authenticate(
        value ? l10n.biometricEnableReason : l10n.biometricDisableReason,
      );
    } on BiometricUnavailableException {
      if (!value) await ref.read(biometricProvider.notifier).set(false);
      if (context.mounted) {
        toast(
          value ? l10n.biometricNoLockToast : l10n.biometricForceDisabledToast,
        );
      }
      return;
    } catch (e) {
      if (context.mounted) toast(l10n.authIncompleteToast('$e'));
      return;
    }

    if (ok) {
      await ref.read(biometricProvider.notifier).set(value);
    }
  }
}

class _KeepAliveTile extends ConsumerWidget {
  const _KeepAliveTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(keepAliveEnabledProvider);
    final l10n = AppLocalizations.of(context)!;
    final zt = context.zt;
    return _TileRow(
      title: l10n.keepAliveTitle,
      subtitle: enabled ? l10n.keepAliveOn : l10n.keepAliveOff,
      subtitleColor: enabled ? null : zt.warn,
      icon: CupertinoIcons.bolt_fill,
      iconBg: enabled ? const Color(0xFF007AFF) : zt.warn,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!enabled) ...[
            ZrStatusChip(
              label: l10n.keepAliveRecommendedBadge,
              color: zt.warn,
              withLed: true,
            ),
            const SizedBox(width: 8),
          ],
          Switch(
            value: enabled,
            onChanged: (v) => ref.read(keepAliveEnabledProvider.notifier).set(v),
          ),
        ],
      ),
    );
  }
}

class _BatteryTile extends ConsumerStatefulWidget {
  const _BatteryTile();

  @override
  ConsumerState<_BatteryTile> createState() => _BatteryTileState();
}

class _BatteryTileState extends ConsumerState<_BatteryTile> {
  bool? _ignored;
  bool _blocked = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final service = KeepAliveService.instance;
    final results = await Future.wait([
      service.isBatteryIgnored,
      service.isBlocked,
    ]);
    if (mounted) {
      setState(() {
        _ignored = results[0];
        _blocked = results[1];
      });
    }
  }

  Future<void> _request() async {
    final service = KeepAliveService.instance;
    if (_blocked) {
      await service.requestVendorExemption();
    } else {
      await service.requestBatteryExemption();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appLifecycleProvider, (prev, next) {
      if (next == AppLifecycleState.resumed) _refresh();
    });
    ref.listen(keepAliveEnabledProvider, (_, _) => _refresh());
    final l10n = AppLocalizations.of(context)!;
    final zt = context.zt;
    return _TileRow(
      title: l10n.batteryWhitelistTitle,
      subtitle: switch ((_blocked, _ignored)) {
        (true, _) => l10n.batteryBlocked,
        (_, null) => l10n.batteryChecking,
        (_, false) => l10n.batteryNotExempt,
        (_, true) => l10n.batteryExempt,
      },
      subtitleColor: switch ((_blocked, _ignored)) {
        (true, _) => zt.danger,
        (_, false) => zt.warn,
        _ => null,
      },
      icon: _blocked
          ? CupertinoIcons.exclamationmark_shield_fill
          : CupertinoIcons.battery_100,
      iconBg: switch ((_blocked, _ignored)) {
        (true, _) => zt.danger,
        (_, false) => zt.warn,
        _ => zt.live,
      },
      trailing: switch ((_blocked, _ignored)) {
        (_, null) => const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        (true, _) => Icon(
          CupertinoIcons.exclamationmark_triangle_fill,
          size: 19,
          color: zt.danger,
        ),
        (_, true) => Text(
          l10n.settingsExemptBadge,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: zt.live,
          ),
        ),
        (_, false) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZrStatusChip(
              label: l10n.batteryNotExemptBadge,
              color: zt.warn,
              withLed: true,
            ),
            const SizedBox(width: 6),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 17,
              color: zt.textTertiary,
            ),
          ],
        ),
      },
      onTap: _blocked || _ignored != true ? _request : null,
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPrefsProvider);
    final notifier = ref.read(notificationPrefsProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    Widget tile(
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool> onChanged,
    ) => _TileRow(
      title: title,
      subtitle: subtitle,
      trailing: Switch(value: value, onChanged: onChanged),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CardGroup(
          children: [
            tile(
              l10n.notifApprovalTitle,
              l10n.notifApprovalSubtitle,
              prefs.approval,
              (v) => notifier.set(prefs.copyWith(approval: v)),
            ),
            const _GroupDivider(inset: 14),
            tile(
              l10n.notifCompleteTitle,
              l10n.notifCompleteSubtitle,
              prefs.complete,
              (v) => notifier.set(prefs.copyWith(complete: v)),
            ),
            const _GroupDivider(inset: 14),
            tile(
              l10n.notifFailTitle,
              l10n.notifFailSubtitle,
              prefs.fail,
              (v) => notifier.set(prefs.copyWith(fail: v)),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
          child: Text(
            l10n.notifFootnote,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: context.zt.textLo,
            ),
          ),
        ),
      ],
    );
  }
}

class _UpdateTile extends ConsumerStatefulWidget {
  const _UpdateTile();

  @override
  ConsumerState<_UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends ConsumerState<_UpdateTile> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(appUpdateProvider.notifier).ensureCurrentVersion();
      }
    });
  }

  Future<void> _onTap(AppUpdateState state) async {
    if (state.hasUpdate) {
      await _showUpdateSheet(state);
      return;
    }
    final next = await ref.read(appUpdateProvider.notifier).checkNow();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (next.hasUpdate) {
      await _showUpdateSheet(next);
    } else if (next.status == AppUpdateStatus.upToDate) {
      final v = next.currentVersion ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.updateAlreadyLatestToast(v))),
      );
    } else if (next.status == AppUpdateStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.updateCheckFailedToast)),
      );
    }
  }

  Future<void> _showUpdateSheet(AppUpdateState state) async {
    final release = state.latest;
    if (release == null) return;
    final current = state.currentVersion ?? '';
    await showZrSheet<void>(
      context: context,
      builder: (sheetCtx) {
        final l10n = AppLocalizations.of(sheetCtx)!;
        final zt = sheetCtx.zt;
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        final notesText =
            release.notes.isNotEmpty ? release.notes : l10n.updateNoNotes;
        final downloadUrl =
            (Platform.isAndroid && release.apkUrl != null)
                ? release.apkUrl!
                : release.htmlUrl;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    l10n.updateSheetTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: zt.textHi,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ZrStatusChip(
                    label: release.tagName,
                    color: zt.accent,
                    withLed: true,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.updateVersionCompare(current, release.version),
                style: zrTabular(
                  fontSize: 13,
                  color: zt.textLo,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? zt.surfaceHi : zt.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    notesText,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: zt.textHi,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TactileButton(
                label: l10n.updateDownloadButton,
                variant: TactileVariant.primary,
                onPressed: () async {
                  Navigator.pop(sheetCtx);
                  try {
                    await launchUrl(
                      Uri.parse(downloadUrl),
                      mode: LaunchMode.externalApplication,
                    );
                  } catch (_) {}
                },
              ),
              const SizedBox(height: 8),
              TactileButton(
                label: l10n.updateRecheckButton,
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  ref.read(appUpdateProvider.notifier).checkNow();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appUpdateProvider);
    final l10n = AppLocalizations.of(context)!;
    final zt = context.zt;
    final version = state.currentVersion ?? '—';

    final subtitle = switch (state.status) {
      AppUpdateStatus.checking => l10n.checkUpdateChecking,
      AppUpdateStatus.available =>
        l10n.checkUpdateAvailable(state.latest?.version ?? ''),
      AppUpdateStatus.upToDate => l10n.checkUpdateUpToDate(version),
      AppUpdateStatus.error => l10n.checkUpdateError,
      AppUpdateStatus.idle => l10n.checkUpdateIdle(version),
    };

    final Widget trailing = switch (state.status) {
      AppUpdateStatus.checking => const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      AppUpdateStatus.available => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.5,
            height: 7.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: zt.danger,
            ),
          ),
          const SizedBox(width: 6),
          ZrStatusChip(
            label: l10n.updateAvailableBadge,
            color: zt.accent,
          ),
          const SizedBox(width: 4),
          Icon(
            CupertinoIcons.chevron_forward,
            size: 17,
            color: zt.textTertiary,
          ),
        ],
      ),
      _ => Icon(
        CupertinoIcons.chevron_forward,
        size: 17,
        color: zt.textTertiary,
      ),
    };

    return _TileRow(
      title: l10n.checkUpdateTitle,
      subtitle: subtitle,
      subtitleColor: switch (state.status) {
        AppUpdateStatus.available => zt.accent,
        AppUpdateStatus.error => zt.warn,
        _ => null,
      },
      icon: CupertinoIcons.arrow_down_circle_fill,
      iconBg: state.hasUpdate ? zt.danger : zt.accent,
      trailing: trailing,
      onTap: state.status == AppUpdateStatus.checking
          ? null
          : () => _onTap(state),
    );
  }
}

class _VersionFooter extends StatelessWidget {
  const _VersionFooter();

  static final _info = PackageInfo.fromPlatform();
  static const _repoUrl = 'https://github.com/luolixmix/zcode-app';

  Future<void> _openRepo() async {
    try {
      await launchUrl(
        Uri.parse(_repoUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox(height: 40);
        return Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'ZLink',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: context.zt.textHi,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'v${info.version}',
                      style: zrTabular(
                        fontSize: 13,
                        weight: FontWeight.w400,
                        color: context.zt.textLo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _openRepo,
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)!.repoPrefix}: github.com/luolixmix/zcode-app',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: context.zt.accent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          CupertinoIcons.arrow_up_right_square,
                          size: 13,
                          color: context.zt.accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

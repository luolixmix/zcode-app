import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/event_observer.dart';
import '../state/session_index.dart';
import '../theme.dart';

class SessionPanelSheet extends StatelessWidget {
  const SessionPanelSheet({
    super.key,
    required this.sessions,
    this.activeSessionId,
    this.onSessionTap,
    this.deviceName,
    this.onClose,
    this.now,
  });

  final List<SessionState> sessions;
  final String? activeSessionId;
  final ValueChanged<String>? onSessionTap;
  final String? deviceName;
  final VoidCallback? onClose;
  final DateTime? now;

  static (String, Color)? phaseL10n(
    AppLocalizations l10n,
    String? phase,
    ZTPalette zt,
  ) => switch (phase) {
    'running' || 'prewarming' => (l10n.sessionPhaseRunning, zt.live),
    'completedSuccess' ||
    'completedInterrupted' => (l10n.sessionPhaseCompleted, zt.textLo),
    'error' => (l10n.sessionPhaseFailed, zt.danger),
    _ => null,
  };

  static String groupLabel(AppLocalizations l10n, String key) {
    if (key == 'pinned') return l10n.sessionGroupPinned;
    if (key == 'today') return l10n.sessionGroupToday;
    if (key == 'yesterday') return l10n.sessionGroupYesterday;
    if (key == 'thisWeek') return l10n.sessionGroupThisWeek;
    if (key == 'lastWeek') return l10n.sessionGroupLastWeek;
    if (key == 'thisMonth') return l10n.sessionGroupThisMonth;
    if (key == 'lastMonth') return l10n.sessionGroupLastMonth;
    if (key == 'older') return l10n.sessionGroupOlder;
    if (key == 'unknown') return l10n.sessionGroupOlder;
    if (key.startsWith('day:')) {
      return l10n.sessionGroupDays(int.tryParse(key.substring(4)) ?? 0);
    }
    return l10n.sessionGroupOlder;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final effectiveNow = now ?? DateTime.now();
    final zt = context.zt;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sessionsPanelTitle,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: zt.textHi,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      deviceName == null
                          ? l10n.sessionsPanelCount(sessions.length)
                          : l10n.sessionsPanelSubtitle(
                              deviceName!,
                              sessions.length,
                            ),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: zt.textLo,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClose != null)
                Tooltip(
                  message: l10n.commonCancel,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onClose,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: zt.field,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: zt.textLo,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Divider(height: 0.5, color: zt.hairline),
        if (sessions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: Text(
              l10n.sessionsPanelEmpty,
              style: TextStyle(fontSize: 14, color: zt.textLo),
            ),
          )
        else
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              children: [
                for (final group in SessionGrouping.groupByDay(
                  sessions,
                  effectiveNow,
                  weekStartsMonday: l10n.localeName.startsWith('zh'),
                )) ...[
                  _GroupHeader(
                    label: groupLabel(l10n, group.key),
                    count: group.value.length,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? zt.surfaceHi
                          : zt.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < group.value.length; i++) ...[
                          if (i > 0)
                            Container(
                              height: 0.5,
                              margin: const EdgeInsets.only(left: 28),
                              color: zt.hairline,
                            ),
                          _SessionRow(
                            session: group.value[i],
                            active: activeSessionId == group.value[i].sessionId,
                            now: effectiveNow,
                            onTap: onSessionTap,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.1,
                color: zt.textLo,
              ),
            ),
          ),
          Text(
            '$count',
            style: zrTabular(
              fontSize: 12,
              weight: FontWeight.w500,
              color: zt.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.active,
    required this.now,
    this.onTap,
  });

  final SessionState session;
  final bool active;
  final DateTime now;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = session;
    final title = (s.title == null || s.title!.isEmpty)
        ? s.sessionId
        : s.title!;
    final pill = SessionPanelSheet.phaseL10n(l10n, s.phase, context.zt);
    return InkWell(
      onTap: () => onTap?.call(s.sessionId),
      splashFactory: NoSplash.splashFactory,
      child: Container(
        color: active ? context.zt.accentSubtle : Colors.transparent,
        padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
        child: Row(
          children: [
            Container(
              key: Key('session-active-dot-${s.sessionId}'),
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? context.zt.accent : Colors.transparent,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: -0.2,
                      color: active ? context.zt.accent : context.zt.textHi,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (s.workspace != null) ...[
                        Flexible(
                          child: Text(
                            s.workspace!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: context.zt.textLo,
                            ),
                          ),
                        ),
                        Text(
                          ' · ',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.zt.textLo,
                          ),
                        ),
                      ],
                      Flexible(
                        child: Text(
                          _relativeLabel(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.zt.textLo,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.permissionCount > 0) ...[
                  _CountPill(count: s.permissionCount, alert: true),
                  if (s.userInputCount > 0) const SizedBox(width: 6),
                ],
                if (s.userInputCount > 0) _CountPill(count: s.userInputCount),
                if (pill != null) ...[
                  const SizedBox(width: 6),
                  _PhasePill(label: pill.$1, color: pill.$2),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _relativeLabel(AppLocalizations l10n) {
    final t = RelativeTime.format(
      session.lastActivityAt,
      now.millisecondsSinceEpoch,
    );
    return switch (t.kind) {
      'minute' => l10n.sessionTimeMinutes(t.n),
      'hour' => l10n.sessionTimeHours(t.n),
      'day' => l10n.sessionTimeDays(t.n),
      _ => l10n.sessionTimeNow,
    };
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count, this.alert = false});

  final int count;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    if (alert) {
      return Container(
        width: 19,
        height: 19,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.zt.danger,
        ),
        child: Text(
          count >= 99 ? '99' : '$count',
          style: zrTabular(
            fontSize: 10.5,
            weight: FontWeight.w700,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
      );
    }
    final base = context.zt.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        count >= 99 ? '99+' : '$count',
        style: zrTabular(
          fontSize: 11,
          weight: FontWeight.w600,
          letterSpacing: 0,
          color: base,
        ),
      ),
    );
  }
}

class _PhasePill extends StatelessWidget {
  const _PhasePill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

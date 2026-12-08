import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zremote/l10n/app_localizations.dart';
import 'package:zremote/models/device.dart';
import 'package:zremote/services/update_checker.dart';
import 'package:zremote/state/app_update.dart';
import 'package:zremote/state/keepalive.dart';
import 'package:zremote/state/session_pool.dart';
import 'package:zremote/theme.dart';
import 'package:zremote/ui/manage_page.dart';
import 'package:zremote/ui/settings_page.dart';
import 'package:zremote/ui/showcase_bits.dart';

class _TestKeepAliveNotifier extends KeepAliveEnabledNotifier {
  _TestKeepAliveNotifier(this._initial);
  final bool _initial;

  @override
  bool build() => _initial;
}

class _TestDeviceListNotifier extends DeviceListNotifier {
  _TestDeviceListNotifier(this._initial);
  final List<RemoteDevice> _initial;

  @override
  List<RemoteDevice> build() => _initial;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const keepaliveChannel = MethodChannel('zremote/keepalive');
  const packageInfoChannel = MethodChannel(
    'dev.fluttercommunity.plus/package_info',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(keepaliveChannel, (call) async => false);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          packageInfoChannel,
          (call) async => {
            'appName': 'ZLink',
            'packageName': 'com.luolixmix.zlink',
            'version': '0.1.0',
            'buildNumber': '1',
            'buildSignature': '',
          },
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(keepaliveChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(packageInfoChannel, null);
  });

  group('SemVer 与 Release 解析', () {
    test('compareSemver 正确比较主次修订号与预发布版本', () {
      expect(compareSemver('v0.1.1', '0.1.0'), greaterThan(0));
      expect(compareSemver('0.2.0', 'v0.1.9'), greaterThan(0));
      expect(compareSemver('1.0.0', '0.9.9'), greaterThan(0));
      expect(compareSemver('v0.1.0+1', '0.1.0'), equals(0));
      expect(compareSemver('0.1.0-beta.1', '0.1.0'), lessThan(0));
      expect(compareSemver('0.1.0-beta.2', '0.1.0-beta.1'), greaterThan(0));
    });

    test('AppReleaseInfo.fromGitHubPayload 提取 tag、说明与 apk 附件', () {
      final info = AppReleaseInfo.fromGitHubPayload({
        'tag_name': 'v0.1.2',
        'html_url': 'https://github.com/luolixmix/zcode-app/releases/tag/v0.1.2',
        'body': '新增状态胶囊与检查更新',
        'assets': [
          {
            'name': 'zlink-ios-unsigned.ipa',
            'browser_download_url': 'https://example.com/zlink.ipa',
          },
          {
            'name': 'zlink-android.apk',
            'browser_download_url': 'https://example.com/zlink-android.apk',
          },
        ],
      });
      expect(info, isNotNull);
      expect(info!.version, '0.1.2');
      expect(info.apkUrl, 'https://example.com/zlink-android.apk');
      expect(info.notes, '新增状态胶囊与检查更新');
    });
  });

  group('AppUpdateNotifier 状态与 24h 节流', () {
    test('静默检查：有新版置为 available，并在 24h 内命中节流不重复请求', () async {
      var fetchCount = 0;
      var now = DateTime(2026, 12, 8, 12, 0);
      final service = UpdateCheckerService(
        versionReader: () async => '0.1.0',
        fetcher: () async {
          fetchCount++;
          return const AppReleaseInfo(
            tagName: 'v0.1.1',
            version: '0.1.1',
            htmlUrl: 'https://github.com/luolixmix/zcode-app/releases/tag/v0.1.1',
            notes: '优化顶部统计卡片',
            apkUrl: 'https://example.com/zlink-android.apk',
          );
        },
      );
      final container = ProviderContainer(
        overrides: [
          appUpdateProvider.overrideWith(
            () => AppUpdateNotifier(service: service, clock: () => now),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appUpdateProvider.notifier).checkSilentlyIfNeeded();
      final s1 = container.read(appUpdateProvider);
      expect(s1.hasUpdate, isTrue);
      expect(s1.latest?.version, '0.1.1');
      expect(fetchCount, 1);

      now = now.add(const Duration(hours: 2));
      await container.read(appUpdateProvider.notifier).checkSilentlyIfNeeded();
      expect(fetchCount, 1);

      now = now.add(const Duration(hours: 23));
      await container.read(appUpdateProvider.notifier).checkSilentlyIfNeeded();
      expect(fetchCount, 2);
    });

    test('静默检查断网抛错时保持无红点，手动检查返回 error', () async {
      final service = UpdateCheckerService(
        versionReader: () async => '0.1.0',
        fetcher: () async => throw UpdateCheckException('offline'),
      );
      final container = ProviderContainer(
        overrides: [
          appUpdateProvider.overrideWith(
            () => AppUpdateNotifier(service: service),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appUpdateProvider.notifier).checkSilentlyIfNeeded();
      expect(container.read(appUpdateProvider).hasUpdate, isFalse);
      expect(container.read(appUpdateProvider).status, AppUpdateStatus.idle);

      await container.read(appUpdateProvider.notifier).checkNow();
      expect(container.read(appUpdateProvider).status, AppUpdateStatus.error);
      expect(container.read(appUpdateProvider).hasUpdate, isFalse);
    });
  });

  group('UI：状态胶囊、设置红点与保活内联提示', () {
    testWidgets('ZrTelemetryBanner 上下对称渲染双侧状态胶囊', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ZT.theme(Brightness.light),
          home: Scaffold(
            body: ZrTelemetryBanner(
              items: const [
                ZrTelemetryItem(
                  label: '设备',
                  value: '1',
                  unit: '在线',
                  ledColor: Color(0xFF34C759),
                ),
                ZrTelemetryItem(
                  label: '未读提醒',
                  value: '0',
                  unit: '无待办',
                  ledColor: Color(0xFF8E8E93),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ZrStatusChip), findsNWidgets(2));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('在线'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('无待办'), findsOneWidget);
    });

    testWidgets('首页设置齿轮：保活关闭时不亮红点，仅在检测到新版本时亮红点', (
      tester,
    ) async {
      var hasRemoteUpdate = false;
      final service = UpdateCheckerService(
        versionReader: () async => '0.1.0',
        fetcher: () async => hasRemoteUpdate
            ? const AppReleaseInfo(
                tagName: 'v0.2.0',
                version: '0.2.0',
                htmlUrl:
                    'https://github.com/luolixmix/zcode-app/releases/tag/v0.2.0',
                notes: '新版本',
              )
            : null,
      );
      final device = RemoteDevice(
        id: 'd1',
        label: 'MacBook',
        baseUrl: 'https://zcode.z.ai/remote/v4',
        params: const {'sid': 'sid1', 'hash': 'h1'},
        createdAt: DateTime(2026, 12, 8),
      );
      final container = ProviderContainer(
        overrides: [
          keepAliveEnabledProvider.overrideWith(
            () => _TestKeepAliveNotifier(false),
          ),
          deviceListProvider.overrideWith(
            () => _TestDeviceListNotifier([device]),
          ),
          appUpdateProvider.overrideWith(
            () => AppUpdateNotifier(service: service),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ManagePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      bool hasGearDangerDot() {
        final gearFinder = find.byIcon(Icons.settings);
        final iconBtn = find.byWidgetPredicate(
          (w) => w is IconButton && w.tooltip == '设置',
        );
        expect(iconBtn, findsOneWidget);
        expect(gearFinder, findsNothing);
        final containers = find.descendant(
          of: iconBtn,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.constraints?.maxWidth == 7.5 &&
                w.constraints?.maxHeight == 7.5,
          ),
        );
        return containers.evaluate().isNotEmpty;
      }

      // 保活关闭但无更新 → 不显示红点
      expect(hasGearDangerDot(), isFalse);

      // 有新版 → 显示红点
      hasRemoteUpdate = true;
      await container.read(appUpdateProvider.notifier).checkNow();
      await tester.pumpAndSettle();
      expect(hasGearDangerDot(), isTrue);
    });

    testWidgets('设置页显示保活/电池优化内联徽标与检查更新流程', (tester) async {
      final service = UpdateCheckerService(
        versionReader: () async => '0.1.0',
        fetcher: () async => const AppReleaseInfo(
          tagName: 'v0.1.1',
          version: '0.1.1',
          htmlUrl: 'https://github.com/luolixmix/zcode-app/releases/tag/v0.1.1',
          notes: '修复已知问题',
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            keepAliveEnabledProvider.overrideWith(
              () => _TestKeepAliveNotifier(false),
            ),
            appUpdateProvider.overrideWith(
              () => AppUpdateNotifier(service: service),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 设置页内联显示保活建议开启 & 电池未豁免徽标
      expect(find.text('建议开启'), findsOneWidget);
      expect(find.text('未豁免'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('检查更新'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('检查更新'), findsOneWidget);
      await tester.tap(find.text('检查更新'));
      await tester.pumpAndSettle();

      // 检测到新版后弹出更新面板
      expect(find.text('发现新版本'), findsOneWidget);
      expect(find.text('当前 v0.1.0 -> 最新 v0.1.1'), findsOneWidget);
      expect(find.text('前往下载更新'), findsOneWidget);
    });
  });
}

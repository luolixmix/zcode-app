import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Parsed GitHub Release metadata for update checks.
@immutable
class AppReleaseInfo {
  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    required this.htmlUrl,
    required this.notes,
    this.apkUrl,
  });

  final String tagName;
  final String version;
  final String htmlUrl;
  final String notes;
  final String? apkUrl;

  Map<String, dynamic> toJson() => {
    'tagName': tagName,
    'version': version,
    'htmlUrl': htmlUrl,
    'notes': notes,
    if (apkUrl != null) 'apkUrl': apkUrl,
  };

  static AppReleaseInfo? fromJson(Map<String, dynamic> json) {
    final tagName = json['tagName'] as String?;
    final version = json['version'] as String?;
    final htmlUrl = json['htmlUrl'] as String?;
    if (tagName == null || version == null || htmlUrl == null) return null;
    return AppReleaseInfo(
      tagName: tagName,
      version: version,
      htmlUrl: htmlUrl,
      notes: (json['notes'] as String?) ?? '',
      apkUrl: json['apkUrl'] as String?,
    );
  }

  /// Parses GitHub `/releases/latest` JSON payload; returns null if tag missing.
  static AppReleaseInfo? fromGitHubPayload(Map<String, dynamic> json) {
    final tagName = (json['tag_name'] as String?)?.trim() ?? '';
    final htmlUrl = (json['html_url'] as String?)?.trim() ?? '';
    final version = normalizeVersion(tagName);
    if (tagName.isEmpty || version == null || htmlUrl.isEmpty) return null;

    String? apkUrl;
    final assets = json['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is! Map) continue;
        final name = (asset['name'] as String?) ?? '';
        final downloadUrl = (asset['browser_download_url'] as String?) ?? '';
        if (name.toLowerCase().endsWith('.apk') && downloadUrl.isNotEmpty) {
          apkUrl = downloadUrl;
          break;
        }
      }
    }

    return AppReleaseInfo(
      tagName: tagName,
      version: version,
      htmlUrl: htmlUrl,
      notes: ((json['body'] as String?) ?? '').trim(),
      apkUrl: apkUrl,
    );
  }
}

class UpdateCheckException implements Exception {
  UpdateCheckException(this.message);
  final String message;

  @override
  String toString() => 'UpdateCheckException($message)';
}

/// Normalizes a version/tag string (e.g. `v0.1.0+1` -> `0.1.0`).
String? normalizeVersion(String raw) {
  var s = raw.trim();
  if (s.startsWith('v') || s.startsWith('V')) {
    s = s.substring(1);
  }
  final plus = s.indexOf('+');
  if (plus >= 0) s = s.substring(0, plus);
  final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?$').firstMatch(s);
  if (match == null) return null;
  final base = '${match.group(1)}.${match.group(2)}.${match.group(3)}';
  final pre = match.group(4);
  return pre == null ? base : '$base-$pre';
}

/// Compares semantic versions `a` and `b` (`> 0` if `a > b`, `0` if equal, `< 0` if `a < b`).
int compareSemver(String a, String b) {
  final pa = _parseParts(a);
  final pb = _parseParts(b);
  if (pa == null || pb == null) return 0;

  for (var i = 0; i < 3; i++) {
    if (pa.nums[i] != pb.nums[i]) {
      return pa.nums[i].compareTo(pb.nums[i]);
    }
  }
  // Stable release outranks prerelease with the same major.minor.patch.
  if (pa.pre == null && pb.pre == null) return 0;
  if (pa.pre == null) return 1;
  if (pb.pre == null) return -1;

  final len = pa.pre!.length < pb.pre!.length ? pa.pre!.length : pb.pre!.length;
  for (var i = 0; i < len; i++) {
    final segA = pa.pre![i];
    final segB = pb.pre![i];
    final intA = int.tryParse(segA);
    final intB = int.tryParse(segB);
    if (intA != null && intB != null) {
      if (intA != intB) return intA.compareTo(intB);
    } else if (intA != null) {
      return -1; // numeric identifiers have lower precedence than non-numeric
    } else if (intB != null) {
      return 1;
    } else {
      final cmp = segA.compareTo(segB);
      if (cmp != 0) return cmp;
    }
  }
  return pa.pre!.length.compareTo(pb.pre!.length);
}

({List<int> nums, List<String>? pre})? _parseParts(String raw) {
  final norm = normalizeVersion(raw);
  if (norm == null) return null;
  final dash = norm.indexOf('-');
  final core = dash >= 0 ? norm.substring(0, dash) : norm;
  final pre = dash >= 0 ? norm.substring(dash + 1).split('.') : null;
  final nums = core.split('.').map(int.parse).toList(growable: false);
  return (nums: nums, pre: pre);
}

/// Checks GitHub Releases for newer ZLink builds.
class UpdateCheckerService {
  UpdateCheckerService({
    Future<AppReleaseInfo?> Function()? fetcher,
    Future<String> Function()? versionReader,
  }) : _fetcher = fetcher ?? _defaultFetchLatest,
       _versionReader = versionReader ?? _defaultReadVersion;

  static const String latestReleaseApi =
      'https://api.github.com/repos/luolixmix/zcode-app/releases/latest';
  static const String releasesPageUrl =
      'https://github.com/luolixmix/zcode-app/releases';

  static final UpdateCheckerService instance = UpdateCheckerService();

  final Future<AppReleaseInfo?> Function() _fetcher;
  final Future<String> Function() _versionReader;

  Future<String> readCurrentVersion() => _versionReader();

  Future<AppReleaseInfo?> fetchLatestRelease() => _fetcher();

  static Future<String> _defaultReadVersion() async {
    final info = await PackageInfo.fromPlatform();
    return normalizeVersion(info.version) ?? info.version;
  }

  static Future<AppReleaseInfo?> _defaultFetchLatest() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return null;
    }
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client
          .getUrl(Uri.parse(latestReleaseApi))
          .timeout(const Duration(seconds: 8));
      req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      req.headers.set(HttpHeaders.userAgentHeader, 'ZLink-App');
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode == HttpStatus.notFound) {
        return null;
      }
      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw UpdateCheckException('HTTP ${res.statusCode}');
      }
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw UpdateCheckException('Invalid response format');
      }
      return AppReleaseInfo.fromGitHubPayload(decoded);
    } on TimeoutException {
      throw UpdateCheckException('Timeout');
    } catch (e) {
      if (e is UpdateCheckException) rethrow;
      throw UpdateCheckException('$e');
    } finally {
      client.close(force: true);
    }
  }
}

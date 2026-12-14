import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'update_config.dart';

/// 更新过程中可以直接展示给用户的错误。
class UpdateException implements Exception {
  UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// GitHub 接口返回 403/429（未登录 60 次/小时，好多人共用一个出口 IP 时很容易用完）。
/// 这种错误可以改走网页跳转，不直接抛给用户。
class _RateLimited implements Exception {
  _RateLimited(this.message);

  final String message;
}

/// 一个可安装的新版本。
class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.downloadUrl,
    this.notes = '',
    this.pageUrl,
    this.sizeBytes,
    this.sha256,
    this.mandatory = false,
  });

  /// 版本号，来自 Release tag 或 version.json，如 `1.2.0`。
  final String version;

  /// 安装包地址。Windows 上退化为发布页地址。
  final Uri downloadUrl;

  /// 发布页地址，用于手动下载（Windows）或查看完整说明。
  final Uri? pageUrl;

  final String notes;
  final int? sizeBytes;
  final String? sha256;
  final bool mandatory;

  Map<String, dynamic> toJson() => {
    'version': version,
    'downloadUrl': downloadUrl.toString(),
    'pageUrl': pageUrl?.toString(),
    'notes': notes,
    'sizeBytes': sizeBytes,
    'sha256': sha256,
    'mandatory': mandatory,
  };

  static AppUpdate? fromJson(Map<String, dynamic> json) {
    final version = (json['version'] ?? '').toString().trim();
    final download = Uri.tryParse((json['downloadUrl'] ?? '').toString());
    if (version.isEmpty || download == null) return null;
    final page = Uri.tryParse((json['pageUrl'] ?? '').toString());
    return AppUpdate(
      version: version,
      downloadUrl: download,
      pageUrl: page,
      notes: (json['notes'] ?? '').toString(),
      sizeBytes: json['sizeBytes'] is num
          ? (json['sizeBytes'] as num).toInt()
          : null,
      sha256: (json['sha256'] ?? '').toString().isEmpty
          ? null
          : json['sha256'].toString(),
      mandatory: json['mandatory'] == true,
    );
  }
}

typedef DownloadProgress = void Function(int received, int total);

/// 检查更新、下载安装包、调起系统安装器。
///
/// Android 不允许侧载应用静默安装，所以最后一步一定会出现系统安装界面，
/// 这是平台限制，不是实现取舍。
class UpdateService {
  UpdateService._();

  static final instance = UpdateService._();

  static const _channel = MethodChannel('wengu/update');
  static const _userAgent = 'wengu-updater';

  String? _currentVersion;

  bool get canAutoInstall => Platform.isAndroid;

  /// 当前安装的版本号（versionName）。
  Future<String> currentVersion() async {
    final cached = _currentVersion;
    if (cached != null) return cached;
    final info = await PackageInfo.fromPlatform();
    _currentVersion = info.version;
    return info.version;
  }

  /// 有更新时返回新版本信息，已是最新则返回 null。
  /// [includeBeta] 为 true 时把 Pre-release 也算进来。
  Future<AppUpdate?> checkForUpdate({bool includeBeta = false}) async {
    if (!UpdateConfig.hasSource) {
      throw UpdateException('尚未配置更新地址');
    }
    final current = await currentVersion();
    try {
      final latest = UpdateConfig.githubRepo.trim().isNotEmpty
          ? await _fromGitHub(includeBeta: includeBeta)
          : await _fromManifest();
      return compareVersions(latest.version, current) > 0 ? latest : null;
    } on SocketException {
      throw UpdateException('暂时连不上 GitHub，检查一下网络再试试？');
    } on TimeoutException {
      throw UpdateException('GitHub 等得有点久，检查一下网络再试试？');
    } on HandshakeException {
      throw UpdateException('和 GitHub 的安全连接没建立起来，看看网络或代理？');
    }
  }

  /// 下载安装包到缓存目录，返回本地文件。带 sha256 时会校验。
  Future<File> download(
    AppUpdate update, {
    DownloadProgress? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      throw UpdateException('当前平台不支持自动安装');
    }
    final directory = Directory(
      '${(await getTemporaryDirectory()).path}${Platform.pathSeparator}updates',
    );
    await directory.create(recursive: true);
    final file = File(
      '${directory.path}${Platform.pathSeparator}wengu-${update.version}.apk',
    );
    if (await file.exists()) {
      await file.delete();
    }

    final client = http.Client();
    IOSink? sink;
    try {
      final request = http.Request('GET', update.downloadUrl);
      request.headers['User-Agent'] = _userAgent;
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw UpdateException('这次没下载成功（HTTP ${response.statusCode}）');
      }

      final total = response.contentLength ?? update.sizeBytes ?? 0;
      var received = 0;
      sink = file.openWrite();
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 60),
      )) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.flush();
      await sink.close();
      sink = null;

      final expected = update.sha256?.trim().toLowerCase();
      if (expected != null && expected.isNotEmpty) {
        final digest = await sha256.bind(file.openRead()).first;
        if (digest.toString().toLowerCase() != expected) {
          await file.delete();
          throw UpdateException('安装包好像不完整，重新下载一次？');
        }
      }
      return file;
    } finally {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      client.close();
    }
  }

  Future<bool> canInstallPackages() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('canInstall') ?? false;
    } catch (_) {
      // 通道异常时交给系统安装器自己判断。
      return true;
    }
  }

  Future<void> openInstallPermissionSettings() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod('openInstallSettings');
  }

  Future<void> install(File apk) async {
    if (!Platform.isAndroid) {
      throw UpdateException('当前平台不支持自动安装');
    }
    await _channel.invokeMethod('install', {'path': apk.path});
  }

  // ---------------------------------------------------------------------------
  // 更新源
  // ---------------------------------------------------------------------------

  Future<AppUpdate> _fromGitHub({bool includeBeta = false}) async {
    final repo = UpdateConfig.githubRepo.trim();
    try {
      return includeBeta
          ? await _fromGitHubApiList(repo)
          : await _fromGitHubApi(repo);
    } on _RateLimited catch (error) {
      // 接口限额用完时改走发布页（Atom 源），不消耗 API 配额。
      // 以前这里跳到 releases/latest，只能拿到正式版，测试用户会误以为已是最新。
      try {
        return await _fromGitHubAtom(repo, includeBeta: includeBeta);
      } catch (_) {
        if (includeBeta) {
          throw UpdateException(
            '${error.message}；测试版列表暂时读不到，可以自己在浏览器打开发布页：'
            'https://github.com/$repo/releases',
          );
        }
        try {
          return await _fromGitHubWeb(repo);
        } catch (_) {
          throw UpdateException(
            '${error.message}；也可以自己在浏览器打开发布页下载：'
            'https://github.com/$repo/releases/latest',
          );
        }
      }
    }
  }

  /// 从发布页的 Atom 源读版本（含 Pre-release），不走 API。
  Future<AppUpdate> _fromGitHubAtom(
    String repo, {
    required bool includeBeta,
  }) async {
    final response = await http
        .get(
          Uri.parse('https://github.com/$repo/releases.atom'),
          headers: const {'User-Agent': _userAgent},
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw UpdateException('读取发布页失败（HTTP ${response.statusCode}）');
    }
    final body = utf8.decode(response.bodyBytes);
    final entries = RegExp(r'<entry>([\s\S]*?)</entry>').allMatches(body);

    String? bestTag;
    String? bestVersion;
    for (final entry in entries) {
      final block = entry.group(1) ?? '';
      // 以 releases/tag/xxx 链接为准；Release 标题可以随便填。
      final link = RegExp(
        r'releases/tag/([^"]+)',
      ).firstMatch(block)?.group(1);
      final title = _decodeXml(
        RegExp(r'<title>([\s\S]*?)</title>').firstMatch(block)?.group(1) ?? '',
      ).trim();
      final tag = link == null
          ? title
          : Uri.decodeComponent(link).trim();
      if (tag.isEmpty) continue;
      final version = tag.replaceFirst(RegExp(r'^[vV]'), '');
      if (version.isEmpty) continue;
      if (!includeBeta && version.contains('-')) continue;
      if (bestVersion == null || compareVersions(version, bestVersion) > 0) {
        bestTag = tag;
        bestVersion = version;
      }
    }
    if (bestTag == null || bestVersion == null) {
      throw UpdateException('发布页里没有可用的版本');
    }

    final tag = Uri.encodeComponent(bestTag);
    final page = Uri.parse('https://github.com/$repo/releases/tag/$tag');
    if (!Platform.isAndroid) {
      return AppUpdate(version: bestVersion, downloadUrl: page, pageUrl: page);
    }
    final abi = await _currentAbi();
    final name = UpdateConfig.apkNames[abi];
    if (name == null) {
      throw UpdateException('这个版本没有适用于当前设备的安装包');
    }
    return AppUpdate(
      version: bestVersion,
      downloadUrl: Uri.parse(
        'https://github.com/$repo/releases/download/$tag/$name',
      ),
      pageUrl: page,
    );
  }

  String _decodeXml(String value) => value
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");

  /// 测试通道：列出最近 20 个 Release（含 Pre-release），挑版本最高的。
  Future<AppUpdate> _fromGitHubApiList(String repo) async {
    final uri = Uri.parse(
      'https://api.github.com/repos/$repo/releases?per_page=20',
    );
    final response = await http
        .get(
          uri,
          headers: const {
            'Accept': 'application/vnd.github+json',
            'User-Agent': _userAgent,
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 404) {
      throw UpdateException('找不到仓库 $repo 的 Release');
    }
    if (response.statusCode == 403 || response.statusCode == 429) {
      throw _RateLimited(_rateLimitMessage(response));
    }
    if (response.statusCode != 200) {
      throw UpdateException(
        '读取 GitHub Release 失败（HTTP ${response.statusCode}）',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw UpdateException('GitHub 返回的 Release 列表格式不正确');
    }
    Map<String, dynamic>? best;
    var bestVersion = '';
    for (final item in decoded) {
      if (item is! Map) continue;
      final release = Map<String, dynamic>.from(item);
      if (release['draft'] == true) continue;
      final tag = (release['tag_name'] ?? '').toString().trim();
      final version = tag.replaceFirst(RegExp(r'^[vV]'), '');
      if (version.isEmpty) continue;
      if (best == null || compareVersions(version, bestVersion) > 0) {
        best = release;
        bestVersion = version;
      }
    }
    if (best == null) {
      throw UpdateException('仓库里还没有可用的 Release');
    }
    return _buildFromRelease(best, repo);
  }

  Future<AppUpdate> _fromGitHubApi(String repo) async {
    final uri = Uri.parse('https://api.github.com/repos/$repo/releases/latest');
    final response = await http
        .get(
          uri,
          headers: const {
            'Accept': 'application/vnd.github+json',
            'User-Agent': _userAgent,
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 404) {
      throw UpdateException('找不到仓库 $repo 的最新 Release');
    }
    if (response.statusCode == 403 || response.statusCode == 429) {
      throw _RateLimited(_rateLimitMessage(response));
    }
    if (response.statusCode != 200) {
      throw UpdateException(
        '读取 GitHub Release 失败（HTTP ${response.statusCode}）',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw UpdateException('GitHub 返回的 Release 格式不正确');
    }
    return _buildFromRelease(decoded, repo);
  }

  Future<AppUpdate> _buildFromRelease(
    Map<String, dynamic> decoded,
    String repo,
  ) async {
    final tag = (decoded['tag_name'] ?? '').toString().trim();
    final version = tag.replaceFirst(RegExp(r'^[vV]'), '');
    if (version.isEmpty) {
      throw UpdateException('Release 缺少 tag，无法判断版本');
    }
    final pageText = (decoded['html_url'] ?? '').toString().trim();
    final page = pageText.isEmpty ? null : Uri.tryParse(pageText);
    final notes = (decoded['body'] ?? '').toString().trim();

    final assets =
        (decoded['assets'] as List?)
            ?.whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList() ??
        const <Map<String, dynamic>>[];

    if (!Platform.isAndroid) {
      final fallback = page ?? _firstApkUri(assets);
      if (fallback == null) {
        throw UpdateException('这个 Release 没有可下载的安装包');
      }
      return AppUpdate(
        version: version,
        downloadUrl: fallback,
        pageUrl: page,
        notes: notes,
      );
    }

    final abi = await _currentAbi();
    final asset = _pickApk(assets, abi);
    if (asset == null) {
      throw UpdateException('这个版本没有适用于当前设备的安装包');
    }
    final urlText = (asset['browser_download_url'] ?? '').toString().trim();
    if (urlText.isEmpty) {
      throw UpdateException('安装包缺少下载地址');
    }
    final size = asset['size'] is num ? (asset['size'] as num).toInt() : null;
    return AppUpdate(
      version: version,
      downloadUrl: Uri.parse(urlText),
      pageUrl: page,
      notes: notes,
      sizeBytes: size,
    );
  }

  /// 从 GitHub 的网页跳转里读最新 tag，不调用 API，也就不吃 60 次/小时 的限额。
  Future<AppUpdate> _fromGitHubWeb(String repo) async {
    final client = http.Client();
    try {
      final request = http.Request(
        'GET',
        Uri.parse('https://github.com/$repo/releases/latest'),
      )..followRedirects = false;
      request.headers['User-Agent'] = _userAgent;
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 20));

      final rawLocation = response.headers['location'] ?? '';
      if (rawLocation.isEmpty) {
        throw UpdateException('GitHub 发布页没有返回跳转地址');
      }
      final page = Uri.parse(
        rawLocation.startsWith('http')
            ? rawLocation
            : 'https://github.com$rawLocation',
      );
      final segments = page.pathSegments;
      final tagIndex = segments.indexOf('tag');
      final tag = tagIndex >= 0 && tagIndex + 1 < segments.length
          ? segments[tagIndex + 1]
          : '';
      final version = tag.replaceFirst(RegExp(r'^[vV]'), '');
      if (version.isEmpty) {
        throw UpdateException('没能从发布页解析出版本号');
      }

      if (!Platform.isAndroid) {
        return AppUpdate(version: version, downloadUrl: page, pageUrl: page);
      }

      final abi = await _currentAbi();
      final name = UpdateConfig.apkNames[abi];
      if (name == null) {
        throw UpdateException('这个版本没有适用于当前设备的安装包');
      }
      return AppUpdate(
        version: version,
        downloadUrl: Uri.parse(
          'https://github.com/$repo/releases/download/'
          '${Uri.encodeComponent(tag)}/$name',
        ),
        pageUrl: page,
      );
    } finally {
      client.close();
    }
  }

  String _rateLimitMessage(http.Response response) {
    final reset = int.tryParse(response.headers['x-ratelimit-reset'] ?? '');
    if (reset == null) return 'GitHub 接口访问受限';
    final at = DateTime.fromMillisecondsSinceEpoch(reset * 1000).toLocal();
    final minutes = at.difference(DateTime.now()).inMinutes;
    if (minutes <= 0) return 'GitHub 接口限额刚恢复，请再试一次';
    return 'GitHub 接口限额已用完，约 $minutes 分钟后恢复';
  }

  Future<AppUpdate> _fromManifest() async {
    final base = Uri.parse(UpdateConfig.manifestUrl.trim());
    final json = await _getJson(base);
    final version = (json['version'] ?? '').toString().trim();
    if (version.isEmpty) {
      throw UpdateException('version.json 里缺少 version 字段');
    }
    final notes = (json['notes'] ?? '').toString().trim();
    final mandatory = json['mandatory'] == true;
    final pageText = (json['page'] ?? '').toString().trim();
    final page = pageText.isEmpty ? null : base.resolve(pageText);

    final android = json['android'];
    if (android is! Map) {
      if (!Platform.isAndroid && page != null) {
        return AppUpdate(
          version: version,
          downloadUrl: page,
          pageUrl: page,
          notes: notes,
          mandatory: mandatory,
        );
      }
      throw UpdateException('version.json 里缺少 android 字段');
    }

    final assets = <String, Map<String, dynamic>>{};
    for (final entry in android.entries) {
      if (entry.value is Map) {
        assets[_normalizeAbiKey(entry.key.toString())] =
            Map<String, dynamic>.from(entry.value as Map);
      }
    }
    if (assets.isEmpty) {
      throw UpdateException('version.json 里没有安装包信息');
    }

    if (!Platform.isAndroid) {
      final fallback = page ?? _firstAssetUri(assets, base);
      if (fallback == null) {
        throw UpdateException('这个版本没有可下载的安装包');
      }
      return AppUpdate(
        version: version,
        downloadUrl: fallback,
        pageUrl: page,
        notes: notes,
        mandatory: mandatory,
      );
    }

    final abi = await _currentAbi();
    final asset = assets[abi] ?? assets['universal'];
    if (asset == null) {
      throw UpdateException('这个版本没有适用于当前设备的安装包');
    }
    final urlText = (asset['url'] ?? '').toString().trim();
    if (urlText.isEmpty) {
      throw UpdateException('安装包缺少 url 字段');
    }
    final size = asset['size'] is num ? (asset['size'] as num).toInt() : null;
    final sha = (asset['sha256'] ?? '').toString().trim();
    return AppUpdate(
      version: version,
      downloadUrl: base.resolve(urlText),
      pageUrl: page,
      notes: notes,
      sizeBytes: size,
      sha256: sha.isEmpty ? null : sha,
      mandatory: mandatory,
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await http
        .get(uri, headers: const {'User-Agent': _userAgent})
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw UpdateException('读取更新清单失败（HTTP ${response.statusCode}）');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw UpdateException('更新清单格式不正确');
    }
    return decoded;
  }

  /// 当前设备首选的 ABI；非 Android 返回 universal。
  Future<String> _currentAbi() async {
    if (!Platform.isAndroid) return 'universal';
    try {
      final abis = await _channel.invokeListMethod<String>('supportedAbis');
      if (abis != null && abis.isNotEmpty) {
        if (abis.any((abi) => abi.startsWith('arm64'))) return 'arm64-v8a';
        if (abis.any((abi) => abi.startsWith('armeabi'))) {
          return 'armeabi-v7a';
        }
        if (abis.any((abi) => abi.startsWith('x86_64'))) return 'x86-64';
        if (abis.any((abi) => abi.startsWith('x86'))) return 'x86';
        return abis.first;
      }
    } catch (_) {
      // 通道不可用时按通用包处理。
    }
    return 'universal';
  }

  /// 按 ABI 给 Release 里的 APK 打分，挑最合适的一个。
  Map<String, dynamic>? _pickApk(
    List<Map<String, dynamic>> assets,
    String abi,
  ) {
    Map<String, dynamic>? best;
    var bestScore = 0;
    for (final asset in assets) {
      final name = (asset['name'] ?? '').toString().toLowerCase();
      if (!name.endsWith('.apk')) continue;
      final normalized = name.replaceAll('_', '-');
      final score = _abiScore(normalized, abi);
      if (score > bestScore) {
        best = asset;
        bestScore = score;
      }
    }
    return best;
  }

  int _abiScore(String name, String abi) {
    final hasArm64 = name.contains('arm64');
    final hasArm32 = name.contains('armeabi') || name.contains('arm32');
    final hasX86 = name.contains('x86');
    final universal =
        name.contains('universal') || (!hasArm64 && !hasArm32 && !hasX86);

    switch (abi) {
      case 'arm64-v8a':
        if (hasArm64) return 100;
        break;
      case 'armeabi-v7a':
        if (hasArm32) return 100;
        break;
      case 'x86-64':
        if (name.contains('x86-64') || name.contains('x86_64')) return 100;
        break;
      case 'x86':
        if (hasX86 && !name.contains('x86-64') && !name.contains('x86_64')) {
          return 100;
        }
        break;
    }
    return universal ? 50 : 0;
  }

  Uri? _firstAssetUri(Map<String, Map<String, dynamic>> assets, Uri base) {
    for (final asset in assets.values) {
      final url = (asset['url'] ?? '').toString().trim();
      if (url.isNotEmpty) return base.resolve(url);
    }
    return null;
  }

  Uri? _firstApkUri(List<Map<String, dynamic>> assets) {
    for (final asset in assets) {
      final name = (asset['name'] ?? '').toString().toLowerCase();
      final url = (asset['browser_download_url'] ?? '').toString().trim();
      if (name.endsWith('.apk') && url.isNotEmpty) return Uri.parse(url);
    }
    return null;
  }

  String _normalizeAbiKey(String key) {
    final value = key.trim().toLowerCase().replaceAll('_', '-');
    if (value.startsWith('arm64') || value == 'aarch64') return 'arm64-v8a';
    if (value.startsWith('armeabi') || value == 'arm32' || value == 'arm') {
      return 'armeabi-v7a';
    }
    if (value == 'x64' || value == 'x86-64') return 'x86-64';
    if (value.startsWith('x86')) return 'x86';
    if (value == 'all' || value == 'universal') return 'universal';
    return value;
  }
}

/// 比较两个版本号：忽略开头的 v 和 +build 后缀；
/// 同一主版本下，正式版大于 beta/rc 等预发布版本。
int compareVersions(String a, String b) {
  final left = _parseVersion(a);
  final right = _parseVersion(b);
  final length = left.core.length > right.core.length
      ? left.core.length
      : right.core.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.core.length ? left.core[i] : 0;
    final r = i < right.core.length ? right.core[i] : 0;
    if (l != r) return l.compareTo(r);
  }
  return _comparePre(left.pre, right.pre);
}

int _comparePre(String? left, String? right) {
  if (left == null && right == null) return 0;
  if (left == null) return 1; // 正式版更新
  if (right == null) return -1;
  final l = left.split('.');
  final r = right.split('.');
  final length = l.length > r.length ? l.length : r.length;
  for (var i = 0; i < length; i++) {
    if (i >= l.length) return -1;
    if (i >= r.length) return 1;
    final ln = int.tryParse(l[i]);
    final rn = int.tryParse(r[i]);
    if (ln != null && rn != null) {
      if (ln != rn) return ln.compareTo(rn);
    } else {
      final cmp = l[i].compareTo(r[i]);
      if (cmp != 0) return cmp;
    }
  }
  return 0;
}

({List<int> core, String? pre}) _parseVersion(String value) {
  var cleaned = value
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split('+')
      .first;
  String? pre;
  final dash = cleaned.indexOf('-');
  if (dash >= 0) {
    pre = cleaned.substring(dash + 1);
    cleaned = cleaned.substring(0, dash);
  }
  final core = cleaned
      .split('.')
      .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
      .toList();
  return (core: core, pre: pre);
}

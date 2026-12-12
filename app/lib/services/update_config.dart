/// 软件更新源配置。
///
/// 两种方式二选一，GitHub Releases 优先：
///
/// 1. GitHub Releases：填写 [githubRepo]（如 `wy/wengu`）。仓库必须公开，
///    最新 Release 里的 APK 会按文件名自动匹配 CPU 架构。
/// 2. 自建清单：填写 [manifestUrl]（如 `https://example.com/wengu/version.json`）。
///
/// 也可以不改代码，在构建时覆盖：
///
/// ```
/// flutter build apk --split-per-abi \
///   --dart-define=UPDATE_GITHUB_REPO=wy/wengu
/// ```
///
/// 完整发布流程见 `docs/update-guide.md`。
abstract final class UpdateConfig {
  /// GitHub 仓库，格式 `owner/repo`。
  static const githubRepo = String.fromEnvironment(
    'UPDATE_GITHUB_REPO',
    defaultValue: 'JayCurly/woogood',
  );

  /// 自建更新清单地址。GitHub 模式下留空。
  static const manifestUrl = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
    defaultValue: '',
  );

  static bool get hasSource =>
      githubRepo.trim().isNotEmpty || manifestUrl.trim().isNotEmpty;

  /// Release 里两个 APK 的固定文件名（发布时不能改名，见 AGENTS.md）。
  /// GitHub 接口被限流时，靠这两个名字直接拼下载地址。
  static const apkNames = <String, String>{
    'arm64-v8a': 'app-arm64-v8a-release.apk',
    'armeabi-v7a': 'app-armeabi-v7a-release.apk',
  };
}

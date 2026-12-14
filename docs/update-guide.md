# 应用内更新

设置页「软件更新」可以检查新版本、下载安装包并调起系统安装器。

Android 不允许侧载应用静默安装，所以最后一定会出现系统安装界面，点一下「安装」即可。
除此之外不需要手动找 APK，数据（词库、复习记录、同步游标）都保留。

## 两个硬前提

| 项目 | 要求 |
|---|---|
| `applicationId` | 不能改，必须一直是 `com.wy.kaoyan.kaoyan_english_app` |
| 签名密钥 | 不能换。换签名后系统会拒绝覆盖安装，只能卸载重装 |
| 版本号 | `pubspec.yaml` 的 `version` 每次发布必须递增，如 `1.1.0+2` |

版本比较用的是 `versionName`（`1.1.0` 这一段），不是 `versionCode`。
因为 `--split-per-abi` 会给 versionCode 加 `1000 × ABI`，直接比会错位。

## 方案 A：GitHub Releases（推荐）

仓库必须**公开**。App 通过
`https://api.github.com/repos/{owner}/{repo}/releases/latest` 读取最新 Release。

### 一次性配置

编辑 `lib/services/update_config.dart`，填写仓库：

```dart
static const githubRepo = String.fromEnvironment(
  'UPDATE_GITHUB_REPO',
  defaultValue: '你的用户名/仓库名',
);
```

或者在每次构建时传入，代码保持为空：

```
--dart-define=UPDATE_GITHUB_REPO=你的用户名/仓库名
```

### 每次发布

1. 改 `pubspec.yaml` 的版本号，例如 `version: 1.1.0+2`。
2. 打包：

   ```
   flutter build apk --release --split-per-abi
   ```

   产物在 `build/app/outputs/flutter-apk/`：

   - `app-arm64-v8a-release.apk`
   - `app-armeabi-v7a-release.apk`

3. 在 GitHub 新建 Release：
   - **Tag 必须是 `v1.1.0` 这种语义化版本**，App 会把开头的 `v` 去掉后比较；
   - 上传两个 APK，**不要改名**（文件名里的 `arm64-v8a` / `armeabi-v7a`
     就是设备架构的匹配依据）；
   - 发布 Release。草稿（draft）和预发布（prerelease）不会被当作最新版。

发布完打开 App 设置页，点「检查更新」就能看到。

### 测试版（Pre-release）

正式发版前可以先发测试版，正式版用户不会收到：

1. `app/pubspec.yaml` 版本用预发布号，例如 `1.4.9-beta.1+21`（versionName 会变成 `1.4.9-beta.1`）。
2. GitHub 新建 Release，tag 同样用 `v1.4.9-beta.1`，勾选 **Pre-release**。
3. 测试用户在「设置 → 数据与关于 → 软件更新」里打开 **接收测试版**，再点检查更新。
4. 正式发布时把版本号改成 `1.4.9+22`，Release 不要勾 Pre-release；测试用户打开测试通道也能自动升级到正式版（同主版本下正式版优先级更高）。

`releases/latest` 不含 Pre-release，所以默认通道始终只拿正式版。

### 注意

- 未登录的 GitHub API 限额是每小时 60 次（按 IP）。手机流量和校园网常常是很多人
  共用同一个出口 IP，很容易被限流；同学多的时候尤其明显。
- 被限流（403/429）时 App 会自动改走网页跳转 `github.com/{owner}/{repo}/releases/latest`，
  从跳转地址里读 tag，再按固定文件名拼出 APK 下载地址，不消耗 API 配额。
  这条兜底依赖「APK 文件名不能改」的约定（见 AGENTS.md）。
- 两条路都不通时会提示具体原因，并给一个「复制发布页地址」按钮，可以自己用浏览器下载。
- 私有仓库需要 token，当前实现不支持。
- Release 正文会作为更新说明显示在卡片里。

## 方案 B：自建 version.json

不想用 GitHub，或者想放到 Supabase Storage / 任意静态服务器，就用清单模式。
在 `update_config.dart` 里填 `manifestUrl`（或 `--dart-define=UPDATE_MANIFEST_URL=...`）：

```dart
static const manifestUrl = String.fromEnvironment(
  'UPDATE_MANIFEST_URL',
  defaultValue: 'https://example.com/wengu/version.json',
);
```

`version.json` 示例：

```json
{
  "version": "1.1.0",
  "notes": "新增应用内更新；修复若干问题。",
  "mandatory": false,
  "page": "https://example.com/wengu/",
  "android": {
    "arm64-v8a": {
      "url": "app-arm64-v8a-release.apk",
      "size": 25700000,
      "sha256": "把文件的 sha256 填在这里"
    },
    "armeabi-v7a": {
      "url": "app-armeabi-v7a-release.apk",
      "size": 23600000,
      "sha256": "..."
    }
  }
}
```

- `url` 可以是相对路径，会相对 `version.json` 的地址解析。
- `size` 只用于显示下载大小，可以不填。
- `sha256` 可选；填了会校验，下载损坏会直接报错而不是装出问题。
- `page` 是发布页地址，Windows 端「复制下载链接」复制的就是它。
- 只需要 `universal` 一个包时，把 `android` 下的键写成 `"universal"` 即可。

计算 sha256（PowerShell）：

```powershell
(Get-FileHash .\app-arm64-v8a-release.apk -Algorithm SHA256).Hash.ToLower()
```

文件大小：

```powershell
(Get-Item .\app-arm64-v8a-release.apk).Length
```

托管在 Supabase Storage 时，建一个 public bucket，把 APK 和 `version.json`
都传进去，`manifestUrl` 用对象的公开地址即可。手机端下载不受 CORS 限制。

## 实现位置

| 文件 | 内容 |
|---|---|
| `lib/services/update_config.dart` | 更新源地址 |
| `lib/services/update_service.dart` | 检查、版本比较、ABI 选择、下载、校验、安装 |
| `lib/ui/widgets/update_card.dart` | 设置页卡片与交互 |
| `lib/ui/pages/settings_page.dart` | 挂载卡片 |
| `android/.../MainActivity.kt` | `wengu/update` 通道：ABI、未知来源权限、安装 Intent |
| `android/.../AndroidManifest.xml` | `REQUEST_INSTALL_PACKAGES` 与 FileProvider |
| `android/.../res/xml/file_paths.xml` | 只暴露 `cache/updates` |

每次打开设置页会自动静默检查一次（每个进程只查一次），也可以手动点「检查更新」。

## 常见问题

| 现象 | 原因 |
|---|---|
| 解析包时出现问题 | 下载不完整，或 ABI 不匹配（装成了另一种架构的包） |
| 应用未安装 | 签名和已安装版本不同，或版本号没递增 |
| 安装后数据没了 | `applicationId` 改了，或先卸载了旧版 |
| 点「立即更新」没反应 | 还没允许「安装未知应用」，按弹窗去设置里打开 |
| 检查更新提示未配置 | `githubRepo` 和 `manifestUrl` 都为空 |

> Windows 端目前不做自动替换（运行中的 exe 无法覆盖自己），卡片里只提供
> 「复制下载链接」，需要手动下载新版。

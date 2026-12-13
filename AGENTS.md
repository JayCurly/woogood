# AGENTS.md

项目的长期上下文。每次会话开始先读这里；改动项目约定时同步更新本文件。

## 项目

- 名称：**温故 · WooGood**
- 用途：个人自用的考研英语学习应用（Android + Windows），Flutter。
- 代码根目录：`app/`
- 公开仓库：<https://github.com/JayCurly/woogood>
- 许可：MIT（见 `LICENSE`）
- 更新说明：`docs/update-guide.md`
- 云同步建库脚本：`docs/supabase-schema.sql`

## 文档索引

| 文档 | 用途 |
|---|---|
| `README.md` | 对外介绍与快速开始 |
| `docs/status.md` | 当前进度、已知问题、下一步（新会话必读） |
| `docs/development.md` | 环境、命令、约定、常见坑 |
| `docs/architecture.md` | 分层、数据流、关键决策 |
| `docs/database.md` | 本地表、云端表、迁移与同步 |
| `docs/reading-types.md` | 各考试题型、篇幅、出题规则、翻译存储 |
| `docs/update-guide.md` | 应用内更新与发版 |
| `CONTRIBUTING.md` / `SECURITY.md` | 贡献与安全 |

多会话约定：开始先读本文件与 `docs/status.md`；结束把完成项、新问题、下一步写回 `docs/status.md`。

## 不能改的标识

| 项目 | 值 | 影响 |
|---|---|---|
| applicationId | `com.wy.kaoyan.kaoyan_english_app` | 覆盖安装、数据目录 |
| Windows ProductName | `kaoyan_english_app` | `%APPDATA%\com.wy.kaoyan\<ProductName>` |
| 签名密钥 | `app/android/keystore/wengu-release.jks` + `app/android/key.properties` | 换签名后只能卸载重装，数据全丢 |

签名密钥与密码的备份在 `keys-backup/`，**不要提交、不要外传**。

## 版本与发版

- 版本号在 `app/pubspec.yaml` 的 `version: X.Y.Z+N`，每次发版必须递增。
- 更新源：GitHub Releases（公开仓库 `JayCurly/woogood`）。
- 更新地址配置：`app/lib/services/update_config.dart` 的 `githubRepo` 默认值。
- 发版步骤：
  1. 改 `app/pubspec.yaml` 版本号。
  2. `cd app && flutter build apk --release --split-per-abi`
  3. GitHub 新建 Release，tag 用 `vX.Y.Z`。
  4. 上传 `app-arm64-v8a-release.apk` 和 `app-armeabi-v7a-release.apk`，**不要改名**。
  5. 正式发布，不能是 draft 或 prerelease。
- 客户端读 `releases/latest`，按文件名里的 `arm64-v8a` / `armeabi-v7a` 选架构。
- 详见 `docs/update-guide.md`。

## 安全红线

- 绝对不要提交：`keys-backup/`、`app/android/key.properties`、
  `app/android/keystore/`、`dist/`、`shanbay-sync/data/`、`shanbay-sync/logs/`。
- AI key 只存本机 `shared_preferences`，不写进代码。Supabase 的 publishable key 是例外：
  作为内置默认服务器写在 `app/lib/services/cloud_config.dart`（`defaultUrl` / `defaultKey`），
  它设计上可公开，数据安全靠 RLS 按账号隔离；用户自定义值仍存本机并优先使用。
- 根目录 `.gitignore` 已排除以上内容；`app/.gitignore` 排除 Flutter 产物。

## 常用命令

```powershell
cd app
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter build apk --release --split-per-abi
flutter run -d windows
```

## 数据

- 本地 SQLite 用 Drift，`schemaVersion` 在 `app/lib/data/app_database.dart`。
- 升级安装不会丢数据；前提是 applicationId 和签名不变，迁移由 Drift 负责。
- 手机与电脑通过 Supabase 同步，配置在 App 设置页。

# 开发指南

## 环境

本项目在以下环境开发、验证：

| 工具 | 版本 |
|---|---|
| Flutter | 3.50.3（stable） |
| Dart | 3.14.3 |
| Android SDK | compileSdk / targetSdk 36，minSdk 26 |
| JDK | 17 |
| Visual Studio | 2022，需安装「使用 C++ 的桌面开发」 |
| Python | 3.x（仅 `tool/` 和 `shanbay-sync/` 用到） |

Android 只支持 8.0（API 26）及以上。Windows 产物是 `Wengu.exe`。

## 首次准备

```powershell
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d windows
```

`build_runner` 用来生成 Drift 的 `app_database.g.dart`。改了表结构之后必须重新跑。

## 常用命令

| 目的 | 命令 |
|---|---|
| 静态检查 | `flutter analyze` |
| 全部测试 | `flutter test` |
| 单个测试 | `flutter test test/update_service_test.dart` |
| Windows 调试 | `flutter run -d windows` |
| Windows 发布 | `flutter build windows --release` |
| Android 发布（分架构） | `flutter build apk --release --split-per-abi` |
| 重新生成数据库代码 | `dart run build_runner build --delete-conflicting-outputs` |
| 重建离线词库 | `python tool/build_dictionary.py <ecdict.csv> assets/dictionary/ecdict_core.sqlite` |

发布产物：

- Android：`app/build/app/outputs/flutter-apk/app-{arm64-v8a,armeabi-v7a,x86_64}-release.apk`
- Windows：`app/build/windows/x64/runner/Release/Wengu.exe`

## 开发用环境变量

启动时会读取，均为可选，只用于本机调试：

| 变量 | 作用 |
|---|---|
| `KAOYAN_BOOTSTRAP_CSV` | 启动时导入一次指定 CSV 快照（按「日期 + 单词」去重） |
| `KAOYAN_BOOTSTRAP_DEFS` | 启动时导入一次扇贝释义 JSON |
| `KAOYAN_DEV_GENERATE` | `writing` 或 `reading`，启动后直接生成一次内容 |
| `KAOYAN_SYNC_EMAIL` | 自动登录云同步的邮箱 |
| `KAOYAN_SYNC_PASSWORD` | 自动登录云同步的密码 |

Windows 上双击 `run_windows.cmd` 会先跑 `shanbay-sync/fetch_definitions.py`，
再带上 `KAOYAN_BOOTSTRAP_*` 启动 App。

## 签名与本地密钥

发布签名配置在 `app/android/key.properties`，密钥在 `app/android/keystore/`，
两者都被 `.gitignore` 排除。备份在根目录 `keys-backup/`，同样不提交。

缺失 `key.properties` 时构建会回退到调试签名——**这种包不能覆盖安装到已有发布版上**。

## 目录

| 路径 | 内容 |
|---|---|
| `app/lib/main.dart` | 启动流程、依赖组装、开发用引导导入 |
| `app/lib/app_controller.dart` | 全局状态（`ChangeNotifier`） |
| `app/lib/ui/` | 页面、组件、主题、导航 |
| `app/lib/data/` | Drift 表、仓库、同步表结构 |
| `app/lib/services/` | AI、发音、通知、同步、更新等无 UI 逻辑 |
| `app/assets/dictionary/` | ECDICT 精简词库、版本、许可证 |
| `app/tool/` | 词库与图标生成脚本 |
| `app/test/` | 单元测试与组件测试 |
| `docs/` | 项目文档与 Supabase SQL |
| `shanbay-sync/` | 抓取扇贝快照和释义的本地工具 |
| `brand/` | 图标/主题设计稿（HTML 与图片） |
| `dist/` | 本地发布产物（不提交） |
| `keys-backup/` | 签名密钥备份（不提交） |

## 代码约定

- 注释和界面文案用中文，标识符用英文。
- UI 统一从 `package:material_ui/material_ui.dart` 导入，不要直接 import `material.dart`。
- 状态管理用 Flutter 自带的 `ChangeNotifier`（`AppController`），页面用
  `ListenableBuilder` 订阅；不引入 Provider/Riverpod/Bloc。
- SQL 集中在 `lib/data/*_repository.dart`，页面不直接写 SQL。
- 时间统一存 UTC，展示时再转本地；ID 用 UUID v4。
- `Words.cardId` 是 FSRS 需要的整数编号，和 UUID 主键分开。
- 新增表或列时，必须同时更新：
  1. `app_database.dart` 的表定义和 `onUpgrade`
  2. `schemaVersion`（当前 10）
  3. `sync_tables.dart`（如果要同步）
  4. `docs/supabase-*.sql` 和 `docs/database.md`
  5. 跑 `build_runner`，再 `flutter analyze && flutter test`

## 常见坑

- **Gradle 下载超时**：见 `app/README.md` 的镜像说明，改
  `android/gradle/wrapper/gradle-wrapper.properties` 的 `distributionUrl`。
- **PowerShell 里的构建「失败」**：Gradle 警告写到 stderr 时，PowerShell 可能显示
  `NativeCommandError` 并返回非零退出码，但只要末尾出现 `Built ...apk` 就是成功。
- **`flutter_tts` 警告**：构建会提示该插件仍使用 Kotlin Gradle Plugin，
  目前不影响产物，未来 Flutter 版本可能要求升级插件。
- **versionCode 偏移**：`--split-per-abi` 会给 arm64 加 2000、arm32 加 1000，
  所以 `package_info_plus` 读到的 build 号不是 `pubspec` 里的 `+N`。版本比较用 `versionName`。
- **Windows 数据目录**：由 `Runner.rc` 的 `ProductName` 决定，改了就相当于换了一个 App，
  旧数据读不到。
- **中文路径/编码**：`dist/` 里有中文文件名，PowerShell 输出可能显示乱码；
  脚本统一用 UTF-8，别用 GBK 重新保存。
- **别把 `dist/`、`shanbay-sync/data/` 提交**：前者有发布产物，后者是个人学习数据。

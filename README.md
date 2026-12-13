# 温故 · WooGood

个人自用的考研英语学习应用。Android 和 Windows 共用一套 Flutter 代码，数据默认只存在本机，
可选通过 Supabase 在手机和电脑之间同步。

> 这是一个自用项目，不是面向大众的商业产品。功能和数据结构会随个人学习需求调整。

## 功能

- **错词导入**：导入扇贝每日快照生成的 CSV，同一「日期 + 单词」重复导入不会重复累计。
- **离线词库**：ECDICT 精简词库兜底，扇贝释义按词性分行，含英/美音标和发音。
- **FSRS 复习**：忘记 / 困难 / 良好 / 简单四档评分，按记忆保持率安排复习。
- **每日计划**：按时间或任务量生成当天的复习和新词。
- **阅读理解**：AI 生成文章和题目，支持阅读、完形填空、七选五。
- **写作素材**：AI 生成话题、范文、好词好句，可隐藏范文自测。
- **收藏与批注**：单词、好词好句、文章、题目统一收藏；阅读和范文支持高亮/下划线。
- **学习统计**：近 14 天复习量、正确率、高频错词。
- **云同步**：手机和电脑共用一份数据，离线可用，联网后增量同步。
- **应用内更新**：设置页检查新版本，下载并调起系统安装器。
- **外观**：多套主题、字体缩放、可调整的底部导航顺序；开屏动画按当前主题显示对应的脸（温 / 故 / Woo / Good）。桌面图标固定为单色象牙白，不随主题变。

## 平台

| 平台 | 要求 |
|---|---|
| Android | 8.0（API 26）及以上；arm64 或 arm32 |
| Windows | Windows 10/11 x64，自行构建 |

## 安装

### Android

1. 到 [Releases](https://github.com/JayCurly/woogood/releases) 下载最新版：
   - 绝大多数手机：`app-arm64-v8a-release.apk`
   - 较老的 32 位设备：`app-armeabi-v7a-release.apk`
2. 点击安装，首次会提示「未知来源」，允许一次即可。
3. 之后可以直接在 App 内「设置 → 软件更新」升级，不必再手动传 APK。

升级会保留本地数据。前提是 `applicationId` 和签名不变，详见
[`docs/update-guide.md`](docs/update-guide.md)。

### Windows

仓库暂不提供 Windows 安装包，需要从源码构建：

```powershell
cd app
flutter pub get
flutter build windows --release
```

产物在 `app/build/windows/x64/runner/Release/`，运行 `Wengu.exe`。

## 从源码运行

环境要求：Flutter 3.50+（Dart 3.14+）、Android SDK、Visual Studio 2022（桌面 C++ 工作负载）。

```powershell
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d windows      # 或 flutter run -d <android-device>
```

常用检查：

```powershell
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

更细的环境、命令和常见坑见 [`docs/development.md`](docs/development.md)。

## 数据与隐私

- 单词、复习记录、文章、收藏等默认保存在本机 SQLite，不上传。
- 云同步是可选功能，需要自己填 Supabase 地址和 publishable key；开启后只同步业务数据。
- 扇贝 API Key、Supabase 密钥、AI Key 都只存在本机 `shared_preferences`，不写入代码。
- AI 功能请求的是你自己配置的 OpenAI 兼容接口，Key 由你提供。
- 没有埋点、统计或任何遥测。

## 文档

| 文档 | 内容 |
|---|---|
| [`docs/status.md`](docs/status.md) | 当前进度、已知问题、下一步 |
| [`docs/development.md`](docs/development.md) | 环境、命令、约定、常见坑 |
| [`docs/architecture.md`](docs/architecture.md) | 分层、数据流、关键决策 |
| [`docs/database.md`](docs/database.md) | 本地表、云端表、迁移与同步 |
| [`docs/update-guide.md`](docs/update-guide.md) | 应用内更新与发版 |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | 贡献方式 |
| [`SECURITY.md`](SECURITY.md) | 安全问题上报与密钥管理 |

## 第三方

- [ECDICT](https://github.com/skywind3000/ECDICT)：离线词库，MIT 许可，许可证随词库打包。
- [FSRS](https://pub.dev/packages/fsrs)：间隔重复调度。
- [Flutter](https://flutter.dev)：跨平台框架。

## 许可证

MIT License，见 [LICENSE](LICENSE)。

第三方资源遵循各自许可证，详见上一节与 `app/assets/dictionary/ECDICT-LICENSE.txt`。

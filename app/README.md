# 温故 · WooGood

个人自用的 Android + Windows 学习应用。当前处于第一阶段：错词导入、离线词库、FSRS 复习、学习统计和每日学习计划。

## 当前功能

- 导入扇贝每日快照生成的 `words.csv`。
- 同一“日期 + 单词”重复导入不会重复累计。
- 手动添加错词和个人笔记。
- **释义使用扇贝词典**：中文/英文释义按词性分行，含英美音标；抓取结果只存本机。
- ECDICT 离线词库作为兜底：新词、未抓释义的词仍能显示中文释义。
- 使用 FSRS 安排复习，支持“忘记 / 困难 / 良好 / 简单”。
- 按时间或任务量生成每日单词计划。
- **学习统计图表**：近 14 天复习量、正确率趋势、高频错词排行。
- 本地 SQLite 保存单词、释义、每日记录、复习事件和学习设置。
- **云同步**：手机与电脑共用一份数据，自动推送/拉取，离线可继续学习。
- **应用内更新**：设置页检查新版本、下载并调起系统安装器，详见 `docs/update-guide.md`。

每日阅读和 AI 出题属于后续阶段。

## 云同步

后端为 Supabase（PostgreSQL + 行级安全）。建库脚本在 `docs/supabase-schema.sql`，
已建库的升级脚本在 `docs/supabase-migration-2-user-scoped-keys.sql`。

- 所有表主键为 `(user_id, id)`，不同账号可复用相同的本地 UUID。
- 每张表按 `updated_at` 增量同步，复习事件只追加、按 id 去重。
- 客户端会在推送时显式带上 `user_id`：Supabase Dart 客户端默认把缺失字段
  填成 null，会绕过数据库默认值并触发 RLS 拒绝。
- 切换账号时自动清空同步游标并全量推送。
- 配置（项目地址、publishable key）只存本机 `shared_preferences`。

工作目录里有两处「一旦确定就不能改」的标识：

| 项目 | 位置 | 影响 |
|---|---|---|
| `applicationId` | `android/app/build.gradle.kts` | 安卓升级安装、数据目录 |
| `ProductName` | `windows/runner/Runner.rc` | Windows 数据目录 `%APPDATA%\com.wy.kaoyan\<ProductName>` |

## 目录

| 路径 | 内容 |
|---|---|
| `lib/data/app_database.dart` | Drift 数据库表 |
| `lib/data/study_repository.dart` | 导入、复习队列和学习计划 |
| `lib/data/dictionary_repository.dart` | 离线词库读取 |
| `lib/services/review_scheduler.dart` | FSRS 封装 |
| `lib/ui/` | Android/Windows 共用界面 |
| `assets/dictionary/` | ECDICT 精简词库、版本和许可证 |
| `tool/build_dictionary.py` | 从 ECDICT CSV 重建精简词库 |

## 导入现有扇贝数据

Windows 调试版可直接双击 `run_windows.cmd`。它会：

1. 先运行 `shanbay-sync\fetch_definitions.py` 抓取最新释义（带缓存，只抓新词）；
2. 启动 App，并自动导入错词快照和释义。

重复启动不会重复累计，也不会叠加释义。

也可以在 App 内手动导入：

- “错词库 → 导入 CSV”：选择 `shanbay-sync\data\words.csv`
- “错词库 → 导入释义”：选择 `shanbay-sync\data\shanbay_definitions.json`

还支持表头为 `word,wrong_count` 的简单 CSV；未提供日期时使用当天。

## 安装到手机

1. 用数据线或微信/QQ 把 APK 传到手机。
2. 点击安装，系统提示“未知来源”时允许一次即可。
3. 首次打开会解压离线词库（约 7 MB），随后即可离线使用。

发布版（体积小，推荐日常使用）：

```
app\build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

调试版（含调试符号，体积大，仅在排查问题时用）：

```
app\build\app\outputs\flutter-apk\app-debug.apk
```

最低支持 Android 8.0（API 26）。绝大多数 2019 年后的手机是 arm64，装 `app-arm64-v8a-release.apk` 即可；若提示“应用未安装”，改装通用调试版。

装过一次之后，可以在 App 内「设置 → 软件更新」直接检查并安装新版本，不必再手动传 APK。
发布流程见 `docs/update-guide.md`。

## 电脑端

双击 `run_windows.cmd`，会自动导入本机最新的扇贝快照并启动。

## 在手机上同步扇贝数据

手机端与电脑端共用同一套导入逻辑，但**数据文件不会自动传输**。目前做法：

1. 电脑上运行 `shanbay-sync\sync.cmd` 生成最新快照。
2. 把 `shanbay-sync\data\words.csv` 传到手机。
3. 在 App 内“错词库 → 导入 CSV”选择该文件。

重复导入同一份文件不会重复累计。后续接入云同步后，这一步会自动化。

## 发布签名

Android 发布包使用 `android/keystore/wengu-release.jks` 签名，配置在 `android/key.properties`（两者都不进版本库）。

**这两个文件丢了，以后的新版本就无法覆盖安装到手机上，只能卸载重装并丢失数据。** 备份存放在项目根目录的 `keys-backup/`（不提交）。

签名主体：`CN=Wengu, OU=Personal, O=Wengu, L=Beijing, ST=Beijing, C=CN`

验证方式：

```powershell
apksigner verify --print-certs build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

## 开发命令

```powershell
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run -d windows
flutter build apk --debug
```

### Gradle 下载源
`app/android/gradle/wrapper/gradle-wrapper.properties` 默认使用腾讯镜像，避免 `services.gradle.org` 超时。
需要改回官方源时，把 `distributionUrl` 换成：

```properties
distributionUrl=https\://services.gradle.org/distributions/gradle-9.5.0-all.zip
```

下载前可以用 `curl.exe -sI` 确认镜像可访问。

## 重建词库

```powershell
python tool/build_dictionary.py <ecdict.csv> assets/dictionary/ecdict_core.sqlite `
  --extra-words ..\shanbay-sync\data\word_totals.csv `
  --source-commit <git-commit> `
  --source-blob <git-blob>
```

ECDICT 来源：<https://github.com/skywind3000/ECDICT>，MIT 许可。

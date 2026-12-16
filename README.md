# 温故 · WooGood

一个面向大学英语四六级、考研英语（英语一 / 英语二）的个人学习 App：错词复习 + AI 阅读/写作 + 每日外刊，Android 和 Windows 共用一套 Flutter 代码。

不登录也能离线使用；登录后可使用内置云同步、免费积分和反馈奖励。AI 是可选能力，既可以填写自己的 OpenAI 兼容接口，也可以使用发布者提供的每日免费积分。

## 功能

- **错词与复习**
  - 通过扇贝 API Key 自动拉取每天不认识的词，也支持导入扇贝 CSV、手动添加、阅读中收藏生词。
  - 内置 ECDICT 离线词库（音标、释义、词性）；复习时三档自评（不认识 / 模糊 / 认识），FSRS 安排复习。
  - 每日计划可按时间或任务量设置，支持新词上限、背词顺序、复习历史与错题回收站。
- **发音**
  - 单词英/美发音统一使用在线发音并缓存到本机，复习页和词库页提前预加载，点喇叭更快；离线时回退系统 TTS。
  - 外刊支持整篇朗读（Android），分段朗读、暂停/继续、进度条，退出页面自动停止。
- **每日外刊**
  - 新闻来自 BBC、The Guardian、DW、NPR、ScienceDaily、CGTN，栏目来自 Wikipedia（特色条目 / 你知道吗 / 历史上的今天）。
  - 每篇带来源、原文链接、逐段中文翻译；支持划词、高亮/下划线、复制、收藏和生词本。
  - 发布者可以提前看到明天内容，支持长按删除 / 重新生成；外刊每天 5 篇新闻 + 1 篇栏目可在发布者管理里调整。
  - 精读模式可查看本段生词（匹配自己的错词库）和 AI 预生成的本段重点词 / 短语。
- **练习与写作**
  - AI 生成阅读理解、完形填空、七选五，按四级 / 六级 / 英语二 / 英语一难度出题。
  - 阅读生成拆分为「全文+翻译」和「题目+解析」，校验入库后才扣积分。
  - 写作素材（话题、范文、好词好句），范文可隐藏自测。
  - 历史文章与题目可回看，支持文章难度标签。
- **回声 · Echo 纯文字论坛**
  - 登录用户可发帖、评论、点赞、收藏；可设置昵称，默认英文单词 + 4 位数字（如 `Sunny4827`）。
  - 发帖与编辑使用完整编辑页，发布后可随时重新编辑；自己的帖子自动进入「收藏 → 文章」快照，编辑时同步更新。
  - 帖子支持点赞、收藏、评论和评论点赞；回声主页可按「最新 / 精华 / 收藏」筛选，收藏页显示自己的帖子快照。
  - 鼓励用英语交流；帖子和评论可手动点「译」调用 AI 翻译，结果云端缓存，所有人（包括游客）可看已缓存译文。
  - 发帖人可让 AI 给出语法、用词与表达改进建议，可收起/展开，仅自己可见；自己的帖子自动保存 AI 建议，编辑后旧译文和建议失效可重新生成。
  - 论坛按自然月清零，普通旧帖和评论/点赞/翻译会清理并释放空间；发布者可设「精华」，精华帖及评论永久保留。
  - 游客可只读浏览帖子和已缓存译文；发帖/评论/点赞/收藏/新翻译需登录。发布者可管理帖子和评论。
- **收藏与批注**
  - 收藏单词、好词好句、文章、整套题目/试卷、完整写作素材；支持长按多选、批量删除、按分类筛选。
  - 收藏详情支持「展开全文」页面，文章、帖子、整套题（含翻译/选项/答案/解析）和作文素材按原结构展示。
  - 阅读、范文和外刊正文可高亮、下划线、写笔记；批注随账号同步。
- **统计、提醒与外观**
  - 14 天复习量、正确率、高频错词、每日学习时间表。
  - 每日提醒：单词复习、阅读练习、写作素材、外刊；Android 走系统通知，Windows 在 App 内提醒（电脑端还可选择到点自动生成阅读/写作）。
  - 四套主题（温 / 故 / Woo / Good）、字体缩放、手机底部导航（今日/单词/练习/外刊/回声，收藏移到右上角并作为独立页面打开）长按拖拽排序、Windows 字体适配。
- **免费积分与反馈**
  - 登录后免费积分采用电池容量：每日基础积分 + 满 15 分钟活跃奖励是启动充电，反馈、首次发帖、收到点赞/评论/评论点赞可继续充电；余额不超过电池容量，花掉后有空位可继续充，每天 0 点恢复。
  - 阅读/写作 5 分、翻译/写作建议 2 分、补词 1 分/词；不够再用自己的 AI Key。电池容量、基础/活跃积分、首次发帖奖励、互动奖励与每日次数上限、全局每日消耗上限都由发布者在云端配置，当天立即生效。
  - 设置里可发送意见反馈，发布者可在发布者管理中查看；成功反馈可按配置奖励当天积分（每天最多 1 次）。
  - 发布者管理可查看今日活跃账号总数。
  - 设置 → 数据与关于 → 分享给同学。
- **账号、同步与更新**
  - 游客数据只保存在本机；登录后每个账号本机独立分库，启动、切回前台和前台每 10 分钟自动同步，也支持手动同步。
  - App 内检查 GitHub Releases 更新并下载 APK；正式版 / 测试版通道自动识别。

## 平台

| 平台 | 要求 |
|---|---|
| Android | 8.0（API 26）及以上，arm64 或 arm32 |
| Windows | Windows 10/11 x64，自行构建 |

## 安装

### Android

1. 到 [Releases](https://github.com/JayCurly/woogood/releases) 下载最新 APK：
   - 绝大多数手机选 `app-arm64-v8a-release.apk`
   - 较老的 32 位设备选 `app-armeabi-v7a-release.apk`
2. 首次安装按系统提示允许「安装未知来源应用」。
3. 后续在 App 内「设置 → 数据与关于 → 软件更新」检查和升级。

正式版请在 Releases 中选择 Latest；测试版会标记 Pre-release，可在设置里开启测试通道。

### Windows

目前不提供 Windows 安装包，需要源码构建：

```powershell
cd app
flutter pub get
flutter build windows --release
```

产物位于 `app/build/windows/x64/runner/Release/`，运行其中的 `Wengu.exe`。

## 从源码运行

需要 Flutter 3.50+（Dart 3.14+）、Android SDK、Visual Studio 2022（含 C++ 桌面工作负载）。

```powershell
cd app
flutter pub get
dart run build_runner build
flutter run -d windows      # 或 flutter run -d <android-device>
```

检查：

```powershell
flutter analyze
flutter test -j 1
flutter build apk --release --split-per-abi
```

更多开发信息、目录结构、常见坑见 [`docs/development.md`](docs/development.md)。

## 数据与隐私

- 错词、复习记录、收藏、批注、文章、设置默认保存在本机 SQLite。
- 不登录只在本机保存；登录后使用内置 Supabase 服务器进行跨设备同步（也可在设置里改用自己的 Supabase 项目）。云端按账号 RLS 隔离，外刊内容所有人共享只读，发布者管理仅发布者账号可见。
- 扇贝 API Key、AI Key 只保存在本机 `shared_preferences`，不上传代码仓库，不写入代码；内置 Supabase publishable key 仅用于连接内置服务器。
- AI 生成可选择：
  - 免费积分：由 Edge Function 代理发布者的 AI 接口，普通用户拿不到 Key，消耗每日积分；
  - 自己的 Key：在自己的设备上直接调用 OpenAI 兼容接口，不经过发布者。
- 意见反馈内容会存入云端供发布者查看；没有广告、埋点或第三方统计。
- 备份：关闭 App 后复制应用私有目录下的 SQLite 文件即可；换机请优先使用同账号云同步。

## 文档

| 文档 | 用途 |
|---|---|
| [`docs/status.md`](docs/status.md) | 当前进度、版本、已知问题与下一步 |
| [`docs/development.md`](docs/development.md) | 环境、命令、约定与常见坑 |
| [`docs/architecture.md`](docs/architecture.md) | 分层、数据流与关键决策 |
| [`docs/database.md`](docs/database.md) | 本地表、云端表、迁移与同步 |
| [`docs/reading-types.md`](docs/reading-types.md) | 阅读题型、出题规则与翻译存储 |
| [`docs/update-guide.md`](docs/update-guide.md) | 应用内更新与发版 |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | 贡献方式 |
| [`SECURITY.md`](SECURITY.md) | 安全与漏洞报告 |

## 致谢

- [ECDICT](https://github.com/skywind3000/ECDICT)：离线词库，MIT 协议，许可证随词库一起分发。
- [FSRS](https://pub.dev/packages/fsrs)：间隔重复调度算法。
- [Flutter](https://flutter.dev)：跨平台框架。

## 许可证

MIT License，见 [LICENSE](LICENSE)。

第三方词库遵循其原始许可证，详见 `app/assets/dictionary/ECDICT-LICENSE.txt`。

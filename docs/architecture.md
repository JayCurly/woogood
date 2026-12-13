# 架构

## 总览

```
┌─────────────────────────────────────────────────────────────┐
│ UI  lib/ui（页面 / 组件 / 主题 / 导航）                      │
└──────────────────────────────┬──────────────────────────────┘
                               │ ListenableBuilder
┌──────────────────────────────▼──────────────────────────────┐
│ AppController（ChangeNotifier，全局状态与业务编排）           │
└───────┬──────────────────────────────────────┬──────────────┘
        │                                      │
┌───────▼────────────────────┐    ┌────────────▼──────────────┐
│ 仓库 lib/data              │    │ 服务 lib/services         │
│ Study / Reading / Writing  │    │ AI / 发音 / 通知 / 同步   │
│ Favorites / Annotations    │    │ 更新 / 窗口 / 偏好        │
└───────┬────────────────────┘    └────────────┬──────────────┘
        │                                      │
┌───────▼────────────────────┐    ┌────────────▼──────────────┐
│ Drift → 本地 SQLite        │    │ Supabase / HTTP / 系统通道│
└────────────────────────────┘    └───────────────────────────┘
```

没有依赖注入框架。所有对象在 `main.dart` 里手动创建，通过构造函数传给 `AppController`。
这样依赖关系一眼能看完，个人项目不需要更重的方案。

## 启动流程

`main.dart` 的顺序是有意安排的：

1. 打开 Drift 数据库（`kaoyan_english.sqlite`，开启外键）。
2. 初始化 `AssetDictionaryRepository`，把 ECDICT 词库解压/读到本地。
3. 创建各仓库和 `AppController`。
4. 读取开发用环境变量，可选地导入 CSV / 释义、生成阅读或写作。
5. `CloudConfig.loadConfig()` 只读 `shared_preferences`，不联网，所以不会拖慢启动。
6. `runApp(StudyApp)`。
7. 界面显示后才异步初始化 Supabase，登录状态下自动同步一次；失败只打日志。

原则：**启动路径上不做网络请求**。云同步和 AI 都在界面显示之后才碰网络。

## 分层职责

### UI 层

- 页面在 `lib/ui/pages/`，可复用组件在 `lib/ui/widgets/`。
- 页面不直接访问数据库，也不直接发 HTTP；需要数据时调用 `AppController` 的方法。
- 通过 `ListenableBuilder(listenable: controller)` 响应状态变化。
- 主题、间距、导航顺序分别由 `app_theme.dart`、`app_spacing.dart`、`nav_section.dart` 定义。

### AppController

`lib/app_controller.dart` 是唯一的全局状态容器，持有：

- 学习设置、今日摘要、统计、当前复习卡、单词列表
- 阅读文章、写作素材、收藏、批注
- 主题、字体缩放、导航顺序、发音偏好、AI 配置
- 同步状态、错误与提示信息

它负责编排多个仓库/服务的调用顺序，例如「评分 → 更新 FSRS → 写复习事件 → 刷新统计」。

### 仓库层

| 仓库 | 职责 |
|---|---|
| `StudyRepository` | 单词、释义、每日记录、导入、复习队列、计划、统计 |
| `ReadingRepository` | 文章、题目、答题记录 |
| `WritingRepository` | 写作素材 |
| `FavoritesRepository` | 五类收藏及笔记 |
| `AnnotationsRepository` | 高亮/下划线批注 |
| `DictionaryRepository` | 读取离线 ECDICT 词库 |

仓库只依赖 `AppDatabase`，不依赖 UI 和 `AppController`，因此可以直接在测试里用内存数据库跑。

### 服务层

| 服务 | 职责 |
|---|---|
| `SyncService` | Supabase 登录与增量同步 |
| `UpdateService` | 检查 GitHub Release、下载、校验、安装 |
| `ReadingGenerator` / `WritingGenerator` | 调 AI 接口生成内容 |
| `WordEnricher` | 用 AI 补充单词信息 |
| `AiConfig` | 保存 AI 地址、Key、模型、开关与每日限额 |
| `PronunciationService` | 播放扇贝音频，失败时回退系统 TTS |
| `NotificationService` | 通过平台通道安排每日通知 |
| `SplashGate` | 开屏动画：按当前主题画对应的脸 + 名字，1.5 秒后淡出 |
| 各 `*Preferences` | 用 `shared_preferences` 保存本机偏好 |

## 主要数据流

### 导入扇贝快照

```
选文件 → previewShanbayCsv（解析、校验）
      → importPreview
      → 按 normalized_word 找/建 Words
      → 写 ShanbayDailyRecords（日期+单词唯一）
      → 累计 word 的错误次数与导入批次
```

重复导入同一份文件不会重复累计，这是由唯一键保证的。

### 复习

```
取到期卡片 → 用户评分（忘记/困难/良好/简单）
          → ReviewScheduler（FSRS 计算新状态）
          → 更新 WordReviewStates
          → 追加 ReviewEvent
          → 更新 Words 的复习/错误计数
          → 刷新今日摘要与统计
```

`ReviewEvent` 只追加，不修改，方便同步和回溯。

### 阅读 / 写作生成

```
AiConfig（本机） → ReadingGenerator/WritingGenerator
                → OpenAI 兼容接口 /v1/chat/completions
                → 解析 JSON → 写入 Articles/Questions 或 WritingSessions
                → UI 展示；阅读答题另写 ReadingAttempts
```

AI 开关、每日限额都只在本机生效，不参与云同步。

### 云同步

```
逐表：读游标 → push 本地变更（upsert） → pull 远端变更 → 写游标
```

- 时间列用于增量；`updated_at` 或只追加表的 `created_at`。
- 回看窗口 10 分钟，抵消设备时钟偏差。
- 普通表后写者优先；复习事件、导入批次等只追加表用 `ignoreDuplicates`。
- 切换账号会清空所有游标并全量推送。
- 推送时显式带 `user_id`，因为 Dart 客户端会把缺失字段填成 null，绕过数据库默认值并触发 RLS 拒绝。

### 应用内更新

```
检查 GitHub /releases/latest
  → 比较 versionName
  → 按 Build.SUPPORTED_ABIS 选 APK 资产
  → 下载到 cache/updates
  → （可选）sha256 校验
  → FileProvider 生成 content:// → 系统安装器
```

## 关键决策与取舍

| 决策 | 原因 | 代价 |
|---|---|---|
| 本地优先，云同步可选 | 离线也能背单词，数据在自己手里 | 同步冲突需要策略 |
| UUID 主键 + 独立 `card_id` | 两端离线生成的 ID 不冲突；FSRS 需要整数 | 两套标识要维护 |
| Drift + 手写同步表描述 | 本地和云端列名一致，增量同步逻辑简单 | 改表要同步改三处 |
| 后写者优先 | 实现简单，符合单人多设备场景 | 同时编辑同一条会丢一边 |
| `ChangeNotifier` | Flutter 自带，依赖少 | 状态多了以后要手动拆分 |
| AI 用用户自备的 OpenAI 兼容接口 | 不绑厂商，不代管 Key | 用户要自己配置 |
| 更新走 GitHub Releases | 不维护更新服务器 | 必须公开仓库；无静默安装 |
| 分架构 APK | 体积小 | 要按 ABI 选择资产；versionCode 有偏移 |

## 边界与限制

- 只支持 Android 和 Windows，没有 iOS/Web。
- 单用户模型：本地设置固定 `id = 1`；云端靠 `user_id` 隔离。
- 同步是手动/启动触发，没有后台常驻或实时推送。
- Windows 端没有自动替换更新。
- Android 安装更新需要用户在系统界面确认一次。
- 没有崩溃上报、埋点或远程配置。

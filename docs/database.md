# 数据库

本地用 SQLite（Drift），云端用 Supabase PostgreSQL。两边列名一一对应，
只有大小写、时间和布尔的表示方式不同，同步逻辑靠这一点做得很薄。

## 本地数据库

- 文件（按账号分库）：
  - 游客：`kaoyan_english.sqlite`
  - 登录账号：`kaoyan_english-<uid>.sqlite`
  - 切换账号时关闭旧库、打开新库，并重建 `AppController` 与整个界面
- 位置：
  - Android：应用私有目录 `/data/data/com.wy.kaoyan.kaoyan_english_app/files/`
  - Windows：`%APPDATA%\com.wy.kaoyan\kaoyan_english_app\`
- 外键：连接时执行 `PRAGMA foreign_keys = ON`
- `schemaVersion`：**19**（`app/lib/data/app_database.dart`）

### 表

| 表 | 用途 | 主键 / 唯一键 | 关键列 |
|---|---|---|---|
| `words` | 单词主表 | `id`；`normalized_word` 唯一；`card_id` 唯一 | 音标、音频、释义、标签、笔记、错误/复习计数 |
| `word_senses` | 按词性拆分的释义 | `id`；(`word_id`,`language`,`part_of_speech`,`definition`) 唯一 | `sort_order` |
| `word_review_states` | 每个词的 FSRS 状态 | `word_id` | `state`、`step`、`stability`、`difficulty`、`due_at` |
| `review_events` | 每次复习的追加记录 | `id` | 评分、耗时、前后状态、前后到期时间 |
| `shanbay_daily_records` | 扇贝每日快照 | `id`；(`source_date`,`word_id`) 唯一 | `unknown_count`、`reported_cumulative`、`book_name` |
| `import_batches` | 每次 CSV 导入摘要 | `id` | 行数、新增词数、变更记录数、跳过行数 |
| `study_settings` | 学习设置（单行 `id = 1`） | `id` | 计划模式、时长、上限、保持率、发音偏好、背词计划模式（`word_plan_mode`） |
| `articles` | 阅读文章 | `id` | `exercise_type`（reading/cloze/newtype）、`body`、`validated` |
| `article_questions` | 文章题目 | `id` | 选项、答案、解析、`options_json`（七选五 A–G） |
| `reading_attempts` | 答题记录 | `id` | `answers_json`、正确数、总题数、耗时 |
| `writing_sessions` | 写作素材 | `id` | 话题、范文、`phrases_json`、`tips_json` |
| `favorites` | 收藏 | `id`；(`kind`,`ref_id`) 唯一 | 五类：word/phrase/sentence/article/question；`content` 是快照 |
| `annotations` | 批注 | `id` | `ref_type`、`ref_id`、起止偏移、`style`（highlight/underline）、`is_deleted` |
| `daily_posts` | 每日外刊本地缓存（共享只读） | `id` | `day`、`kind`（news/story）、`tag`、`sort_order`、`read_at`、`source_url`、`source_title`、`source_fingerprint` |
| `daily_word_plans` | 固定每日计划当天名单（仅本机） | `day` | `word_ids`（JSON 数组，保持顺序）、`created_at` |
| `daily_usage` | 每日各栏目使用时长 | (`day`,`section`) | `seconds` |
| `sync_state` | 同步游标 | `key` | `account`、`cursor:<表名>` |

时间列统一存 UTC。Drift 默认把 `DateTime` 存成 Unix 秒；云端存 `timestamptz`。

### 迁移历史

| 版本 | 变更 |
|---|---|
| 2 | `words` 增加英/美音标与音频 URL；新增 `word_senses` |
| 3 | `study_settings` 增加 `audio_accent` |
| 4 | 新增 `sync_state` |
| 5 | 新增 `articles`、`article_questions`、`reading_attempts` |
| 6 | `article_questions` 增加 `created_at` |
| 7 | 新增 `writing_sessions` |
| 8 | `articles` 增加 `exercise_type`、`instructions`；题目增加 `options_json` |
| 9 | 新增 `favorites` |
| 10 | 新增 `annotations` |
| 11 | `articles` 增加 `updated_at`（补翻译后能同步） |
| 12 | 新增 `daily_posts` |
| 13 | `words` 增加 `deleted_at`（软删除） |
| 14 | 新增 `daily_usage` |
| 15 | `study_settings` 增加 `new_word_order` |
| 16 | `articles` 增加 `level` |
| 17 | `daily_posts` 增加 `tag`（NEWS / DID YOU KNOW / ON THIS DAY / FEATURE） |
| 18 | `daily_posts` 增加 `vocab`（每段重点词/短语 JSON） |
| 19 | `daily_posts` 增加 `source_url` / `source_title` / `source_fingerprint`；`study_settings` 增加 `word_plan_mode`（默认 `fixed`）；新增 `daily_word_plans` 保存固定每日计划名单 |

迁移在 `onUpgrade` 里按 `from < N` 逐级执行。升级安装时数据保留，前提是
`applicationId` 和签名不变。

## 云端数据库

建库顺序：

1. `docs/supabase-schema.sql`（基础表 + RLS + 动态策略）
2. `docs/supabase-migration-2-user-scoped-keys.sql`（主键改为 `(user_id, ...)`）
3. `docs/supabase-migration-3-reading.sql`
4. `docs/supabase-migration-4-writing.sql`
5. `docs/supabase-migration-5-exercise-types.sql`
6. `docs/supabase-migration-6-favorites.sql`
7. `docs/supabase-migration-7-annotations.sql`
8. `docs/supabase-migration-8-article-updated-at.sql`

> 全新项目也要按顺序跑完 2–8，不能只跑 `supabase-schema.sql`。

### 共同约定

- 每张业务表都有 `user_id uuid not null default auth.uid()`。
- 主键：
  - 一般表：`(user_id, id)`
  - `word_review_states`：`(user_id, word_id)`
  - `study_settings`：`(user_id, id)`，每个账号一行设置
- 行级安全（RLS）：`select` 和写操作都限制 `user_id = auth.uid()`。
- 索引：`(user_id, updated_at)` 或 `(user_id, created_at)`，配合增量游标。
- 唯一索引：`words(user_id, normalized_word)`、`shanbay_daily_records(user_id, source_date, word_id)`。

### 表清单

`words`、`word_senses`、`word_review_states`、`review_events`、
`shanbay_daily_records`、`import_batches`、`study_settings`、
`articles`、`article_questions`、`reading_attempts`、`writing_sessions`、
`favorites`、`annotations`。

`sync_state` 只在本地，不同步。

共享 / 服务端专用表（不参与普通账号同步，见对应迁移 SQL）：

- `daily_posts`：外刊内容，所有人可读、只有发布者可写；`tag` 列在迁移 13 加入，`vocab`（每段重点词/短语 JSON）在迁移 15 加入；迁移 21 增加 `source_url` / `source_title` / `source_fingerprint` 保存原始素材用于去重。
- `app_config`：单行 `id = 'main'`，存放外刊每日数量、免费积分与论坛奖励参数；所有人可读、只有发布者可写。
  迁移 17 增加 `battery_cap`（电池容量，默认 30，首次迁移取基础+活跃）、`first_post_bonus`（默认 10）、`interaction_bonus`（默认 5）、`interaction_daily_limit`（默认 3）。
- `app_secrets`：发布者的 AI 接口配置，仅服务端与发布者可访问。
- `free_credits`、`free_usage`：免费积分与用量，由 `free-generate` 用 service_role 读写；`bonus` 记录额外奖励，
  迁移 17 增加 `base_granted` / `active_amount`（拆分基础与活跃奖励）和 `opened`（奖励触发器创建的行不计入今日活跃账号）。
- `user_feedback`：用户意见反馈，仅发布者可读；写入与奖励发放由 `free-generate` 用 service_role 完成。
- `forum_profiles` / `forum_posts` / `forum_comments` / `forum_likes` / `forum_feedback`：回声论坛（迁移 16）；
  游客只读当前月与精华，登录用户写入自己的数据，`forum_feedback` 仅作者本人可读；`forum_cleanup()` 每月清理非精华旧帖。
- `forum_comment_likes`：评论点赞（迁移 17），游客只读，登录用户只能插入/删除自己的点赞。
- `forum_reward_events`：论坛积分奖励记录（迁移 17），只允许安全定义函数与 service_role 访问；唯一键防重复，触发器负责首次发帖和收到的互动奖励，遵守每日次数上限与电池容量。
- 迁移 17 还提供 `forum_update_post()`：只有帖子作者可以修改标题/正文，保存时清空旧译文和旧写作建议，并写入 `updated_at`。
- 迁移 18（`supabase-migration-18-nickname-unique.sql`）：`forum_profiles` 昵称不区分大小写唯一（已有重名自动加数字后缀），`forum_ensure_profile()` 撞名自动顺延，`forum_set_nickname()` 重名返回 `nickname_taken`；注销账号时由 `auth.users` 触发器清理该用户的论坛数据与昵称，释放昵称。
- 迁移 19（`supabase-migration-19-forum-topic.sql`）：`app_config` 增加 `forum_topic` / `forum_topic_day`，保存发布者 AI 额度按北京时间每天生成并缓存的回声英文话题；`free-generate` 新增 `forum_daily_topic` 动作（登录用户可触发生成，游客只读公共缓存）。
- 迁移 20（`supabase-migration-20-forum-topics-rewards.sql`）：新增 `forum_daily_topics`（按 date 保存每天话题，公开读、发布者可写）；迁移旧话题；`forum_posts` 增加 `topic_day` / `topic_text` 保存发帖时的话题快照；`app_config` 增加 `forum_topic_auto`；`pg_cron` + `pg_net` 每天 UTC 16:05（北京时间 00:05）调用 `forum-topic-auto` Edge Function 自动生成发布当天话题；更新触发器：给别人帖子点赞/评论时对方和自己各得一次互动奖励。
- 迁移 21（`supabase-migration-21-external-dedupe-topic-translations.sql`）：`daily_posts` 增加原始素材字段；`forum_daily_topics` 增加 `topic_zh` 中文翻译；`forum_posts` 增加 `topic_translation` 保存发帖时的话题翻译快照。
- `news-feed` v8：头条改为 BBC World / Guardian World / Al Jazeera / DW / France 24 / NPR World 多源共同报道投票（回退 BBC World）；每源取更多候选并补抓正文；接受 `excludeUrls` / `excludeTitles` 过滤；同一天来源分散。客户端按最近 14 天源链接和原始素材指纹去重；发布者可补全缺少的新闻/栏目篇目。
- `free-generate` v19：每日话题生成同时输出英文与中文翻译（`topicZh`），新增 `forum_topic_translate` 动作；`forum-topic-auto` v3 同步生成并保存 `topic_zh`。
- 迁移 22（`supabase-migration-22-forum-notifications-replies.sql`）：`forum_comments` 增加 `reply_to_id`（`on delete set null`）与 `reply_to_nickname`；新增 `forum_notifications`（收件人只读/标记已读，触发器写入点赞帖子、评论帖子、回复评论、点赞评论通知；取消点赞/删帖删评论级联清理；`forum_cleanup` 清理 90 天前消息；注销账号清理相关消息）。
- `free-generate` v20：`forum_review` 长帖建议提示词限制挑 3–6 处、输出上限 3000 tokens、等待上限 120 秒（格式不变）。
- `free-generate` v21：新增 `forum_revise` 动作，按已有 `forum_feedback` 生成 JSON 修改稿 `{title, body}`（不直接改帖子；非发布者 2 积分，失败退回）；客户端在编辑页确认保存后才通过 `forum_update_post()` 更新原帖并清空旧译文/旧建议。
- `free-generate` v22：话题生成改为 30 个类别池 + 最近 30 天历史排除 + 相似度过滤 + 一次 3 个候选（`forum_topic_generate` 返回候选供发布者选择；`forum_daily_topic` 自动选第一个）；`forum_revise` 正文上限同步为 3000。
- `forum-topic-auto` v4：与 `free-generate` 相同的话题类别/历史去重/候选逻辑，自动选第一个写入并保存 `category`。
- 迁移 23（`supabase-migration-23-forum-limits-topic-categories-external-auto.sql`）：`forum_update_post()` 正文上限改为 3000；`forum_daily_topics` 增加 `category`；`app_config` 增加 `external_auto_enabled`（默认 true）、`external_auto_time`（默认 `06:30`，北京时间）、`external_auto_last_day/status/run_at`；`app_secrets` 增加 `external_cron_token`；创建每 5 分钟检查一次的 `external-posts-auto` pg_cron 任务调用 `external-publish`。
- `news-feed` v9：除发布者登录外，允许服务端 `external-publish` 使用 service_role 内部调用；保持原有多源抓取和排除参数。
- `external-publish` v1：服务端外刊生成函数（verify_jwt=false，使用发布者 JWT 或 `x-cron-token` 鉴权）。支持 `fill`（服务端补全今天/昨天/明天缺少篇目，使用云端 `app_secrets` AI 配置和 `news-feed` 抓取，写 `daily_posts`）、`regenerate`（替换指定篇目）、`cron`（到设定北京时间且当天未齐时自动补全，每次时间预算约 105 秒，可跨多次检查续完）。客户端手动发布/重新生成不再依赖本机 AI Key。
- `free-generate` v23：新增仅发布者可见的 `publisher_usage`，读取 `free_credits` 统计今日消耗/发放/计费账号数、全局每日上限和剩余额度及近 7 天用量。
- 迁移 24（`supabase-migration-24-forum-images.sql`）：`forum_posts` 增加 `images jsonb`（最多 3 张，约束 `forum_posts_images_limit`）；`forum_update_post(uuid,text,text,jsonb default null)` 同步保存图片列表；创建 Storage 公开桶 `forum-images`（5 MB，JPEG/PNG/WebP）及用户目录 RLS（发布者可删任意图片）；每天北京时间 03:00 的 pg_cron 任务调用 `forum-images-cleanup` 清理未引用孤儿图片。
- `forum-images-cleanup` v1：verify_jwt=false，发布者 JWT 或 `x-cron-token` 鉴权；递归列出 `forum-images`，对比 `forum_posts.images` 引用路径，删除超过 1 小时的孤儿图片。
- 云迁移 9–24：`supabase-migration-9-daily-content.sql`、`-10-credits.sql`、`-11-soft-delete.sql`、`-12-article-level.sql`、`-13-admin-config.sql`、`-14-feedback.sql`、`-15-vocab.sql`、`-16-forum.sql`、`-17-forum-v2.sql`、`-18-nickname-unique.sql`、`-19-forum-topic.sql`、`-20-forum-topics-rewards.sql`、`-21-external-dedupe-topic-translations.sql`、`-22-forum-notifications-replies.sql`、`-23-forum-limits-topic-categories-external-auto.sql`、`-24-forum-images.sql`。
- `app_config` 在迁移 14 增加 `feedback_bonus`（默认 5，0 表示关闭反馈奖励）。

## 同步规则

定义在 `app/lib/data/sync_tables.dart`，每张表描述：列名、日期列、游标列、是否只追加。

| 规则 | 说明 |
|---|---|
| 列名映射 | 本地 `camelCase` ↔ 远端 `snake_case` |
| 时间 | 本地 Unix 秒 ↔ 远端 ISO8601 字符串（UTC） |
| 布尔 | 本地 0/1 ↔ 远端 `boolean` |
| 游标 | 普通表用 `updated_at`；只追加表用 `created_at` / `imported_at` |
| 回看窗口 | 游标前推 10 分钟，抵消设备时钟偏差 |
| 推送 | `upsert`；只追加表用 `ignoreDuplicates: true` |
| 拉取 | 按主键覆盖本地（后写者优先） |
| 换账号 | 清空 `sync_state`，全量推送并重拉 |
| 显式 `user_id` | 客户端推送时必须带上，否则会被填成 null 并触发 RLS 拒绝 |

只追加表：`review_events`、`import_batches`、`article_questions`、
`reading_attempts`、`writing_sessions`。

`articles` 从 1.3.5 起改为可更新（游标 `updated_at`），这样补翻译只改 `body` 也能同步。

## 改表清单

新增列：

1. `app_database.dart` 加列
2. `schemaVersion` +1，在 `onUpgrade` 里加 `addColumn`
3. 跑 `dart run build_runner build --delete-conflicting-outputs`
4. 如果要同步：更新 `sync_tables.dart`
5. 云端加 SQL 迁移文件，并在 `docs/supabase-schema.sql` 同步（方便新库一次建好）
6. 更新本文件
7. `flutter analyze && flutter test`

新增表还要注意：`@DriftDatabase` 的 `tables` 列表、外键、唯一键、同步顺序。

## 备份与恢复

- 本地 SQLite 在应用私有目录，连接时可能产生 `-wal` / `-shm` 文件。
- 备份：**关闭 App 后**把三个文件一起复制出来。
- 恢复：关闭 App，覆盖回原目录，再启动。
- 云端数据由 Supabase 负责；只要 `user_id` 对得上，换设备登录后会自动拉回。
- 最稳妥的备份是「本地数据库 + 云端账号」双份。

## 常见问题

| 现象 | 原因 |
|---|---|
| 升级后数据没了 | 改过 `applicationId` / `ProductName`，或卸载重装 |
| 同步报 RLS 错误 | 推送时没带 `user_id`，或登录账号与数据不匹配 |
| 换账号后旧数据出现在新账号 | 换账号时应清空游标并全量推送；检查 `sync_state` |
| 两端的修改互相覆盖 | 后写者优先策略的正常结果，见「关键决策」 |
| `database is locked` | 同时开了两个 App 实例，或备份时没关闭 App |

# 项目状态

> 最后更新：2026-12-13
> 新会话开始先读这一页，结束把进展写回这里。

## 当前版本

- 源码版本：`1.2.0+4`（`app/pubspec.yaml`）
- 已构建发布包：`app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`（24.6 MB，versionCode 2004）
- 已构建发布包：`app/build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`（22.6 MB，versionCode 1004）
- 签名：发布密钥 `CN=Wengu, OU=Personal, O=Wengu, L=Beijing, ST=Beijing, C=CN`
- GitHub 仓库：<https://github.com/JayCurly/woogood>（已推送，`main` 跟踪 `origin/main`）
- Release：<https://github.com/JayCurly/woogood/releases/tag/v1.2.1>（Latest，含两个 APK，未标 prerelease）

## 已完成

- 错词导入（扇贝 CSV，按「日期 + 单词」去重）、手动添加、笔记。
- ECDICT 离线词库 + 扇贝释义（按词性分行、音标、发音）。
- FSRS 复习调度与每日计划（按时间/任务量）。
- 学习统计（14 天复习量、正确率、高频错词）。
- 阅读理解、完形填空、七选五；AI 生成文章与题目。
- 写作素材（话题、范文、好词好句），范文可隐藏自测。
- 收藏（单词/好词好句/文章/题目）与批注（高亮/下划线）。
- 云同步（Supabase，增量推送/拉取，离线可用）。
- 外观：主题、字体缩放、导航顺序、四种桌面图标（与主题分开选择）。
- **应用内更新**：检查 GitHub 最新 Release → 按 ABI 下载 APK → 校验 → 调起系统安装器。
- 文档体系：`README.md`、`docs/*`、`CONTRIBUTING.md`、`SECURITY.md`、`AGENTS.md`。
- MIT `LICENSE` 已添加。
- 根 `.gitignore`：排除签名、发布产物和个人数据。
- 已推送到 GitHub，`main` 跟踪 `origin/main`。
- 已发布 `v1.0.1` Release，附带 arm64 / arm32 两个 APK。

## 待办（按优先级）

1. [ ] 手机装一次 `1.2.0+4`，确认进度条乱码已修复、三档按钮文字正常、图标选择正常、引导流程顺畅。
2. [ ] 用同学的邮箱真机走一遍引导：注册账号 → 同步 → 出题。
3. [x] 发布 `v1.2.0` Release（两个 APK 已上传，标记 Latest）。
4. [ ] 导航顺序改成长按拖拽（现在是上下箭头）。
5. [ ] 排查阅读/写作双端同步条数对不上的问题。
6. [ ] 可选：Windows 系统通知（目前只有 App 内提示）。
7. [ ] 测试偶发不稳定（nav_order / display_preferences / collection / reading_ui），暂未定位，单独运行可过。

## 已知问题与限制

- **Android 无法静默安装**：侧载应用最后一步必须由用户在系统界面确认。
- **Windows 不能自动更新**：运行中的 exe 不能覆盖自己，只提供下载链接。
- **GitHub API 限额**：未登录 60 次/小时/IP；私有仓库需要 token，当前不支持。
- **split-per-abi 的 versionCode 偏移**：arm64 的 versionCode 是 `2000 + build`，arm32 是 `1000 + build`，所以版本比较用 `versionName`，不要比 `versionCode`。
- **更新检查时机**：打开设置页时静默检查一次（每进程一次），没有后台定时检查。
- **`mandatory` 字段**：清单模式已解析，但界面没有做强制更新。
- **同步冲突**：按 `updated_at` 后写者优先，两端同时改同一条会丢一边；复习事件只追加，不受影响。
- **同步不是实时**：启动后异步同步一次，界面没有后台轮询。
- **AI 功能**：依赖用户自备的 OpenAI 兼容接口；默认每日限额 1 次。
- **构建警告**：`flutter_tts` 仍使用 Kotlin Gradle Plugin，未来 Flutter 版本可能拒绝构建。

## 最近会话记录

### 2026-12-13（应用图标定稿：四张脸）

- 四个桌面图标的图形定稿，语法各不相同（不只是换配色）：
  - **温**：铜发 + 圆瞳 + 细弧嘴（描线感）
  - **故**：松绿墨印（眼盘实心、瞳孔挖白）+ 绿框老花镜 + 砖红抿嘴
  - **Woo**：紫发 + 一弯一圆（眨眼）+ 青色小圆嘴
  - **Good**：金发 + 双弯眼 + 珊瑚色大张口
- `tool/generate_icons.py` 是唯一的图形来源：改 `ICONS` 表后重跑，会同时重写
  四个矢量图、四个自适应图标、manifest 里的 alias 块。
- 应用图标改成 `@mipmap/ic_launcher_gu`（原来是 Flutter 默认 PNG），
  这样即使桌面残留旧条目，回落到应用图标也是我们的一张，不会露出 Flutter 的图。
- 默认启用的 alias 改成「故」，与默认主题一致。
- `Windows`：`tool/make_windows_icon.py` 生成 `app_icon.ico`（16–256 七档），
  同时覆盖快捷方式用的 `%APPDATA%\com.wy.kaoyan\kaoyan_english_app\icons\wengu-open.ico`。
- 设置页「应用图标」四格改成真实图形（`ui/widgets/face_icon.dart` 用 CustomPainter
  按同一套 100 网格画），不再用「温 / W」字母徽章。
- 已知：覆盖安装后桌面上指向旧 `MainActivity` 的条目会显示默认图标，
  需要重启桌面或删掉图标重新拖一个。

### 2026-12-13（v1.2.1：更新检查兜底）

- 手机端「检查更新」报「GitHub 访问受限」：GitHub 未登录 API 限额 60 次/小时/IP，
  手机流量与校园网常是共享出口 IP，很容易耗尽（本机实测同一时刻 API 403、网页 302 正常）。
- 修复：`UpdateService` 捕获 403/429 后自动改走网页跳转读取最新 tag，再用固定文件名拼
  APK 下载地址，不消耗 API 配额；失败时提示具体原因并可复制发布页地址。
- 网络类异常（SocketException / 超时 / TLS）改成中文提示。
- 正确率趋势图：点按提示改为「日期 + 正确率 一位小数」，折线图与柱状图提示框都限制在屏幕内，手机不再溢出。
- 版本升到 `1.2.1+5`，已发布 `v1.2.1`（Latest，两个 APK）。

### 2026-12-13

- 实现应用内更新（Android 全自动下载 + 安装，Windows 复制链接）。
- 更新源定为 GitHub Releases：`JayCurly/woogood`。
- 版本从 `1.0.0+1` 升到 `1.0.1+2`，已构建并验证签名与版本号。
- 初始化 git、添加 remote、完成首次提交；确认无密钥/个人数据入库。
- 补齐项目文档与文档索引。
- 移除误入库的个人错词文件，Gradle wrapper 改回公共镜像地址。
- 设置页重构成分类入口后，把「软件更新」接回「数据与关于」页。
- 已推送到 GitHub（`a0b99ab`），远端 `main` 就绪。
- 通过浏览器创建并发布 `v1.0.1` Release，两个 APK 已上传，标记为 Latest。
- 下一步：手机手动装一次 → 用 1.0.2 验证应用内更新。

### 2026-12-13（v1.1.0）

- 手机复习页：顶部进度条、隐藏信息栏、按钮去掉小字、横/竖排列切换、自定义选中图标栏、复制按钮、禁用系统浮窗。
- 收藏筛选改为单行横滑；去掉「共 N 条」；正确率保留一位小数；柱状图提示限制在屏幕内。
- 修复 Android 主题图标切换（补 `MATCH_DISABLED_COMPONENTS` 查询）。
- 修复云同步缺 `articles` 表的问题，Supabase 已补齐阅读三表及题型字段。
- 升级到 `1.1.0+3`，发布 `v1.1.0`（commit `6ebf0be`，Latest，含两个 APK）。

### 2026-12-13（v1.2.0）

- 新增学习目标：四级 / 六级 / 英语二 / 英语一，决定阅读篇幅、作文词数与提示词难度；设置 → AI 与云同步可改。
- 修复手机复习页进度文字显示成问号的问题，并顺手修掉一批被问号覆盖的中文文案（三档按钮、复制提示、收藏提示等）。
- 云同步内置默认服务器（`CloudConfig.defaultUrl` / `defaultKey`），同学不用手填地址和 key，注册自己的账号即可。
- 新增 4 屏新手引导（欢迎 / 先本地用 / 云同步 / 学习目标 + AI 仅电脑），可跳过，最后一步顺带选学习目标。
- 今日页新增「上手清单」4 项，可勾选完成，右上角可永久关闭。
- 设置 → 数据与关于 → 「重新查看新手引导」。
- 桌面图标不再跟随主题：设置 → 外观与导航 → 应用图标，四套预设手动选（Android 生效，Windows 固定）。
- 版本 `1.2.0+4` 已打包并发布 `v1.2.0`（Latest，两个 APK）。

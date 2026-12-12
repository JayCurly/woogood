# 项目状态

> 最后更新：2026-12-13
> 新会话开始先读这一页，结束把进展写回这里。

## 当前版本

- 源码版本：`1.0.1+2`（`app/pubspec.yaml`）
- 已构建发布包：`app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`（24.5 MB）
- 已构建发布包：`app/build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`（22.5 MB）
- 签名：发布密钥 `CN=Wengu, OU=Personal, O=Wengu, L=Beijing, ST=Beijing, C=CN`
- GitHub 仓库：<https://github.com/JayCurly/woogood>（已推送，`main` 跟踪 `origin/main`）
- Release：<https://github.com/JayCurly/woogood/releases/tag/v1.0.1>（Latest，含两个 APK）

## 已完成

- 错词导入（扇贝 CSV，按「日期 + 单词」去重）、手动添加、笔记。
- ECDICT 离线词库 + 扇贝释义（按词性分行、音标、发音）。
- FSRS 复习调度与每日计划（按时间/任务量）。
- 学习统计（14 天复习量、正确率、高频错词）。
- 阅读理解、完形填空、七选五；AI 生成文章与题目。
- 写作素材（话题、范文、好词好句），范文可隐藏自测。
- 收藏（单词/好词好句/文章/题目）与批注（高亮/下划线）。
- 云同步（Supabase，增量推送/拉取，离线可用）。
- 外观：主题、字体缩放、导航顺序、四种桌面图标。
- **应用内更新**：检查 GitHub 最新 Release → 按 ABI 下载 APK → 校验 → 调起系统安装器。
- 文档体系：`README.md`、`docs/*`、`CONTRIBUTING.md`、`SECURITY.md`、`AGENTS.md`。
- MIT `LICENSE` 已添加。
- 根 `.gitignore`：排除签名、发布产物和个人数据。
- 已推送到 GitHub，`main` 跟踪 `origin/main`。
- 已发布 `v1.0.1` Release，附带 arm64 / arm32 两个 APK。

## 待办（按优先级）

1. [ ] 手机手动安装一次 1.0.1（旧版没有更新代码，这步无法跳过）。
2. [ ] 用 `1.0.2+3` 发一版测试包，验证「设置 → 数据与关于 → 软件更新」能发现并安装更新。
3. [ ] 给仓库补 description 和 topics（考研英语 / Flutter / FSRS / 单词）。
4. [ ] 可选：加 GitHub Actions，打 tag 时自动构建并上传 APK。
5. [ ] 可选：Windows 端自动替换（下载 zip + 退出后脚本覆盖），目前只提供「复制下载链接」。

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

### 2026-12-13?v1.1.0?

- ??/????????????????? N ??
- ???????????????????????????????
- ????????????????????
- ?? Android ?????????????
- ?????? `articles` ???? Supabase ????????????
- ????????????????????????
- ???? `1.1.0+3`???? `v1.1.0`?commit `6fb462c`??Latest??? APK ???

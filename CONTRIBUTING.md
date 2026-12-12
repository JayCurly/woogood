# 贡献指南

这是个人自用的学习应用，但欢迎 Issue 和 Pull Request。维护者时间有限，不保证响应速度。

## 开始之前

- 小改动（文档、文案、明显的 bug）可以直接提 PR。
- 较大的功能或数据结构改动，请先开 Issue 说明动机和方案，避免做完才发现方向不一致。
- 不要提交与当前问题无关的格式化或重构。

## 开发环境

见 [`docs/development.md`](docs/development.md)。最短路径：

```powershell
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

## 提交前检查

- [ ] `flutter analyze` 无问题
- [ ] `flutter test` 全部通过
- [ ] 涉及数据库的改动，已更新迁移、`sync_tables.dart` 和 `docs/database.md`
- [ ] 涉及行为或流程的改动，已更新 `docs/status.md`（完成项、新问题、下一步）
- [ ] 没有提交任何密钥、个人数据或发布产物

## 代码约定

- 注释和界面文案用中文，标识符用英文。
- UI 从 `package:material_ui/material_ui.dart` 导入。
- 状态管理保持 `AppController` + `ChangeNotifier`，不擅自引入新的状态框架。
- SQL 放在 `lib/data/*_repository.dart`，页面不直接访问数据库。
- 新增逻辑尽量配测试；仓库层测试用内存数据库。

## 提交信息

格式：

```
<type>: <简短描述>
```

`type` 用 `feat` / `fix` / `docs` / `refactor` / `test` / `chore`。中文描述即可，例如：

```
feat: 支持应用内更新
fix: 修复切换账号后游标未清空
```

一个提交只做一件事。

## 密钥与个人数据

绝对不要提交：

- `keys-backup/`
- `app/android/key.properties`
- `app/android/keystore/`
- `dist/`
- `shanbay-sync/data/`
- 任何 `.env`、API Key、Supabase service role key

如果误提交了密钥，立刻在对应平台轮换，并按 [`SECURITY.md`](SECURITY.md) 的说明处理。

## 许可

项目采用 MIT 许可，见 [`LICENSE`](LICENSE)。提交 PR 即表示同意以 MIT 许可发布你的贡献。

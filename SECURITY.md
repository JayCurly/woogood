# 安全策略

## 支持范围

只维护最新 Release。旧版本不做安全更新，请先在 App 内升级到最新版。

## 上报问题

请使用 GitHub 的私密漏洞上报：

1. 打开 <https://github.com/JayCurly/woogood/security/advisories>
2. 选择 **Report a vulnerability**
3. 说明影响版本、复现步骤和可能的影响

不要在公开 Issue 里贴可利用细节、密钥或他人的数据。普通 bug 请走 Issues。

## 仓库里的密钥

以下内容被 `.gitignore` 排除，**永远不要提交**：

| 内容 | 位置 |
|---|---|
| Android 签名密钥与密码 | `keys-backup/`、`app/android/keystore/`、`app/android/key.properties` |
| 发布产物（可能含配置） | `dist/` |
| 个人学习数据 | `shanbay-sync/data/`、`shanbay-sync/logs/` |
| 运行期配置 | `shared_preferences` 里的 Supabase / AI 配置 |

Supabase 的 **publishable key** 设计上可以出现在客户端，数据安全依赖 RLS；
`service_role` key 绝对不能进客户端或仓库。

### 如果签名密钥泄露

这是最严重的情况。攻击者可以签出能覆盖安装到你手机上的包。

1. 立刻轮换密钥，停止用旧密钥发布。
2. 旧版本无法用新密钥覆盖安装，用户（包括你自己）必须卸载重装，本地数据会丢。
3. 在 Release 说明和仓库公告里说明。

所以 `keys-backup/` 要离线保存，不要放网盘公开链接。

### 如果 Supabase / AI Key 泄露

- Supabase publishable key：检查 RLS 是否覆盖所有表，必要时轮换。
- Supabase `service_role` key：立即在后台轮换，并审计数据。
- AI Key：在服务商后台吊销并重建，检查用量。

## 应用更新

- 更新源固定为 GitHub Releases（HTTPS）。
- APK 由发布密钥签名，Android 在安装时校验签名一致。
- 自建清单模式可选填 `sha256`，客户端下载后会校验。
- 更新不会绕过系统安装确认：Android 侧载应用无法静默安装。
- 目前没有证书固定（certificate pinning），依赖系统 TLS 信任链。

## 数据与隐私

- 默认本地存储，不上传。
- 云同步是可选的，用户自己的 Supabase 项目，行级安全按 `user_id` 隔离。
- AI 功能把用户选中的内容发到用户自己配置的 OpenAI 兼容接口；Key 只存本机。
- 没有埋点、遥测或崩溃上报。
- 卸载 App 会删除本地数据；云端数据需要在 Supabase 里自行清理。

## 不在范围内

- 已 root / 越狱设备上的本地攻击
- 用户自己泄露账号、Key 或签名文件
- 第三方 AI 服务商、Supabase 平台自身的安全问题
- 社会工程和物理接触设备

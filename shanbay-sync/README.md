# 扇贝错词每日快照

每天把「今天点过不认识的词」存到本地，为以后的考研英语 App 积累历史数据。

> 扇贝接口只能查「今天」，不能补查过去。所以这份数据**从今天开始每天积累**，缺的日子补不回来。

## 它做什么

- 调用扇贝官方 Skill 的只读命令，取当天的错词、当天不认识次数、累计次数（≥3 才有）。
- 存成每日快照，并生成一份能直接看的 `今日错词.md`。
- **同一天运行多次不会重复累加**，只取每个词当天次数的最大值。
- 不改动扇贝里的任何数据。

## 文件说明

| 路径 | 内容 |
|---|---|
| `sync_daily.py` | 主程序 |
| `sync.cmd` | 给计划任务用的启动脚本，也可双击运行 |
| `今日错词.md` | 每次运行后生成，按今日错误次数排序 |
| `data/2026-12-11.json` | 每天的原始快照 |
| `data/words.csv` | 汇总表，一行 = 一天里的一个词（Excel 可直接打开） |
| `data/word_totals.csv` | 按单词汇总：出现天数、自建累计次数、单日最高 |
| `logs/sync.log` | 每次运行的记录，出错也记在这里 |

## 手动运行

双击 `sync.cmd`，或在 PowerShell 里：

```powershell
python ".\sync_daily.py"
```

## 自动运行

已创建两个 Windows 计划任务：

| 任务名 | 时间 |
|---|---|
| `ShanbayWordSnapshot` | 每 2 小时一次（08:00 起） |
| `ShanbayWordSnapshotLate` | 每天 23:50 |

查看或手动触发：

```powershell
schtasks /Query /TN "ShanbayWordSnapshot" /FO LIST
schtasks /Run /TN "ShanbayWordSnapshotLate"
```

不需要时删除：

```powershell
schtasks /Delete /TN "ShanbayWordSnapshot" /F
schtasks /Delete /TN "ShanbayWordSnapshotLate" /F
```

两个任务都是「仅在使用电脑时运行」：关机或没登录时不会记录，这是接口本身的限制，不是程序问题。

## 关于 API Key

Key 由你本人在本地配置，保存在 `%USERPROFILE%\.config\shanbay\api_key`，本工具不读取、不复制、不上传它。Key 30 天有效，到期前到扇贝 Skill 页面续期即可，过期只能重建并重新配置。

## 数据会怎么用

做 App 时，把 `data/words.csv` 一次性导入，就能得到「从今天起」的错词历史：

- 每个词的每日错误次数 → 计算近期错误率、安排复习优先级
- `word_totals.csv` → 高频错词排行
- 结合 App 内的 FSRS 复习记录 → 真正个性化的复习计划

注意：扇贝只给「不认识」的点击次数，不给「认识/太简单」等评分，所以真正的记忆状态仍要靠 App 里的复习来建立。

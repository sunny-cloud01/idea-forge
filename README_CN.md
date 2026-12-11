<div align="center">

# noidea

**不知道做什么？直接说。马上给你 9 个这周末就能动手的点子。**

一个面向 AI 编程助手的零输入灵感技能。哪怕你只有一句模糊的话，甚至什么都没想好，它也能给出具体、可验证的项目创意；你选中的那个，会被拆解成一份 48 小时内就能验证的行动计划。

[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-3.0.0-333?style=flat-square)](CHANGELOG.md)
[![Agents](https://img.shields.io/badge/agents-13-6C4DFF?style=flat-square)](#支持的-agent)
[![Claude Code Skill](https://img.shields.io/badge/Claude%20Code-skill-D97757?style=flat-square&logo=anthropic&logoColor=white)](https://code.claude.com/docs/en/overview)
[![GitHub stars](https://img.shields.io/github/stars/sunny-cloud01/noidea?style=flat-square)](https://github.com/sunny-cloud01/noidea/stargazers)

[English](README.md) · **中文**

</div>

---

## 为什么是 noidea

让聊天机器人帮你想项目，通常会遇到两种情况：要么先填一堆问卷才给答案，要么给你一串"AI 驱动的 X"，听着热闹，却没人愿意付钱。

noidea 反过来做：

- **先给创意，再提问。** 它利用手头已有的信息（你的消息、当前仓库、你用的语言）推断你的情况，用一行话说明假设，然后直接给出创意。最多只问一个可选问题，而且放在创意之后。
- **不具体就淘汰。** 每个创意都必须说清楚：给谁用、在什么时刻痛、为什么现在做、前 10 个用户从哪来。达不到的，在你看到之前就被筛掉了。
- **证据诚实。** 有搜索工具时，创意会以真实讨论为依据，标注 `[Sourced: <链接>]`；其余一律标注 `[Inferred]`（推断）。不编造链接、引文或数据。
- **为验证而生。** 每次深度拆解都以一个 48 小时实验收尾，附带成功指标和放弃标准。

## 快速开始

```bash
# 安装到 Claude Code：在 git 仓库内装到当前项目，否则装到全局
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash
```

然后在你的 Agent 里输入：

```
/noidea
```

或者直接说 *"给我灵感"*、*"不知道做什么好"*。这就是它需要的全部输入。

要装到其他 Agent？请看 [安装](#安装)。

## 工作原理

```
 ┌──────────────┐    ┌────────────────────┐    ┌────────────┐    ┌─────────────────┐
 │  Zero-input  │ →  │      Round 1       │ →  │  You react │ →  │    Deep dive    │
 │    start     │    │ 9 ideas · 3 tiers  │    │ (one word) │    │ 1-page card +   │
 │ infer & say  │    │ Safe/Stretch/Wild  │    │            │    │ 48h experiment  │
 └──────────────┘    └────────────────────┘    └────────────┘    └─────────────────┘
   零输入启动             第一轮：9 个创意           你来回应            深度拆解
```

1. **零输入启动。** noidea 最多读取 2-3 处轻量信息来推断你的情况，并告诉你它的假设，例如：*"假设（依据你的消息和 README.md：TypeScript、GitHub Actions）：独立开发者，周末到 2 周，目标是学习加少量收入。"* 一句话就能纠正，不纠正也没关系。
2. **第一轮。** 它从多个创意视角（痛点挖掘、"为什么是现在"的时机变化、拆分与重组、人工转自动化、冷门垂直行业等）生成 20 个以上的候选，经过具体性检验后，挑出最好的 9 个，分三档展示：

   | 档位 | 特点 |
   | --- | --- |
   | **稳妥** | 成熟品类，能快速上线 |
   | **进阶** | 需求明确，有一定新意或实现难度 |
   | **狂野** | 反共识或早期押注，波动更大 |

   最后给出 **为你推荐的 Top 3** 及理由。
3. **你来回应。** 不用填表，回一个数字或一个短指令即可（见 [指令](#指令)）。
4. **深度拆解。** 你选中的创意会变成一页纸的卡片。同时对比两个及以上时，还会附上评分表，并按不同目标（周末项目、长期产品、最快变现、学习成长）各推荐一个。

**两种模式，自动判断：**

| 模式 | 触发条件 | 行为 |
| --- | --- | --- |
| **聚焦** | 你说了领域（"远程办公工具"、"独居饮食"） | 9 个创意都在该领域内 |
| **探索** | 你没给方向（"给我灵感"） | 创意分布在 4 个以上领域 |

## 示例

**第一轮**（节选）：

```
假设（依据你的消息和 README.md：TypeScript、GitHub Actions）：独立开发者，周末到 2 周，
目标是学习加少量收入。想改请直接说。

稳妥
[1] 催款喵 — 自由职业者手动催款很尴尬；命令行工具读取 CSV，自动生成并定时发送
    礼貌的催款提醒 [财务][CLI][周末能做] [Inferred]
    适合自由设计师，发票逾期第 7 天的那一刻。
    为什么是现在：越来越多自由职业者不用完整财务套件。前 10 个：两个自由职业者社区。

进阶
[4] PRReadme — 评审者看不完超大 PR；GitHub Action 自动评论"改了什么、为什么改"
    [开发工具][插件][1-2 周] [Sourced: <HN 帖子链接>]
    适合小团队，PR 超过 400 行变更时。
    为什么是现在：AI 辅助编码让 PR 规模持续上升。前 10 个：使用 GitHub Action 的 TypeScript 团队。

狂野
[7] 保鲜官 — 家庭食物浪费是因为保质期只印在包装上；拍小票的机器人帮你追踪
    [日常生活][Bot][1 个月] [Inferred]
    适合独居租客，买完菜回家之后。
    为什么是现在：普通手机的小票 OCR 已足够可靠。前 10 个：本地租房和零浪费社群。

为你推荐 Top 3：#1（本周末能上线）、#4（贴合你的仓库）、#7（故事最好）

回复数字、"more like #4"、"换个方向"、"surprise me" 或 "combine #1 #4"。
```

**深度拆解**（你回复 `1`，节选）：

```
## [1] 催款喵
定位：      把一份未付款发票 CSV 变成定时、礼貌的催款提醒的命令行工具，
            给不想用整套财务软件的自由职业者。
用户与场景：一位有 6 个客户的自由设计师。第 23 号发票已逾期 7 天，
            第三次写"想跟进一下……"实在开不了口。
核心功能：  CSV 导入 · 按语气生成提醒 · 发送计划（第 3 / 7 / 14 天）
MVP：       Node CLI + SMTP，约 2 天（估算）
48 小时验证：在两个自由职业者社区发布原型截图。
            成功：10 条回复想要试用。放弃：48 小时内少于 3 条。
主要风险：  记账软件已经能发提醒；切入点是"不用再装一个新工具"。
```

完整卡片还包括与具体竞品的差异、变现方式和前 10 个用户的获取计划。

## 指令

| 回复 | 效果 |
| --- | --- |
| 数字，如 `3` | 深度拆解这个创意 |
| `more like #n` / `less like #n` | 往某个创意靠近或远离 |
| `换个方向` / `different direction` | 换个方向重新来一轮，不重复提问 |
| `surprise me` | 来点意想不到的 |
| `combine #a #b` | 把两个创意合并成一个 |
| `more` | 再来 9 个，不重复 |
| `you pick` / `你来选` | 深度拆解 Top 3 |

## 安装

### 支持的 Agent

| Agent | 参数 | 项目内路径 |
| --- | --- | --- |
| **Claude Code** | `claude` | `.claude/skills/noidea/SKILL.md` + `references/` |
| **Cursor** | `cursor` | `.cursor/rules/noidea.mdc` |
| **Windsurf** | `windsurf` | `.windsurf/rules/noidea.md` |
| **GitHub Copilot** | `copilot` | `.github/copilot-instructions.md`（标记段落） |
| **Cline** | `cline` | `.clinerules/noidea.md` |
| **Hermes Agent** | `hermes` | `.hermes/skills/noidea/SKILL.md` + `references/` |
| **OpenCode** | `opencode` | `.opencode/skills/noidea/SKILL.md` + `references/` |
| **Reasonix** | `reasonix` | `.reasonix/skills/noidea.md` |
| **Aider** | `aider` | `.aider.conf.md` |
| **OpenAI Codex** | `codex` | `AGENTS.md`（加 `-g` 时为 `~/.codex/AGENTS.md`） |
| **Gemini CLI** | `gemini` | `GEMINI.md`（加 `-g` 时为 `~/.gemini/GEMINI.md`） |
| **Roo Code** | `roo` | `.roo/rules/noidea.md` |
| **AGENTS.md** | `agents` | `AGENTS.md`（标记段落） |

运行 `./install.sh --list` 可同时查看全局路径。

### 远程安装

```bash
# Claude Code（默认）
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash

# 其他 Agent，例如全局安装到 Cursor
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -t cursor -g

# 固定版本（tag 或 commit）
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | NOIDEA_REF=<commit-sha> bash
```

### 从仓库安装

```bash
git clone https://github.com/sunny-cloud01/noidea.git && cd noidea
./install.sh                 # Claude Code
./install.sh -t cursor       # 指定 Agent
./install.sh -a              # 当前项目中的所有 Agent
```

### 参数

| 参数 | 说明 |
| --- | --- |
| `-t, --target <name>` | 安装到哪个 Agent（默认 `claude`） |
| `-l, --local` / `-g, --global` | 装到当前目录或用户主目录。默认：在 git 仓库内装到 Git 项目根目录，否则装到全局 |
| `-a, --all` | 全部 13 个 Agent。在 git 仓库外需要加 `-l` 或 `-g` |
| `-f, --force` | 覆盖或更新时不再询问 |
| `-u, --uninstall` | 卸载（配合 `-t` 或 `-a`） |
| `--list` | 列出 Agent 和路径 |

### 升级与卸载

```bash
# 升级：加 -f 重新运行（不加的话，覆盖前会询问）
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -f

./install.sh -u              # 从 Claude Code 卸载
./install.sh -u -t cursor    # 从 Cursor 卸载
./install.sh -u -a           # 从本项目的所有 Agent 卸载
```

<details>
<summary><b>安装脚本会改动哪些文件</b></summary>

- **技能目录型 Agent**（Claude Code、Hermes、OpenCode）：写入 `SKILL.md` 和 `references/`，Agent 只在需要时读取参考文件。
- **单文件型 Agent**：写入一个文件，参考内容按标题内嵌其中。
- **共享文件**（`copilot-instructions.md`、`AGENTS.md`、`GEMINI.md`）里通常有你自己的指令。noidea 只写入 `<!-- noidea:start -->` 与 `<!-- noidea:end -->` 之间的内容。重复安装只更新这一段；卸载只删除这一段，文件中没有其他内容时才删除文件。
- **远程安装要么全装，要么不装。** 先下载 `SKILL.md` 和全部参考文件，任一下载失败就什么都不装，并以非零退出码结束。

</details>

<details>
<summary><b>从 Idea Forge 升级</b></summary>

v3.0.0 之前，noidea 叫 **Idea Forge**（`idea-forge`）。重新运行安装脚本即可自动迁移：Copilot / AGENTS.md 中的段落改用新标记，旧的 `idea-forge` 技能文件会被删除（不加 `-f` 时会先询问）。命令改为 `/noidea`。`IDEA_FORGE_REF` 仍可作为 `NOIDEA_REF` 的别名使用。

</details>

## 设计理念

参考了 Anthropic 的 [skill-creator](https://github.com/anthropics/skills/tree/main/skills/skill-creator) 和 [obra/superpowers](https://github.com/obra/superpowers) 等开源技能：

- **渐进式披露。** `SKILL.md` 保持精简。创意视角、搜索模板、评分规则和领域种子放在 `references/`，只在用到时加载。
- **描述即触发。** 技能描述里列出大量中英文说法，模糊的请求也能触发。
- **回应比描述容易。** 从 9 个具体选项里挑，比从零说清楚自己想要什么轻松得多。
- **创意是假设。** 每份计划都以一个低成本测试和一个止损点收尾。

## 常见问题

**需要联网吗？**
不需要。有搜索工具时，创意可以基于真实讨论标注 `[Sourced]`；没有时，noidea 会说明一次，并全部标注 `[Inferred]`。

**会读我的代码吗？**
只会轻量读取：你的消息和语言，再加上至多一个仓库文件：README、包清单，或你明确点名的指令文件。不会扫描代码库、读取提交历史，也不会读取全局或会话记忆；"假设"那一行会列出它实际使用的每个文件。

**用什么语言回答？**
跟随你。中文提问中文回答，英文提问英文回答。

**它会直接开始写代码吗？**
不会。深度拆解之后，它会提议搭建 MVP 骨架、起草落地页文案或继续打磨创意，等你决定。

## 项目结构

```
noidea/
├── SKILL.md            # 技能本体：流程、输出格式、规则
├── references/         # 按需加载
│   ├── lenses.md       # 创意视角与具体性检验
│   ├── research.md     # 搜索模板与证据标签
│   ├── deep-dive.md    # 深度拆解卡片与 48 小时验证
│   ├── scoring.md      # 评分矩阵与推荐
│   └── domains.md      # 探索模式的领域种子
├── install.sh          # 支持 13 种 Agent 的安装脚本
└── README.md · README_CN.md · CHANGELOG.md · CONTRIBUTING.md
```

## 参与贡献

欢迎贡献，尤其是：

- 在 `references/domains.md` 中补充领域种子
- 改进创意视角或评分规则
- 分享你基于 noidea 创意做出的项目（哪些有效，哪些没用）
- 支持更多 Agent

开发流程和安装脚本的测试方法见 [CONTRIBUTING.md](CONTRIBUTING.md)，版本记录见 [CHANGELOG.md](CHANGELOG.md)。

## 许可证

[MIT](LICENSE)

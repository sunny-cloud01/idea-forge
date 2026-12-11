# noidea

<p align="center">
  <a href="README.md">English</a> | <a href="README_CN.md">中文</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude%20Code-Skill-6C4DFF?style=flat-square&logo=anthropic" alt="Claude Code Skill">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="License: MIT">
  <img src="https://img.shields.io/badge/version-3.0.0-333?style=flat-square" alt="Version 3.0.0">
</p>

一个用于 [Claude Code](https://claude.ai/code) 的技能（也可安装到 Cursor、Copilot、Windsurf 等 10 多种 Agent），把"我没有任何想法"变成一份简短、具体、可执行的项目创意清单。你不需要填问卷：它会自行推断你的画像，先给出创意，最多在之后问一个可选问题。

> 本项目原名 **Idea Forge**（`idea-forge`）。从 v3.0.0 起命令改为 `/noidea`。重新运行安装脚本会把旧安装迁移到新名字：迁移 Copilot / AGENTS.md 中的内容段，并删除旧的 `idea-forge` 技能文件（不加 `-f` 时会先询问）。`IDEA_FORGE_REF` 仍可作为 `NOIDEA_REF` 的别名使用。

## 功能特性

1. **零输入启动**：从你的消息、仓库和语言中推断技能与兴趣，用一行话说明假设，绝不被提问卡住
2. **第一轮分三档**：9 个精选创意，分为稳妥、进阶、狂野三档，外加"为你推荐的 Top 3"
3. **反应而非回答**：用简短指令调整方向，不必描述你想要什么
4. **证据标签**：每个创意标注 `[Sourced: <url>]`（附上支撑它的真实链接）或 `[Inferred]`（推断）
5. **深度拆解卡片**：每个选中的创意一页纸，以 48 小时验证实验收尾
6. **排序**：对比 2 个及以上创意时给出 1-5 分评分表和场景化推荐

## 工作流程

```
零输入启动 → 第一轮（9 个创意，3 档）→ 你的反应 → 深度拆解卡片 → 下一步
```

1. 随便说点什么，哪怕只是"给我灵感"。技能会推断画像，并用一行话说明假设。
2. **第一轮**展示 9 个创意：**稳妥**（3 个，成熟品类、能快速上线）、**进阶**（3 个，有一定新意）、**狂野**（3 个，反共识或早期押注）。每个创意都要通过具体性检验（有明确的用户、触发时刻，拒绝泛泛的"AI 驱动的 X"）。
3. 用指令回应：

| 指令                      | 效果                           |
| ------------------------- | ------------------------------ |
| 数字（如 `3`）            | 深度拆解该创意                 |
| `more like #n`            | 给出更接近 #n 的创意           |
| `less like #n`            | 远离 #n                        |
| `different direction`     | 换个方向重新生成第一轮         |
| `surprise me`             | 来点意外的                     |
| `combine #a #b`           | 合并两个创意                   |
| `more`                    | 再来 9 个创意，不重复           |
| `you pick`                | 深度拆解 Top 3                 |

4. **深度拆解卡片**包含：定位、用户与场景、3 个核心功能、与具名竞品的差异化、变现、MVP 范围、**48 小时验证实验**（成功指标加放弃标准）、前 10 个用户的获取方式、主要风险。
5. 选择 2 个及以上创意时，还会得到评分表和推荐（周末项目、长期项目、最快变现、学习价值）。

## 模式

| 模式         | 触发方式                                       | 行为                   |
| ------------ | ---------------------------------------------- | ---------------------- |
| **聚焦模式** | 用户指定领域（如"远程办公工具"、"独居饮食"）   | 所有创意都在该领域内   |
| **探索模式** | 用户没有明确方向（"给我灵感"、"不知道做什么"） | 创意分布在 4 个以上领域|

## 安装

### 一键安装

```bash
# 安装到 Claude Code（默认）
./install.sh

# 安装到指定 Agent
./install.sh -t cursor
./install.sh -t windsurf
./install.sh -t copilot
./install.sh -t cline

# 全局安装（所有项目可用）
./install.sh -t claude -g

# 安装到当前项目的所有 Agent
./install.sh -a
```

### 支持的 Agent

| Agent              | 标识       | 安装路径                               |
| ------------------ | ---------- | -------------------------------------- |
| **Claude Code**    | `claude`   | `.claude/skills/noidea/SKILL.md` + `references/` |
| **Cursor**         | `cursor`   | `.cursor/rules/noidea.mdc`         |
| **Windsurf**       | `windsurf` | `.windsurf/rules/noidea.md`        |
| **GitHub Copilot** | `copilot`  | `.github/copilot-instructions.md`      |
| **Cline**          | `cline`    | `.clinerules/noidea.md`            |
| **Hermes Agent**   | `hermes`   | `.hermes/skills/noidea/SKILL.md` + `references/` |
| **OpenCode**       | `opencode` | `.opencode/skills/noidea/SKILL.md` + `references/` |
| **Reasonix**       | `reasonix` | `.reasonix/skills/noidea.md`       |
| **Aider**          | `aider`    | `.aider.conf.md`                       |
| **OpenAI Codex**   | `codex`    | `.codex/rules/noidea.md`           |
| **Gemini CLI**     | `gemini`   | `.gemini/rules/noidea.md`          |
| **Roo Code**       | `roo`      | `.roo/rules/noidea.md`             |
| **AGENTS.md**      | `agents`   | `AGENTS.md`（通用多工具格式）          |

运行 `./install.sh --list` 查看所有支持的 Agent 及其路径。

**references 的安装方式。** `SKILL.md` 只在需要时才读取 `references/` 中的细节文件（渐进式披露）。

- 技能目录型 Agent（Claude Code、Hermes、OpenCode）：把 `references/*.md` 复制到 `SKILL.md` 旁边。
- 单文件型 Agent（Cursor、Windsurf、Copilot、Cline、Aider、Codex、Gemini、Roo、Reasonix、AGENTS.md）：把参考文件按标题追加到同一个文件中。
- 远程安装会下载 `SKILL.md` 和每个参考文件，任一文件下载失败则安装失败（退出码非零）。可用 `NOIDEA_REF=<tag 或 commit>` 固定版本（默认 `main`）。
- Copilot 和 AGENTS.md 文件里也有你自己的指令。noidea 只写入 `<!-- noidea:start -->` 与 `<!-- noidea:end -->` 两个标记之间的内容；重复安装只更新这一段，文件其余内容不动。
- 卸载（`-u`）会为技能目录型 Agent 删除 `SKILL.md`、`references/` 和技能目录。对 Copilot 和 AGENTS.md 只删除标记之间的内容，文件里没有其他内容时才删除文件。`-u -a` 会从所有 Agent 中移除。

### 远程安装（通过 curl）

```bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -t cursor -g
```

远程安装会先下载 `SKILL.md` 和全部 `references/` 文件，任一失败就以非零退出码中止。可用 `NOIDEA_REF=<tag 或 commit>` 固定版本（默认 `main`），例如 `curl -fsSL … | NOIDEA_REF=<commit-sha> bash`。

升级已有安装时加上 `-f`。不加的话，安装脚本会在覆盖前询问（从终端读取你的回答），没有终端时则跳过该文件：

```bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -f
```

### 卸载

```bash
./install.sh -u                  # 从 Claude Code 移除（默认）
./install.sh -u -t cursor        # 从 Cursor 移除
./install.sh -u -t claude -g     # 移除全局安装
./install.sh -u -a               # 从本项目的所有 Agent 中移除
```

## 使用方法

通过以下方式触发：

```
/noidea
```

或者直接说：

- "帮我头脑风暴一些项目想法"
- "不知道做什么好"
- "给我灵感"
- "找找医疗 AI 方向的机会"
- "what should I build?"
- "痛点分析：远程办公"

无需提供任何细节。技能会根据你的输入自动判断使用聚焦模式还是探索模式。

## 输出示例

```
假设（依据你的仓库：TypeScript、GitHub Actions）：独立开发者，周末到 2 周，目标是学习加少量收入。想改请直接说。

稳妥
[1] 催款喵 — 自由职业者手动催款很尴尬；命令行工具读取 CSV，自动生成并定时发送
    礼貌的催款提醒 [财务][CLI][周末能做] [Inferred]
    适合自由设计师，发票逾期第 7 天的那一刻。

进阶
[4] PRReadme — 评审者看不完超大 PR；GitHub Action 自动评论"改了什么、为什么改"
    [开发工具][插件][1-2 周] [Sourced: <HN 帖子链接>]
    适合小团队，PR 超过 400 行变更时。

狂野
[7] 保鲜官 — 家庭食物浪费是因为保质期只印在包装上；拍小票的机器人帮你追踪
    [日常生活][Bot][1 个月] [Inferred]
    适合独居租客，买完菜回家之后。

为你推荐 Top 3：#1（本周末能上线）、#4（贴合你的仓库）、#7（故事最好）

回复数字、"more like #4"、"换个方向"、"surprise me" 或 "combine #1 #4"。
```

深度拆解卡片会以验证实验收尾，例如："在两个自由职业者社群发布原型图。成功：10 条回复询问如何获取。放弃：48 小时内少于 3 条。"

## 设计原则

借鉴了 Anthropic skill-creator、obra/superpowers 等开源技能的经验：

- **渐进式披露**：`SKILL.md` 保持精简；思考透镜、调研、评分和领域种子放在 `references/`，按需加载。
- **精简的 SKILL.md 与"强势"的描述**：description 就是触发器，因此列出大量中英文说法。
- **先产出，再提问**：很多头脑风暴类技能先问一堆问题。noidea 反过来，创意之后最多问一个可选问题。
- **具体性检验**：没有明确用户和触发时刻的创意会被剔除，避免泛泛的"AI 驱动的 X"。
- **诚实的证据**：`[Sourced: <url>]` 或 `[Inferred]` 标签，不编造链接和数据。
- **简短的精选轮次**：3 档 9 个创意，两分钟读完；做出反应比描述需求更容易。

## 仓库结构

```
noidea/
├── SKILL.md          # 核心技能：流程、输出格式、约束
├── references/       # 按需加载
│   ├── lenses.md     # 创意透镜与具体性检验
│   ├── research.md   # 搜索查询与证据标签
│   ├── deep-dive.md  # 深度拆解卡片与 48 小时验证
│   ├── scoring.md    # 评分矩阵与推荐
│   └── domains.md    # 探索模式的领域种子
├── install.sh        # 多 Agent 安装器（复制或内联 references/）
├── README.md / README_CN.md
├── CONTRIBUTING.md
├── CHANGELOG.md
└── CLAUDE.md
```

## 参与贡献

欢迎贡献！详见 [CONTRIBUTING.md](CONTRIBUTING.md)。

贡献方式：

- 在 `references/domains.md` 中补充领域种子
- 优化透镜与评分体系
- 分享基于 noidea 建议构建的真实项目案例
- 翻译到更多语言

## 许可证

MIT © 2026 — 详见 [LICENSE](LICENSE)。

## 致谢

为 [Claude Code](https://claude.ai/code) 构建 — AI 驱动的软件工程命令行工具。

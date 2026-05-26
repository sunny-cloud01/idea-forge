# Idea Forge

<p align="center">
  <a href="README.md">English</a> | <a href="README_CN.md">中文</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude%20Code-Skill-6C4DFF?style=flat-square&logo=anthropic" alt="Claude Code Skill">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="License: MIT">
  <img src="https://img.shields.io/badge/version-1.0.0-333?style=flat-square" alt="Version 1.0.0">
</p>

一个用于 [Claude Code](https://claude.ai/code) 的结构化机会发现与创意生成技能。通过两阶段流程将痛点转化为可执行的项目方案：广泛发现 → 深度验证。

## 模式

| 模式         | 触发方式                                       | 输出               |
| ------------ | ---------------------------------------------- | ------------------ |
| **聚焦模式** | 用户指定领域（如"远程办公工具"、"独居饮食"）   | 15–20 个深度创意   |
| **探索模式** | 用户没有明确方向（"给我灵感"、"不知道做什么"） | 30–40 个跨领域创意 |

## 功能特性

1. **上下文收集** — 在生成任何内容前，先了解你的技能、时间预算和目标
2. **网络增强发现** — 扫描目标领域的最新趋势和痛点
3. **结构化创意卡片** — 每个创意标注领域、产品形态和预估开发时间
4. **深度拆解** — 完整的技术栈、变现分析、竞品分析、MVP 定义
5. **优先级排序** — 矩阵打分 + 场景化推荐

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
| **Claude Code**    | `claude`   | `.claude/skills/idea-forge/SKILL.md`   |
| **Cursor**         | `cursor`   | `.cursor/rules/idea-forge.mdc`         |
| **Windsurf**       | `windsurf` | `.windsurf/rules/idea-forge.md`        |
| **GitHub Copilot** | `copilot`  | `.github/copilot-instructions.md`      |
| **Cline**          | `cline`    | `.clinerules/idea-forge.md`            |
| **Hermes Agent**   | `hermes`   | `.hermes/skills/idea-forge/SKILL.md`   |
| **OpenCode**       | `opencode` | `.opencode/skills/idea-forge/SKILL.md` |
| **Reasonix**       | `reasonix` | `.reasonix/skills/idea-forge.md`       |
| **Aider**          | `aider`    | `.aider.conf.md`                       |
| **OpenAI Codex**   | `codex`    | `.codex/rules/idea-forge.md`           |
| **Gemini CLI**     | `gemini`   | `.gemini/rules/idea-forge.md`          |
| **Roo Code**       | `roo`      | `.roo/rules/idea-forge.md`             |
| **AGENTS.md**      | `agents`   | `AGENTS.md`（通用多工具格式）          |

运行 `./install.sh --list` 查看所有支持的 Agent 及其路径。

### 远程安装（通过 curl）

```bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/idea-forge/main/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/idea-forge/main/install.sh | bash -s -- -t cursor -g
```

### 卸载

```bash
./install.sh -u                  # 从 Claude Code 移除（默认）
./install.sh -u -t cursor        # 从 Cursor 移除
./install.sh -u -t claude -g     # 移除全局安装
```

## 使用方法

在 Claude Code 中通过以下方式触发：

```
/idea-forge
```

或者直接说：

- "帮我头脑风暴一些项目想法"
- "帮我找一些创业 idea"
- "找找医疗 AI 方向的机会"
- "最近有什么值得做的产品方向？"
- "痛点分析：远程办公"

技能会根据你的输入自动判断使用聚焦模式还是探索模式。

## 工作流程

```
上下文收集 → 创意列表 → 你选择感兴趣的 → 深度拆解 + 排序
```

1. 回答 3 个快速问题（你的能力、时间预算、目标）
2. 浏览生成的创意列表，选择几个感兴趣的
3. 获取每个选中创意的完整深度拆解
4. 收到优先级评估矩阵 + 场景化推荐

## 输出示例

```
[5] MealMate — 面向独居者的 AI 餐食规划，
     减少食物浪费和选择疲劳 [饮食][App][周末能做]
```

每个深度拆解包含：

- 项目名称与定位
- 核心功能与实现路径
- 真实痛点场景
- 变现模式与商业价值
- 竞品与差异化
- MVP 定义与成功指标

## 参与贡献

欢迎贡献！详见 [CONTRIBUTING.md](CONTRIBUTING.md)。

贡献方式：

- 新增领域模板
- 优化评分体系
- 分享基于 Idea Forge 建议构建的真实项目案例
- 翻译到更多语言

## 许可证

MIT © 2026 — 详见 [LICENSE](LICENSE)。

## 致谢

为 [Claude Code](https://claude.ai/code) 构建 — AI 驱动的软件工程命令行工具。

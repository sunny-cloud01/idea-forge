#!/usr/bin/env bash
set -euo pipefail

# Idea Forge — One-click installer for AI coding agents
# Usage: curl -fsSL <raw-url> | bash
#        curl -fsSL <raw-url> | bash -s -- --target claude

VERSION="1.0.0"
SKILL_NAME="idea-forge"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="${SCRIPT_DIR}/SKILL.md"

# ── Colors ──────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

# ── Banner ──────────────────────────────────────────────
show_banner() {
  echo ""
  echo -e "${CYAN}"
  cat << 'BANNER'
  ___     _              _____
 |_ _| __| | ___  __ _  |  ___|__  _ __ __ _  ___
  | | / _` |/ _ \/ _` | | |_ / _ \| '__/ _` |/ _ \
  | || (_| |  __/ (_| | |  _| (_) | | | (_| |  __/
 |___|\__,_|\___|\__,_| |_|  \___/|_|  \__, |\___|
                                        |___/
BANNER
  echo -e "${NC}"
  echo -e "  ${BOLD}v${VERSION}${NC} — Structured opportunity discovery & idea generation"
  echo ""
}

# ── Agent definitions ──────────────────────────────────
# Format: name|global_path_template|project_path_template|format_type
# format_type: claude-skill | mdc | plain | copilot
AGENTS=(
  "claude|Claude Code|${HOME}/.claude/skills/${SKILL_NAME}/SKILL.md|.claude/skills/${SKILL_NAME}/SKILL.md|claude-skill"
  "cursor|Cursor AI|${HOME}/.cursor/rules/${SKILL_NAME}.mdc|.cursor/rules/${SKILL_NAME}.mdc|mdc"
  "windsurf|Windsurf|${HOME}/.windsurf/rules/${SKILL_NAME}.md|.windsurf/rules/${SKILL_NAME}.md|plain"
  "copilot|GitHub Copilot|${HOME}/.github/copilot-instructions.md|.github/copilot-instructions.md|copilot"
  "cline|Cline|${HOME}/.clinerules/${SKILL_NAME}.md|.clinerules/${SKILL_NAME}.md|plain"
  "hermes|Hermes Agent|${HOME}/.hermes/skills/${SKILL_NAME}/SKILL.md|.hermes/skills/${SKILL_NAME}/SKILL.md|claude-skill"
  "opencode|OpenCode|${HOME}/.config/opencode/skills/${SKILL_NAME}/SKILL.md|.opencode/skills/${SKILL_NAME}/SKILL.md|claude-skill"
  "reasonix|Reasonix|${HOME}/.reasonix/skills/${SKILL_NAME}.md|.reasonix/skills/${SKILL_NAME}.md|plain"
  "agents|AGENTS.md (generic)|${HOME}/AGENTS.md|AGENTS.md|agents"
  "aider|Aider AI|${HOME}/.aider.conf.md|.aider.conf.md|plain"
  "codex|OpenAI Codex|${HOME}/.codex/rules/${SKILL_NAME}.md|.codex/rules/${SKILL_NAME}.md|plain"
  "gemini|Gemini CLI|${HOME}/.gemini/rules/${SKILL_NAME}.md|.gemini/rules/${SKILL_NAME}.md|plain"
  "roo|Roo Code|${HOME}/.roo/rules/${SKILL_NAME}.md|.roo/rules/${SKILL_NAME}.md|plain"
)

# ── Help ───────────────────────────────────────────────
show_help() {
  echo ""
  echo -e "${BOLD}Idea Forge v${VERSION} — Installer${NC}"
  echo "─────────────────────────────────────────────"
  echo ""
  echo -e "${BOLD}Usage:${NC}"
  echo "  ./install.sh [OPTIONS]"
  echo "  curl -fsSL <url> | bash -s -- [OPTIONS]"
  echo ""
  echo -e "${BOLD}Options:${NC}"
  echo "  ${CYAN}-t, --target <name>${NC}   Install to a specific agent (default: claude)"
  echo "  ${CYAN}-g, --global${NC}          Force global install (user home)"
  echo "  ${CYAN}-l, --local${NC}           Force local install (current directory)"
  echo "  ${CYAN}-a, --all${NC}             Install to all detected agents in current project"
  echo "  ${CYAN}-u, --uninstall${NC}       Remove skill from target agent"
  echo "  ${CYAN}--list${NC}                List supported agents and paths"
  echo "  ${CYAN}--version${NC}             Show version"
  echo "  ${CYAN}-f, --force${NC}           Overwrite existing files without prompt"
  echo "  ${CYAN}-h, --help${NC}            Show this help"
  echo ""
  echo -e "${BOLD}Examples:${NC}"
  echo "  ./install.sh                       # Install to Claude Code (local project)"
  echo "  ./install.sh -t cursor             # Install to Cursor"
  echo "  ./install.sh -t claude -g          # Install Claude Code globally"
  echo "  ./install.sh -a                    # Install to all agents in this project"
  echo "  ./install.sh -t copilot -l -f     # Force local install to Copilot"
  echo "  ./install.sh -u -t cursor          # Uninstall from Cursor"
  echo ""
}

# ── List agents ─────────────────────────────────────────
list_agents() {
  echo ""
  echo -e "${BOLD}Supported AI Coding Agents:${NC}"
  echo "─────────────────────────────────────────────"
  echo ""
  for agent_def in "${AGENTS[@]}"; do
    IFS='|' read -r key name global_path local_path format <<< "$agent_def"
    printf "  ${CYAN}%-10s${NC} %-22s global: %s\n" "$key" "$name" "$global_path"
    printf "  %-10s %-22s  local: %s\n" "" "" "$local_path"
    echo ""
  done
}

# ── Find an agent definition ────────────────────────────
find_agent() {
  local target="$1"
  for agent_def in "${AGENTS[@]}"; do
    IFS='|' read -r key name global_path local_path format <<< "$agent_def"
    if [ "$key" = "$target" ]; then
      echo "$agent_def"
      return 0
    fi
  done
  echo ""
  return 1
}

# ── Check if running from piped curl ───────────────────
is_piped() {
  [ ! -t 0 ] || [ "${SCRIPT_DIR}" = "/dev/fd" ] || [ ! -f "$SKILL_SRC" ]
}

# ── Download SKILL.md for remote install ───────────────
REMOTE_URL="https://raw.githubusercontent.com/sunny-cloud01/idea-forge/main/SKILL.md"

ensure_skill_src() {
  if [ -f "$SKILL_SRC" ]; then
    return 0
  fi
  # Try to download from remote
  local tmp
  tmp="$(mktemp)"
  if command -v curl >/dev/null 2>&1; then
    if curl -fsSL "$REMOTE_URL" -o "$tmp" 2>/dev/null; then
      SKILL_SRC="$tmp"
      return 0
    fi
  elif command -v wget >/dev/null 2>&1; then
    if wget -qO "$tmp" "$REMOTE_URL" 2>/dev/null; then
      SKILL_SRC="$tmp"
      return 0
    fi
  fi
  rm -f "$tmp"
  return 1
}

# ── Format content for agent ────────────────────────────
format_content() {
  local format="$1"
  local content
  content="$(cat "$SKILL_SRC")"

  case "$format" in
    claude-skill)
      echo "$content"
      ;;
    mdc)
      # Cursor .mdc format with YAML frontmatter
      cat <<MDCOUT
---
description: "Structured opportunity discovery and idea generation. Turn pain points into actionable project ideas."
globs: []
alwaysApply: false
---
$(cat "$SKILL_SRC")
MDCOUT
      ;;
    copilot)
      # Copilot instructions — prepend a context note
      cat <<COPILOTOUT
<!-- Idea Forge: Structured opportunity discovery and idea generation -->
<!-- Trigger: "brainstorm", "找idea", "头脑风暴", "find opportunities", "痛点分析" -->

$(cat "$SKILL_SRC")
COPILOTOUT
      ;;
    agents)
      # AGENTS.md format — add a header
      cat <<AGENTSOUT
# Idea Forge

$(cat "$SKILL_SRC")
AGENTSOUT
      ;;
    plain)
      echo "$content"
      ;;
    *)
      echo "$content"
      ;;
  esac
}

# ── Determine target path ───────────────────────────────
determine_path() {
  local global_path="$1"
  local local_path="$2"

  if [ "$GLOBAL" = true ]; then
    echo "$global_path"
  elif [ "$LOCAL" = true ]; then
    echo "$local_path"
  else
    # Default: if in a git repo, install locally; otherwise global
    if git rev-parse --git-dir >/dev/null 2>&1; then
      echo "$local_path"
    else
      echo "$global_path"
    fi
  fi
}

# ── Install ─────────────────────────────────────────────
install_skill() {
  local key="$1" name="$2" global_path="$3" local_path="$4" format="$5"
  local target_path scope_label

  target_path="$(determine_path "$global_path" "$local_path")"

  if [ "$target_path" = "$global_path" ]; then
    scope_label="global"
  else
    scope_label="project-local"
  fi

  local dir
  dir="$(dirname "$target_path")"
  mkdir -p "$dir"

  # Check if file already exists
  if [ -f "$target_path" ] && [ "$FORCE" != true ]; then
    echo -ne "${YELLOW}→ ${target_path} already exists. Overwrite? [y/N] ${NC}"
    read -r answer
    if [ "${answer:-n}" != "y" ] && [ "${answer:-n}" != "Y" ]; then
      echo -e "  ${RED}✗${NC} Skipped (already exists)"
      return 0
    fi
  fi

  # Handle copilot format specially (append, don't overwrite)
  if [ "$format" = "copilot" ] && [ -f "$target_path" ]; then
    if [ "$FORCE" != true ]; then
      echo -ne "${YELLOW}→ Append to existing ${target_path}? [Y/n] ${NC}"
      read -r answer
      if [ "${answer:-y}" = "n" ] || [ "${answer:-y}" = "N" ]; then
        echo -e "  ${RED}✗${NC} Skipped"
        return 0
      fi
    fi
    echo "" >> "$target_path"
    format_content "$format" >> "$target_path"
    echo -e "  ${GREEN}✓${NC} Appended to ${target_path} (${scope_label})"
    return 0
  fi

  format_content "$format" > "$target_path"
  echo -e "  ${GREEN}✓${NC} Installed → ${target_path} (${scope_label})"
}

# ── Main ────────────────────────────────────────────────
main() {
  TARGET=""
  GLOBAL=false
  LOCAL=false
  ALL=false
  FORCE=false
  UNINSTALL=false

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -t|--target) TARGET="$2"; shift 2 ;;
      -g|--global) GLOBAL=true; shift ;;
      -l|--local) LOCAL=true; shift ;;
      -a|--all) ALL=true; shift ;;
      -f|--force) FORCE=true; shift ;;
      -u|--uninstall) UNINSTALL=true; shift ;;
      -h|--help) show_help; exit 0 ;;
      --list) list_agents; exit 0 ;;
      --version) echo "idea-forge v${VERSION}"; exit 0 ;;
      *) echo -e "${RED}Unknown option: $1${NC}"; show_help; exit 1 ;;
    esac
  done

  # Validate SKILL_SRC exists (or download for remote install)
  if ! ensure_skill_src; then
    echo -e "${RED}Error: SKILL.md not found at ${SKILL_SRC} and remote download failed.${NC}"
    echo "Make sure you run this script from the idea-forge directory, or clone the repo first."
    exit 1
  fi

  show_banner

  # Handle uninstall
  if [ "$UNINSTALL" = true ]; then
    if [ -z "$TARGET" ]; then
      TARGET="claude"
    fi
    local agent_def
    agent_def="$(find_agent "$TARGET")"
    if [ -z "$agent_def" ]; then
      echo -e "${RED}Error: Unknown target '${TARGET}'${NC}"
      exit 1
    fi
    IFS='|' read -r key name global_path local_path format <<< "$agent_def"
    local target_path
    target_path="$(determine_path "$global_path" "$local_path")"
    if [ -f "$target_path" ]; then
      rm -f "$target_path"
      echo -e "  ${GREEN}✓${NC} Removed ${target_path}"
      # Remove empty parent directories
      local dir
      dir="$(dirname "$target_path")"
      rmdir "$dir" 2>/dev/null || true
    else
      echo -e "  ${YELLOW}⚠${NC} Nothing to remove (${target_path} not found)"
    fi
    echo ""
    return 0
  fi

  if [ "$ALL" = true ]; then
    echo -e "${BOLD}Installing to all agents in current directory...${NC}"
    echo ""
    for agent_def in "${AGENTS[@]}"; do
      IFS='|' read -r key name global_path local_path format <<< "$agent_def"
      echo -e "  ${BLUE}${name}:${NC}"
      install_skill "$key" "$name" "$global_path" "$local_path" "$format"
      echo ""
    done
    echo -e "${GREEN}${BOLD}Done! Idea Forge is installed for all agents.${NC}"
    echo ""
    return 0
  fi

  # Default target is claude
  if [ -z "$TARGET" ]; then
    TARGET="claude"
  fi

  local agent_def
  agent_def="$(find_agent "$TARGET")"
  if [ -z "$agent_def" ]; then
    echo -e "${RED}Error: Unknown target '${TARGET}'${NC}"
    echo ""
    echo "Supported targets:"
    for ad in "${AGENTS[@]}"; do
      IFS='|' read -r k n _ _ _ <<< "$ad"
      echo "  ${CYAN}$k${NC} — $n"
    done
    echo ""
    exit 1
  fi

  IFS='|' read -r key name global_path local_path format <<< "$agent_def"
  echo -e "  Agent:  ${BOLD}${name}${NC}"
  echo -e "  Format: ${format}"
  echo ""

  install_skill "$key" "$name" "$global_path" "$local_path" "$format"

  echo ""
  echo -e "${GREEN}${BOLD}Done!${NC} Idea Forge is ready."
  echo ""
  echo -e "Try it: ${CYAN}/idea-forge${NC} or say ${CYAN}\"帮我头脑风暴\"${NC}"
  echo ""
}

main "$@"

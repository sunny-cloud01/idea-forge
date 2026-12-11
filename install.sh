#!/usr/bin/env bash
set -euo pipefail

# Idea Forge: One-click installer for AI coding agents
# Usage: curl -fsSL <raw-url> | bash
#        curl -fsSL <raw-url> | bash -s -- --target claude

VERSION="2.0.0"
SKILL_NAME="idea-forge"
# When piped (curl | bash) BASH_SOURCE is unset, and with process substitution it
# points at /dev/fd/N. Both cases are remote installs: never use the cwd as a source.
SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
SKILL_SRC="${SCRIPT_DIR:+${SCRIPT_DIR}/SKILL.md}"
REFS_SRC="${SCRIPT_DIR:+${SCRIPT_DIR}/references}"
WORK_DIR=""
trap '[ -n "$WORK_DIR" ] && rm -rf "$WORK_DIR"' EXIT
REF_FILES=(lenses.md research.md deep-dive.md scoring.md domains.md)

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
  echo -e "  ${BOLD}v${VERSION}${NC} Zero-input idea engine: concrete ideas first, questions later"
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

# ── Download SKILL.md and references for remote install ─
# IDEA_FORGE_REF pins the download to a tag or commit (default: main).
REMOTE_REF="${IDEA_FORGE_REF:-main}"
REMOTE_BASE="https://raw.githubusercontent.com/sunny-cloud01/idea-forge/${REMOTE_REF}"

fetch_file() {
  local url="$1" out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$out" 2>/dev/null
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$out" "$url" 2>/dev/null
  else
    return 1
  fi
}

# All-or-nothing: use the local checkout if it is complete, otherwise download
# every file into a temp dir. Any failure returns non-zero so nothing is installed.
ensure_skill_src() {
  local f complete=true
  if [ -z "$SKILL_SRC" ] || [ ! -f "$SKILL_SRC" ]; then
    complete=false
  else
    for f in "${REF_FILES[@]}"; do
      [ -n "$REFS_SRC" ] && [ -f "${REFS_SRC}/${f}" ] || complete=false
    done
  fi
  [ "$complete" = true ] && return 0

  WORK_DIR="$(mktemp -d)"
  mkdir -p "${WORK_DIR}/references"
  if ! fetch_file "${REMOTE_BASE}/SKILL.md" "${WORK_DIR}/SKILL.md"; then
    echo -e "${RED}Error: could not download SKILL.md from ${REMOTE_BASE}${NC}" >&2
    return 1
  fi
  for f in "${REF_FILES[@]}"; do
    if ! fetch_file "${REMOTE_BASE}/references/${f}" "${WORK_DIR}/references/${f}"; then
      echo -e "${RED}Error: could not download references/${f} from ${REMOTE_BASE}${NC}" >&2
      return 1
    fi
  done
  SKILL_SRC="${WORK_DIR}/SKILL.md"
  REFS_SRC="${WORK_DIR}/references"
  return 0
}

# ── Inline reference files (for single-file formats) ───
inline_references() {
  local f any=false
  for f in "${REF_FILES[@]}"; do
    [ -f "${REFS_SRC}/${f}" ] && any=true
  done
  [ "$any" = true ] || return 0
  echo ""
  echo "---"
  echo ""
  echo "Reference sections are included below. Where the text above says to read references/<name>.md, use the matching section here."
  for f in "${REF_FILES[@]}"; do
    if [ -f "${REFS_SRC}/${f}" ]; then
      echo ""
      echo "<!-- references/${f} -->"
      echo ""
      cat "${REFS_SRC}/${f}"
    fi
  done
}

# ── Single-file body: SKILL.md plus inlined references ──
full_body() {
  cat "$SKILL_SRC"
  inline_references
}

# ── Format content for agent ────────────────────────────
format_content() {
  local format="$1"

  case "$format" in
    claude-skill)
      # SKILL.md only; references/ is copied alongside by install_skill
      cat "$SKILL_SRC"
      ;;
    mdc)
      # Cursor .mdc format with YAML frontmatter
      cat <<MDCOUT
---
description: "Zero-input idea engine. Generates concrete project and product ideas when you have a vague idea or none at all, then deep-dives the ones you pick. Use for: brainstorm, find ideas, what should I build, 找idea, 头脑风暴, 给我灵感, 不知道做什么."
globs: []
alwaysApply: false
---
$(full_body)
MDCOUT
      ;;
    copilot)
      # Copilot instructions: prepend a context note
      cat <<COPILOTOUT
<!-- Idea Forge: zero-input idea engine. Produces concrete ideas first, then deep dives. -->
<!-- Trigger: "brainstorm", "what should I build", "find ideas", "找idea", "头脑风暴", "给我灵感", "不知道做什么" -->

$(full_body)
COPILOTOUT
      ;;
    agents)
      # AGENTS.md format: add a header
      cat <<AGENTSOUT
# Idea Forge

$(full_body)
AGENTSOUT
      ;;
    *)
      full_body
      ;;
  esac
}

# ── Copy references/ next to SKILL.md (claude-skill format) ─
copy_references() {
  local dir="$1" f
  mkdir -p "${dir}/references"
  for f in "${REF_FILES[@]}"; do
    if [ -f "${REFS_SRC}/${f}" ]; then
      cp "${REFS_SRC}/${f}" "${dir}/references/${f}"
    fi
  done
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
  if [ "$format" = "claude-skill" ]; then
    copy_references "$dir"
    echo -e "  ${GREEN}✓${NC} Installed → ${target_path} + references/ (${scope_label})"
  else
    echo -e "  ${GREEN}✓${NC} Installed → ${target_path} (${scope_label})"
  fi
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
      local dir f
      dir="$(dirname "$target_path")"
      if [ "$format" = "claude-skill" ] && [ -d "${dir}/references" ]; then
        for f in "${REF_FILES[@]}"; do
          rm -f "${dir}/references/${f}"
        done
        rmdir "${dir}/references" 2>/dev/null || true
        echo -e "  ${GREEN}✓${NC} Removed ${dir}/references"
      fi
      rmdir "$dir" 2>/dev/null || true
    else
      echo -e "  ${YELLOW}⚠${NC} Nothing to remove (${target_path} not found)"
    fi
    echo ""
    return 0
  fi

  # Validate sources (local checkout or full remote download) before installing
  if ! ensure_skill_src; then
    echo -e "${RED}Install aborted: no complete copy of SKILL.md and references/ available.${NC}"
    echo "Run this script from a full idea-forge checkout, or check your network and IDEA_FORGE_REF."
    exit 1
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
  echo -e "Try it: ${CYAN}/idea-forge${NC}, or just say ${CYAN}\"what should I build?\"${NC} / ${CYAN}\"给我灵感\"${NC} (no details needed)"
  echo ""
}

main "$@"

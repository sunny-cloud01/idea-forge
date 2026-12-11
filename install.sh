#!/usr/bin/env bash
set -euo pipefail

# noidea: One-click installer for AI coding agents
# Usage: curl -fsSL <raw-url> | bash
#        curl -fsSL <raw-url> | bash -s -- --target claude

VERSION="3.0.0"
SKILL_NAME="noidea"
LEGACY_NAME="idea-forge"   # name before v3.0.0; old installs are migrated or removed
# When piped (curl | bash) BASH_SOURCE is unset, and with process substitution it
# points at /dev/fd/N. Both cases are remote installs: never use the cwd as a source.
SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
SKILL_SRC="${SCRIPT_DIR:+${SCRIPT_DIR}/SKILL.md}"
REFS_SRC="${SCRIPT_DIR:+${SCRIPT_DIR}/references}"
WORK_DIR=""
trap '[ -n "$WORK_DIR" ] && rm -rf "$WORK_DIR"; true' EXIT
REF_FILES=(lenses.md research.md deep-dive.md scoring.md domains.md)

# Shared files (Copilot instructions, AGENTS.md) may hold the user's own content.
# noidea only ever touches the block between these markers.
MARK_START="<!-- noidea:start -->"
MARK_END="<!-- noidea:end -->"
OLD_MARK_START="<!-- ${LEGACY_NAME}:start -->"
OLD_MARK_END="<!-- ${LEGACY_NAME}:end -->"

# ── Colors ──────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

# ── Banner ──────────────────────────────────────────────
show_banner() {
  echo ""
  echo -e "${CYAN}"
  cat << 'BANNER'
                  _     _
  _ __    ___   (_)  __| |  ___   __ _
 | '_ \  / _ \  | | / _` | / _ \ / _` |
 | | | || (_) | | || (_| ||  __/| (_| |
 |_| |_| \___/  |_| \__,_| \___| \__,_|
BANNER
  echo -e "${NC}"
  echo -e "  ${BOLD}v${VERSION}${NC} Zero-input idea engine: concrete ideas first, questions later"
  echo ""
}

# ── Agent definitions ──────────────────────────────────
# Format: key|name|global_path|project_path|format_type
# format_type: claude-skill | mdc | plain | copilot | agents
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
  "codex|OpenAI Codex|${HOME}/.codex/AGENTS.md|AGENTS.md|agents"
  "gemini|Gemini CLI|${HOME}/.gemini/GEMINI.md|GEMINI.md|gemini"
  "roo|Roo Code|${HOME}/.roo/rules/${SKILL_NAME}.md|.roo/rules/${SKILL_NAME}.md|plain"
)

# ── Help ───────────────────────────────────────────────
show_help() {
  echo ""
  echo -e "${BOLD}noidea v${VERSION} — Installer${NC}"
  echo "─────────────────────────────────────────────"
  echo ""
  echo -e "${BOLD}Usage:${NC}"
  echo "  ./install.sh [OPTIONS]"
  echo "  curl -fsSL <url> | bash -s -- [OPTIONS]"
  echo ""
  echo -e "${BOLD}Options:${NC}"
  echo -e "  ${CYAN}-t, --target <name>${NC}   Install to a specific agent (default: claude)"
  echo -e "  ${CYAN}-g, --global${NC}          Force global install (user home)"
  echo -e "  ${CYAN}-l, --local${NC}           Force local install (current directory)"
  echo -e "  ${CYAN}-a, --all${NC}             Install to (or with -u, remove from) all supported agents."
  echo    "                        Project-local unless -g; outside a git repo it needs -l or -g"
  echo -e "  ${CYAN}-u, --uninstall${NC}       Remove skill from target agent"
  echo -e "  ${CYAN}--list${NC}                List supported agents and paths"
  echo -e "  ${CYAN}--version${NC}             Show version"
  echo -e "  ${CYAN}-f, --force${NC}           Overwrite or update without prompting (needed for upgrades via curl | bash)"
  echo -e "  ${CYAN}-h, --help${NC}            Show this help"
  echo ""
  echo -e "${BOLD}Environment:${NC}"
  echo "  NOIDEA_REF=<tag-or-commit>   Download a specific version for remote installs (default: main)"
  echo ""
  echo -e "${BOLD}Examples:${NC}"
  echo "  ./install.sh                       # Install to Claude Code (local project)"
  echo "  ./install.sh -t cursor             # Install to Cursor"
  echo "  ./install.sh -t claude -g          # Install Claude Code globally"
  echo "  ./install.sh -a                    # Install to all agents in this project"
  echo "  ./install.sh -t copilot -l -f      # Force local install to Copilot"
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

# ── Prompt helper ───────────────────────────────────────
# Reads the answer from the terminal, not stdin, so it works under curl | bash.
# $1 = question, $2 = default (y or n). Returns 0 for yes.
# With no terminal at all, prints a hint and returns 1 (treated as "no").
ask() {
  local question="$1" default="$2" answer=""
  if ! ( : </dev/tty ) 2>/dev/null; then
    echo -e "  ${YELLOW}⚠${NC} ${question} No terminal to confirm; re-run with -f to proceed."
    return 1
  fi
  echo -ne "${YELLOW}→ ${question} ${NC}"
  read -r answer </dev/tty || answer=""
  answer="${answer:-$default}"
  [ "$answer" = "y" ] || [ "$answer" = "Y" ]
}

# ── Remote source ───────────────────────────────────────
# NOIDEA_REF pins the download to a tag or commit (default: main).
REMOTE_REF="${NOIDEA_REF:-${IDEA_FORGE_REF:-main}}"   # IDEA_FORGE_REF: pre-3.0 name, still honored
if ! [[ "$REMOTE_REF" =~ ^[A-Za-z0-9._/-]+$ ]] || [[ "$REMOTE_REF" == *..* ]]; then
  echo "Error: NOIDEA_REF must be a tag, branch or commit (letters, digits, . _ / -, no '..')." >&2
  exit 1
fi
REMOTE_BASE="https://raw.githubusercontent.com/sunny-cloud01/noidea/${REMOTE_REF}"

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
  local f missing=()
  if [ -n "$SKILL_SRC" ] && [ -f "$SKILL_SRC" ]; then
    # Running from a checkout: never silently swap local edits for remote files.
    for f in "${REF_FILES[@]}"; do
      [ -f "${REFS_SRC}/${f}" ] || missing+=("references/${f}")
    done
    if [ "${#missing[@]}" -gt 0 ]; then
      echo -e "${RED}Error: local checkout at ${SCRIPT_DIR} is missing: ${missing[*]}${NC}" >&2
      return 1
    fi
    return 0
  fi

  echo -e "  Downloading from ${REMOTE_BASE}"
  WORK_DIR="$(mktemp -d 2>/dev/null)" || {
    echo -e "${RED}Error: could not create a temporary directory${NC}" >&2
    return 1
  }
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
  echo ""
  return 0
}

# ── SKILL.md without its YAML frontmatter (for single-file formats) ─
skill_body() {
  awk 'NR==1 && $0=="---" {fm=1; next} fm && $0=="---" {fm=0; next} !fm' "$SKILL_SRC"
}

# ── Inline reference files (for single-file formats) ───
inline_references() {
  local f
  echo ""
  echo "---"
  echo ""
  echo "Reference sections are included below. Where the text above says to read references/<name>.md, use the matching section here."
  for f in "${REF_FILES[@]}"; do
    echo ""
    echo "<!-- references/${f} -->"
    echo ""
    cat "${REFS_SRC}/${f}"
  done
}

# ── Single-file body: SKILL.md body plus inlined references ──
full_body() {
  skill_body
  inline_references
}

# ── Format content for agent ────────────────────────────
format_content() {
  local format="$1"

  case "$format" in
    claude-skill)
      # SKILL.md as-is; references/ is copied alongside by install_skill
      cat "$SKILL_SRC"
      ;;
    mdc)
      # Cursor .mdc format with its own YAML frontmatter
      cat <<MDCOUT
---
description: "Zero-input idea engine. Generates concrete project and product ideas when you have a vague idea or none at all, then deep-dives the ones you pick. Use for: brainstorm project ideas, find ideas, what should I build, no idea what to build, 找idea, 头脑风暴, 给我灵感, 不知道做什么."
globs: []
alwaysApply: false
---
$(full_body)
MDCOUT
      ;;
    copilot)
      cat <<COPILOTOUT
<!-- noidea: zero-input idea engine. Produces concrete ideas first, then deep dives. -->
<!-- Trigger: "brainstorm project ideas", "what should I build", "find ideas", "找idea", "头脑风暴", "给我灵感", "不知道做什么" -->

$(full_body)
COPILOTOUT
      ;;
    *)
      full_body
      ;;
  esac
}

# ── Shared-file helpers (copilot, agents) ───────────────
is_shared_format() {
  [ "$1" = "copilot" ] || [ "$1" = "agents" ] || [ "$1" = "gemini" ]
}

has_block() {
  grep -qxF "$MARK_START" "$1" && grep -qxF "$MARK_END" "$1"
}

# An unmarked copy written by v1.0.0 or v2.0.0 (when the project was "Idea Forge").
has_legacy_copy() {
  grep -qE '^# Idea Forge( |$|:)|^<!-- Idea Forge:' "$1"
}

# v2.0.1 (as "idea-forge") wrote <!-- idea-forge:start/end --> markers.
# Rename just those two marker lines so the block is managed under the new name.
migrate_markers() {
  local file="$1" tmp
  grep -qxF "$OLD_MARK_START" "$file" && grep -qxF "$OLD_MARK_END" "$file" || return 0
  tmp="$(mktemp)"
  awk -v os="$OLD_MARK_START" -v oe="$OLD_MARK_END" -v ns="$MARK_START" -v ne="$MARK_END" '
    $0 == os { print ns; next }
    $0 == oe { print ne; next }
    { print }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

write_block() {
  echo "$MARK_START"
  format_content "$1"
  echo "$MARK_END"
}

# Replace the marked block in $1 with the content of file $2, keeping everything else.
replace_block() {
  local file="$1" new="$2" tmp
  tmp="$(mktemp)"
  awk -v s="$MARK_START" -v e="$MARK_END" -v f="$new" '
    $0 == s && !done { while ((getline l < f) > 0) print l; skip = 1; done = 1; next }
    skip && $0 == e { skip = 0; next }
    !skip
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"   # keep the original file's permissions
  rm -f "$tmp"
}

# Remove the marked block (and one blank line right before it) from $1.
remove_block() {
  local file="$1" tmp
  tmp="$(mktemp)"
  awk -v s="$MARK_START" -v e="$MARK_END" '
    $0 == s { held = 0; skip = 1; next }
    skip { if ($0 == e) skip = 0; next }
    held { print ""; held = 0 }
    $0 == "" { held = 1; next }
    { print }
    END { if (held) print "" }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

install_shared() {
  local target_path="$1" format="$2" scope_label="$3" new
  new="$(mktemp)"
  write_block "$format" > "$new"
  if [ -f "$target_path" ]; then migrate_markers "$target_path"; fi

  if [ ! -f "$target_path" ]; then
    cat "$new" > "$target_path"
    echo -e "  ${GREEN}✓${NC} Installed → ${target_path} (${scope_label})"
  elif has_block "$target_path"; then
    if [ "$FORCE" = true ] || ask "Update the noidea section in ${target_path}? [Y/n]" y; then
      replace_block "$target_path" "$new"
      echo -e "  ${GREEN}✓${NC} Updated noidea section in ${target_path} (${scope_label})"
    else
      echo -e "  ${RED}✗${NC} Skipped"
    fi
  elif has_legacy_copy "$target_path"; then
    echo -e "  ${YELLOW}⚠${NC} ${target_path} has an older, unmarked Idea Forge copy. Left untouched."
    echo "    Delete the old Idea Forge text from that file, then re-run to install noidea."
  else
    if [ "$FORCE" = true ] || ask "Add a noidea section to existing ${target_path}? [Y/n]" y; then
      { echo ""; cat "$new"; } >> "$target_path"
      echo -e "  ${GREEN}✓${NC} Added noidea section to ${target_path} (your content kept) (${scope_label})"
    else
      echo -e "  ${RED}✗${NC} Skipped"
    fi
  fi
  rm -f "$new"
}

# ── Copy references/ next to SKILL.md (claude-skill format) ─
copy_references() {
  local dir="$1" f
  mkdir -p "${dir}/references"
  for f in "${REF_FILES[@]}"; do
    cp "${REFS_SRC}/${f}" "${dir}/references/${f}"
  done
}

# ── Old "idea-forge" install location for a noidea path ─
# .../noidea.md -> .../idea-forge.md ; .../noidea/SKILL.md -> .../idea-forge/SKILL.md
# Only the last path component(s) are rewritten, so a home dir named "noidea" is safe.
legacy_path() {
  local p="$1" dir base
  dir="$(dirname "$p")"; base="$(basename "$p")"
  if [[ "$base" == "${SKILL_NAME}."* ]]; then
    echo "${dir}/${LEGACY_NAME}.${base#"${SKILL_NAME}".}"
  elif [ "$(basename "$dir")" = "$SKILL_NAME" ]; then
    echo "$(dirname "$dir")/${LEGACY_NAME}/${base}"
  fi
}

# Delete one installed skill file plus its references/ and empty folder.
remove_skill_file() {
  local target_path="$1" format="$2" dir f
  rm -f "$target_path"
  echo -e "  ${GREEN}✓${NC} Removed ${target_path}"
  dir="$(dirname "$target_path")"
  if [ "$format" = "claude-skill" ] && [ -d "${dir}/references" ]; then
    for f in "${REF_FILES[@]}"; do
      rm -f "${dir}/references/${f}"
    done
    if rmdir "${dir}/references" 2>/dev/null; then
      echo -e "  ${GREEN}✓${NC} Removed ${dir}/references"
    else
      echo -e "  ${YELLOW}⚠${NC} Kept ${dir}/references (it contains files noidea did not install)"
    fi
  fi
  rmdir "$dir" 2>/dev/null || true
}

# ── Determine target path ───────────────────────────────
in_git_repo() {
  git rev-parse --git-dir >/dev/null 2>&1
}

determine_path() {
  local global_path="$1"
  local local_path="$2"

  if [ "$GLOBAL" = true ]; then
    echo "$global_path"
  elif [ "$LOCAL" = true ]; then
    echo "$local_path"
  elif in_git_repo; then
    # Default project installs live at the Git root, even if invoked from src/.
    echo "$(git rev-parse --show-toplevel)/${local_path}"
  else
    echo "$global_path"
  fi
}

# ── Install ─────────────────────────────────────────────
install_skill() {
  local key="$1" name="$2" global_path="$3" local_path="$4" format="$5"
  local target_path scope_label dir old

  target_path="$(determine_path "$global_path" "$local_path")"
  if [ "$target_path" = "$global_path" ]; then
    scope_label="global"
  else
    scope_label="project-local"
  fi

  dir="$(dirname "$target_path")"
  mkdir -p "$dir"

  if is_shared_format "$format"; then
    install_shared "$target_path" "$format" "$scope_label"
    return 0
  fi

  if [ -f "$target_path" ] && [ "$FORCE" != true ]; then
    if ! ask "${target_path} already exists. Overwrite? [y/N]" n; then
      echo -e "  ${RED}✗${NC} Skipped (already exists)"
      return 0
    fi
  fi

  format_content "$format" > "$target_path"
  if [ "$format" = "claude-skill" ]; then
    copy_references "$dir"
    echo -e "  ${GREEN}✓${NC} Installed → ${target_path} + references/ (${scope_label})"
  else
    echo -e "  ${GREEN}✓${NC} Installed → ${target_path} (${scope_label})"
  fi

  # The project was renamed from idea-forge; an old copy would trigger twice.
  old="$(legacy_path "$target_path")"
  if [ -n "$old" ] && [ -f "$old" ]; then
    if [ "$FORCE" = true ] || ask "Found the old idea-forge install at ${old}. Remove it? [Y/n]" y; then
      remove_skill_file "$old" "$format"
    else
      echo -e "  ${YELLOW}⚠${NC} Kept ${old}; your agent may load both until you remove it."
    fi
  fi
}

# ── Uninstall ───────────────────────────────────────────
uninstall_skill() {
  local global_path="$1" local_path="$2" format="$3"
  local target_path old

  target_path="$(determine_path "$global_path" "$local_path")"

  if is_shared_format "$format"; then
    if [ ! -f "$target_path" ]; then
      echo -e "  ${YELLOW}⚠${NC} Nothing to remove (${target_path} not found)"
      return 0
    fi
    migrate_markers "$target_path"
    if has_block "$target_path"; then
      remove_block "$target_path"
      if ! grep -q '[^[:space:]]' "$target_path"; then
        rm -f "$target_path"
        rmdir "$(dirname "$target_path")" 2>/dev/null || true
        echo -e "  ${GREEN}✓${NC} Removed ${target_path} (it only held noidea)"
      else
        echo -e "  ${GREEN}✓${NC} Removed the noidea section from ${target_path} (your content kept)"
      fi
    elif has_legacy_copy "$target_path"; then
      echo -e "  ${YELLOW}⚠${NC} ${target_path} has an older, unmarked Idea Forge copy. Left untouched; remove that text by hand."
    else
      echo -e "  ${YELLOW}⚠${NC} Nothing to remove (no noidea section in ${target_path})"
    fi
    return 0
  fi

  # Remove the current install and any copy left under the old idea-forge name.
  old="$(legacy_path "$target_path")"
  if [ ! -f "$target_path" ] && { [ -z "$old" ] || [ ! -f "$old" ]; }; then
    echo -e "  ${YELLOW}⚠${NC} Nothing to remove (${target_path} not found)"
    return 0
  fi
  if [ -f "$target_path" ]; then remove_skill_file "$target_path" "$format"; fi
  if [ -n "$old" ] && [ -f "$old" ]; then remove_skill_file "$old" "$format"; fi
  return 0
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
      -t|--target)
        if [ $# -lt 2 ] || [ -z "$2" ] || [[ "$2" == -* ]]; then
          echo -e "${RED}Error: $1 needs an agent name (see --list)${NC}" >&2
          exit 1
        fi
        TARGET="$2"; shift 2 ;;
      -g|--global) GLOBAL=true; shift ;;
      -l|--local) LOCAL=true; shift ;;
      -a|--all) ALL=true; shift ;;
      -f|--force) FORCE=true; shift ;;
      -u|--uninstall) UNINSTALL=true; shift ;;
      -h|--help) show_help; exit 0 ;;
      --list) list_agents; exit 0 ;;
      --version) echo "noidea v${VERSION}"; exit 0 ;;
      *) echo -e "${RED}Unknown option: $1${NC}"; show_help; exit 1 ;;
    esac
  done

  show_banner

  # -a outside a project would scatter 13 files across $HOME; require an explicit scope.
  if [ "$ALL" = true ] && [ "$GLOBAL" != true ] && [ "$LOCAL" != true ] && ! in_git_repo; then
    echo -e "${RED}Error: -a outside a git repo needs -l (current directory) or -g (home directory).${NC}"
    exit 1
  fi

  local agent_def key name global_path local_path format

  if [ "$UNINSTALL" = true ]; then
    if [ "$ALL" = true ]; then
      for agent_def in "${AGENTS[@]}"; do
        IFS='|' read -r key name global_path local_path format <<< "$agent_def"
        # Local Codex uses the same project-root AGENTS.md as the generic target.
        # The generic target already removes that managed block; keep -u -a quiet.
        if [ "$key" = "codex" ] && [ "$GLOBAL" != true ]; then
          echo -e "  ${BLUE}${name}:${NC} shares the project AGENTS.md block; handled by generic AGENTS.md"
          continue
        fi
        echo -e "  ${BLUE}${name}:${NC}"
        uninstall_skill "$global_path" "$local_path" "$format"
      done
      echo ""
      return 0
    fi
    TARGET="${TARGET:-claude}"
    agent_def="$(find_agent "$TARGET")" || true
    if [ -z "$agent_def" ]; then
      echo -e "${RED}Error: Unknown target '${TARGET}'${NC}"
      exit 1
    fi
    IFS='|' read -r key name global_path local_path format <<< "$agent_def"
    uninstall_skill "$global_path" "$local_path" "$format"
    echo ""
    return 0
  fi

  # Validate sources (local checkout or full remote download) before installing
  if ! ensure_skill_src; then
    echo -e "${RED}Install aborted: no complete copy of SKILL.md and references/ available.${NC}"
    echo "Run this script from a full noidea checkout, or check your network and NOIDEA_REF."
    exit 1
  fi

  if [ "$ALL" = true ]; then
    echo -e "${BOLD}Installing to all supported agents...${NC}"
    echo ""
    for agent_def in "${AGENTS[@]}"; do
      IFS='|' read -r key name global_path local_path format <<< "$agent_def"
      # Local Codex reads project-root AGENTS.md, which the generic target manages.
      if [ "$key" = "codex" ] && [ "$GLOBAL" != true ]; then
        echo -e "  ${BLUE}${name}:${NC} shares the project AGENTS.md block; handled by generic AGENTS.md"
        echo ""
        continue
      fi
      echo -e "  ${BLUE}${name}:${NC}"
      install_skill "$key" "$name" "$global_path" "$local_path" "$format"
      echo ""
    done
    echo -e "${GREEN}${BOLD}Done!${NC}"
    echo ""
    return 0
  fi

  TARGET="${TARGET:-claude}"
  agent_def="$(find_agent "$TARGET")" || true
  if [ -z "$agent_def" ]; then
    echo -e "${RED}Error: Unknown target '${TARGET}'${NC}"
    echo ""
    echo "Supported targets:"
    for ad in "${AGENTS[@]}"; do
      IFS='|' read -r k n _ _ _ <<< "$ad"
      echo -e "  ${CYAN}$k${NC} — $n"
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
  echo -e "${GREEN}${BOLD}Done!${NC}"
  echo ""
  echo -e "Try it: ${CYAN}/noidea${NC}, or just say ${CYAN}\"what should I build?\"${NC} / ${CYAN}\"给我灵感\"${NC} (no details needed)"
  echo ""
}

main "$@"

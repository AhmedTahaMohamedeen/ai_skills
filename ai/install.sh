#!/usr/bin/env bash
# Installs or updates the kit in a project.
#
#   install.sh [options] [project-dir]
#
#   --tool <list>   where rules and skills go (default: claude). One or more of
#                   claude, cursor, codex, antigravity, separated by commas.
#                   "both" is claude,cursor; "all" is every tool.
#   --update        update a project that already has the kit
#   --dry-run       print what would happen; write nothing
#   --force         skip the clean-git-tree check
#   -h, --help      show this text
#
# claude → .claude/   cursor → .cursor/   codex and antigravity → .agents/
# The script only copies files. It makes no branch and no commit.
# After a first install, open the agent in the project and run: project-setup

set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCK_REL=".context/kit.lock"

TOOL=""
MODE="install"
DRY=0
FORCE=0
TARGET="."

usage() { sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; }
die() { echo "error: $*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) [ $# -ge 2 ] || die "--tool needs a value"; TOOL="$2"; shift 2 ;;
    --tool=*) TOOL="${1#--tool=}"; shift ;;
    --update) MODE="update"; shift ;;
    --dry-run) DRY=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) die "unknown option: $1" ;;
    *) TARGET="$1"; shift ;;
  esac
done

# Sets HAS_CLAUDE, HAS_CURSOR, HAS_CODEX and HAS_ANTIGRAVITY from a --tool value,
# and rewrites TOOL as the same list in a fixed order.
set_tools() {
  HAS_CLAUDE=0; HAS_CURSOR=0; HAS_CODEX=0; HAS_ANTIGRAVITY=0
  local item rest="$1,"
  [ -n "$1" ] || die "--tool needs a value"
  while [ -n "$rest" ]; do
    item="${rest%%,*}"; rest="${rest#*,}"
    case "$item" in
      claude) HAS_CLAUDE=1 ;;
      cursor) HAS_CURSOR=1 ;;
      codex) HAS_CODEX=1 ;;
      antigravity) HAS_ANTIGRAVITY=1 ;;
      both) HAS_CLAUDE=1; HAS_CURSOR=1 ;;
      all) HAS_CLAUDE=1; HAS_CURSOR=1; HAS_CODEX=1; HAS_ANTIGRAVITY=1 ;;
      *) die "--tool takes claude, cursor, codex, antigravity, both or all, separated by commas (got: '$item')" ;;
    esac
  done
  TOOL=""
  [ "$HAS_CLAUDE" -eq 1 ] && TOOL="$TOOL,claude"
  [ "$HAS_CURSOR" -eq 1 ] && TOOL="$TOOL,cursor"
  [ "$HAS_CODEX" -eq 1 ] && TOOL="$TOOL,codex"
  [ "$HAS_ANTIGRAVITY" -eq 1 ] && TOOL="$TOOL,antigravity"
  TOOL="${TOOL#,}"
  # Codex and Antigravity read the same folder.
  HAS_AGENTS=0
  if [ "$HAS_CODEX" -eq 1 ] || [ "$HAS_ANTIGRAVITY" -eq 1 ]; then HAS_AGENTS=1; fi
}

[ -z "$TOOL" ] || set_tools "$TOOL"

[ -d "$TARGET" ] || die "project folder not found: $TARGET"
TARGET="$(cd "$TARGET" && pwd)"
[ -f "$KIT_DIR/VERSION" ] || die "VERSION file missing in the kit: $KIT_DIR"
VERSION="$(tr -d ' \n\r' < "$KIT_DIR/VERSION")"

case "$TARGET/" in "$KIT_DIR"/*) die "the project folder is inside the kit" ;; esac

LOCK="$TARGET/$LOCK_REL"

# --- checks ------------------------------------------------------------------

if [ "$FORCE" -eq 0 ]; then
  git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || die "$TARGET is not a git repository. Run 'git init' first, or pass --force."
  [ -z "$(git -C "$TARGET" status --porcelain)" ] \
    || die "the project has uncommitted changes. Commit them first, or pass --force."
fi

if [ "$MODE" = "install" ] && [ -f "$LOCK" ]; then
  die "the kit is already installed ($(grep '^version=' "$LOCK" | cut -d= -f2)). Use --update."
fi
if [ "$MODE" = "update" ]; then
  [ -f "$LOCK" ] || die "no $LOCK_REL in the project. Run without --update for a first install."
  # An update keeps the tools chosen at install unless --tool is passed.
  if [ -z "$TOOL" ]; then
    locked_tool="$(grep '^tool=' "$LOCK" | cut -d= -f2 || true)"
    [ -z "$locked_tool" ] || set_tools "$locked_tool"
  fi
fi
[ -n "$TOOL" ] || set_tools "claude"

# --- helpers -----------------------------------------------------------------

sha() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1
  else sha256sum "$1" | cut -d' ' -f1; fi
}

# Files the project owns after the first install. An update never touches them.
is_project_owned() {
  case "$1" in
    AGENTS.md|context/project.md|context/architecture.md) return 0 ;;
    rules/architecture-standards.md|rules/testing-standards.md) return 0 ;;
    *) return 1 ;;
  esac
}

# Cursor reads `globs` in `.mdc` files where Claude Code reads `paths` in `.md`.
to_cursor_rule() {
  awk '
    NR == 1 && $0 == "---" { fm = 1; print; next }
    fm && $0 == "---" { print "alwaysApply: false"; fm = 0; print; next }
    fm && /^paths:/ {
      v = $0; sub(/^paths:[ \t]*/, "", v); gsub(/"/, "", v); gsub(/,[ \t]+/, ",", v)
      print "globs: " v; next
    }
    { print }
  ' "$1"
}

# Antigravity reads `trigger` and `globs` in `.agents/rules/*.md`. Codex has no
# path-scoped rules: it reaches the same files through the map in AGENTS.md.
to_agents_rule() {
  awk '
    NR == 1 && $0 == "---" { fm = 1; print; next }
    fm && $0 == "---" { if (!trig) print "trigger: model_decision"; fm = 0; print; next }
    fm && /^paths:/ {
      v = $0; sub(/^paths:[ \t]*/, "", v); gsub(/"/, "", v)
      print "trigger: glob"; print "globs: \"" v "\""; trig = 1; next
    }
    { print }
  ' "$1"
}

# Prints one line per file to place: <kit path>|<project path>|<convert>
plan() {
  ( cd "$KIT_DIR" && find AGENTS.md context docs rules skills stacks -type f ! -name '.DS_Store' | LC_ALL=C sort ) |
  while IFS= read -r p; do
    case "$p" in
      AGENTS.md)  echo "$p|AGENTS.md|" ;;
      context/*)  echo "$p|.context/${p#context/}|" ;;
      stacks/*)   echo "$p|.context/_templates/stacks/${p#stacks/}|" ;;
      docs/*)     echo "$p|$p|" ;;
      rules/*)
        if [ "$HAS_CLAUDE" -eq 1 ]; then echo "$p|.claude/$p|"; fi
        if [ "$HAS_CURSOR" -eq 1 ]; then
          case "$p" in
            *.md) echo "$p|.cursor/${p%.md}.mdc|cursor" ;;
            *)    echo "$p|.cursor/$p|" ;;
          esac
        fi
        if [ "$HAS_AGENTS" -eq 1 ]; then
          case "$p" in
            *.md) echo "$p|.agents/$p|agents" ;;
            *)    echo "$p|.agents/$p|" ;;
          esac
        fi ;;
      skills/*)
        if [ "$HAS_CLAUDE" -eq 1 ]; then echo "$p|.claude/$p|"; fi
        if [ "$HAS_CURSOR" -eq 1 ]; then echo "$p|.cursor/$p|"; fi
        if [ "$HAS_AGENTS" -eq 1 ]; then echo "$p|.agents/$p|"; fi ;;
    esac
  done
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
NEW_LOCK="$TMP/lock"
: > "$NEW_LOCK"

n_written=0; n_kept=0; n_local=0; n_same=0
say() { printf '  %-9s %s\n' "$1" "$2"; }

place() { # <rendered file> <dest rel>
  if [ "$DRY" -eq 0 ]; then
    mkdir -p "$(dirname "$TARGET/$2")"
    cp "$1" "$TARGET/$2"
  fi
}

locked_sha() { # <dest rel> → sha recorded at the last install, or nothing
  [ -f "$LOCK" ] || return 0
  awk -v d="$1" 'index($0, "  ") && substr($0, index($0, "  ") + 2) == d { print substr($0, 1, index($0, "  ") - 1) }' "$LOCK"
}

# --- run ---------------------------------------------------------------------

echo "kit $VERSION → $TARGET  (tool: $TOOL, $MODE$([ "$DRY" -eq 1 ] && echo ', dry run'))"

plan > "$TMP/plan"
i=0
while IFS='|' read -r src dest convert; do
  i=$((i + 1))
  rendered="$TMP/r$i"
  case "$convert" in
    cursor) to_cursor_rule "$KIT_DIR/$src" > "$rendered" ;;
    agents) to_agents_rule "$KIT_DIR/$src" > "$rendered" ;;
    *)      cp "$KIT_DIR/$src" "$rendered" ;;
  esac
  new_sha="$(sha "$rendered")"
  exists=0; [ -f "$TARGET/$dest" ] && exists=1

  if is_project_owned "$src"; then
    if [ "$exists" -eq 0 ]; then
      place "$rendered" "$dest"; say "add" "$dest"; n_written=$((n_written + 1))
    elif [ "$MODE" = "install" ] && [ "$src" = "AGENTS.md" ]; then
      # project-setup compares the new map with the old one in git and lists dropped rows.
      place "$rendered" "$dest"; say "replace" "$dest  (the old one is in git)"; n_written=$((n_written + 1))
    else
      say "keep" "$dest  (owned by the project)"; n_kept=$((n_kept + 1))
    fi
    continue
  fi

  # Owned by the kit.
  if [ "$exists" -eq 0 ]; then
    place "$rendered" "$dest"; say "add" "$dest"; n_written=$((n_written + 1))
    echo "$new_sha  $dest" >> "$NEW_LOCK"
    continue
  fi
  cur_sha="$(sha "$TARGET/$dest")"
  if [ "$cur_sha" = "$new_sha" ]; then
    n_same=$((n_same + 1))
    echo "$new_sha  $dest" >> "$NEW_LOCK"
  elif [ "$MODE" = "install" ]; then
    place "$rendered" "$dest"; say "replace" "$dest"; n_written=$((n_written + 1))
    echo "$new_sha  $dest" >> "$NEW_LOCK"
  else
    old_sha="$(locked_sha "$dest")"
    if [ -n "$old_sha" ] && [ "$cur_sha" = "$old_sha" ]; then
      place "$rendered" "$dest"; say "update" "$dest"; n_written=$((n_written + 1))
      echo "$new_sha  $dest" >> "$NEW_LOCK"
    else
      say "skip" "$dest  (changed in the project; compare with $src in the kit)"
      n_local=$((n_local + 1))
      [ -n "$old_sha" ] && echo "$old_sha  $dest" >> "$NEW_LOCK"
    fi
  fi
done < "$TMP/plan"

# Files a previous version installed that this version no longer has.
if [ "$MODE" = "update" ]; then
  grep -E '^[0-9a-f]{64}  ' "$LOCK" | sed 's/^[0-9a-f]*  //' | while IFS= read -r d; do
    if ! cut -d'|' -f2 "$TMP/plan" | grep -Fxq "$d"; then
      [ -f "$TARGET/$d" ] && say "gone" "$d  (no longer in the kit; delete it by hand if unused)"
    fi
  done
fi

if [ "$DRY" -eq 0 ]; then
  mkdir -p "$(dirname "$LOCK")"
  {
    echo "# Written by the kit's install.sh. Do not edit."
    echo "version=$VERSION"
    echo "tool=$TOOL"
    cat "$NEW_LOCK"
  } > "$LOCK"
fi

echo
echo "written: $n_written   unchanged: $n_same   kept (project's own): $n_kept   skipped (changed locally): $n_local"
if [ "$DRY" -eq 1 ]; then
  echo "Dry run: nothing was written."
elif [ "$MODE" = "install" ]; then
  echo "Next: review and commit, then open the agent in the project and run: project-setup"
else
  echo "Next: review and commit, then run in the agent: project-setup check"
fi

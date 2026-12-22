#!/usr/bin/env bash
# Installs or updates the kit in a project.
#
#   install.sh [options] [project-dir]
#
#   --tool <list>   where rules and skills go (default: claude). One or more of
#                   claude, cursor, codex, antigravity, separated by commas.
#                   "both" is claude,cursor; "all" is every tool.
#   --update        update a project that already has the kit
#   --sync-rules    copy the rules of the first tool's folder to the other
#                   tools' folders (after a rule was edited); nothing else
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

usage() { sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; }
die() { echo "error: $*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) [ $# -ge 2 ] || die "--tool needs a value"; TOOL="$2"; shift 2 ;;
    --tool=*) TOOL="${1#--tool=}"; shift ;;
    --update) MODE="update"; shift ;;
    --sync-rules) MODE="sync"; shift ;;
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

# --sync-rules runs right after a rule was edited, so the tree is not clean then.
if [ "$FORCE" -eq 0 ] && [ "$MODE" != "sync" ]; then
  git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || die "$TARGET is not a git repository. Run 'git init' first, or pass --force."
  [ -z "$(git -C "$TARGET" status --porcelain)" ] \
    || die "the project has uncommitted changes. Commit them first, or pass --force."
fi

if [ "$MODE" = "install" ] && [ -f "$LOCK" ]; then
  die "the kit is already installed ($(grep '^version=' "$LOCK" | cut -d= -f2)). Use --update."
fi
if [ "$MODE" != "install" ]; then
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

# Each tool names the frontmatter line that holds a rule's globs differently:
#   claude  paths: "a, b"
#   cursor  globs: a,b              plus alwaysApply: false
#   agents  globs: "a, b"           plus trigger: glob (Antigravity)
# Codex has no path-scoped rules: it reaches the files in .agents/rules through
# the map in AGENTS.md.
#
# render_rule <file> <claude|cursor|agents> [globs]
# Rewrites the frontmatter of a rule written for any tool into the given format.
# A third argument replaces the globs the file has.
render_rule() {
  awk -v fmt="$2" -v over="${3-}" '
    function emit(v) {
      if (fmt == "claude") print "paths: \"" v "\""
      else if (fmt == "cursor") { gsub(/,[ \t]+/, ",", v); print "globs: " v }
      else { print "trigger: glob"; print "globs: \"" v "\"" }
      done = 1
    }
    NR == 1 && $0 == "---" { fm = 1; print; next }
    fm && $0 == "---" {
      if (fmt == "cursor") print "alwaysApply: false"
      if (fmt == "agents" && !done) print "trigger: model_decision"
      fm = 0; print; next
    }
    fm && /^(alwaysApply|trigger):/ { next }
    fm && /^(paths|globs):/ {
      v = $0; sub(/^[a-z]+:[ \t]*/, "", v); gsub(/"/, "", v)
      if (fmt != "cursor") gsub(/,[ \t]*/, ", ", v)
      if (over != "") v = over
      emit(v); next
    }
    { print }
  ' "$1"
}

# Prints the globs a rule file has, in the "a, b" form; nothing if it has none.
rule_globs() {
  awk '
    NR == 1 && $0 == "---" { fm = 1; next }
    fm && $0 == "---" { exit }
    fm && /^(paths|globs):/ {
      v = $0; sub(/^[a-z]+:[ \t]*/, "", v); gsub(/"/, "", v); gsub(/,[ \t]*/, ", ", v); print v; exit
    }
  ' "$1"
}

# Prints the project's copy of a kit rule in another tool's folder, if there is one.
# A tool added after project-setup takes its rules from there, not from the kit's
# unfilled files.
sibling_rule() { # <kit rule path, rules/x.md> <dest to skip>
  local base="${1#rules/}" c
  for c in ".claude/rules/$base" ".cursor/rules/${base%.md}.mdc" ".agents/rules/$base"; do
    if [ "$c" != "$2" ] && [ -f "$TARGET/$c" ]; then echo "$c"; return 0; fi
  done
  return 0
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

# Copies rules between the tools' folders, from the first folder that exists
# (claude, cursor, then codex and antigravity) to the others, each in its own
# frontmatter. "missing": only rules the kit does not have (topic rules that
# project-setup wrote) and only where the other folder lacks them. "all": every
# rule, replacing a copy that differs.
sync_rules() { # <missing|all>
  local how="$1" src_dir="" src_ext="" entry dir ext fmt has f base dest out
  local folders="$HAS_CLAUDE|.claude/rules|md|claude $HAS_CURSOR|.cursor/rules|mdc|cursor $HAS_AGENTS|.agents/rules|md|agents"
  for entry in $folders; do
    IFS='|' read -r has dir ext fmt <<EOF2
$entry
EOF2
    if [ "$has" -eq 1 ] && [ -d "$TARGET/$dir" ]; then src_dir="$dir"; src_ext="$ext"; break; fi
  done
  [ -n "$src_dir" ] || return 0
  out="$TMP/sync"
  for f in "$TARGET/$src_dir"/*."$src_ext"; do
    [ -f "$f" ] || continue
    base="$(basename "$f" ".$src_ext")"
    if [ "$how" = "missing" ] && [ -f "$KIT_DIR/rules/$base.md" ]; then continue; fi
    for entry in $folders; do
      IFS='|' read -r has dir ext fmt <<EOF2
$entry
EOF2
      if [ "$has" -ne 1 ] || [ "$dir" = "$src_dir" ]; then continue; fi
      dest="$dir/$base.$ext"
      if [ -f "$TARGET/$dest" ]; then
        [ "$how" = "all" ] || continue
        render_rule "$f" "$fmt" > "$out"
        if cmp -s "$out" "$TARGET/$dest"; then n_same=$((n_same + 1)); continue; fi
        place "$out" "$dest"; say "sync" "$dest  (from $src_dir/$base.$src_ext)"
      else
        render_rule "$f" "$fmt" > "$out"
        place "$out" "$dest"; say "add" "$dest  (from $src_dir/$base.$src_ext)"
      fi
      n_written=$((n_written + 1))
    done
  done
}

# --- run ---------------------------------------------------------------------

echo "kit $VERSION → $TARGET  (tool: $TOOL, $MODE$([ "$DRY" -eq 1 ] && echo ', dry run'))"

if [ "$MODE" = "sync" ]; then
  sync_rules all
  echo
  echo "written: $n_written   unchanged: $n_same"
  [ "$DRY" -eq 0 ] || echo "Dry run: nothing was written."
  exit 0
fi

plan > "$TMP/plan"
i=0
while IFS='|' read -r src dest convert; do
  i=$((i + 1))
  rendered="$TMP/r$i"
  case "$convert" in
    "") cp "$KIT_DIR/$src" "$rendered" ;;
    *)  render_rule "$KIT_DIR/$src" "$convert" > "$rendered" ;;
  esac
  new_sha="$(sha "$rendered")"
  exists=0; [ -f "$TARGET/$dest" ] && exists=1

  # A rule for a tool that has no copy yet, while another tool's folder has one.
  from=""
  case "$src" in
    rules/*.md) [ "$exists" -eq 1 ] || from="$(sibling_rule "$src" "$dest")" ;;
  esac
  fmt="${convert:-claude}"

  if is_project_owned "$src"; then
    if [ "$exists" -eq 0 ] && [ -n "$from" ]; then
      # The project's own rule: copy its text, in this tool's frontmatter.
      render_rule "$TARGET/$from" "$fmt" > "$rendered"
      place "$rendered" "$dest"; say "add" "$dest  (from $from)"; n_written=$((n_written + 1))
    elif [ "$exists" -eq 0 ]; then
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
    note=""
    if [ "$MODE" = "update" ] && [ -n "$from" ]; then
      # project-setup wrote the project's globs into the other copy: keep them.
      # The lock keeps the kit's checksum, so later updates treat this file as
      # changed in the project, like the copy it came from.
      g="$(rule_globs "$TARGET/$from")"
      case "$g" in
        ""|*"{"*) ;;
        *) if [ "$g" != "$(rule_globs "$KIT_DIR/$src")" ]; then
             render_rule "$KIT_DIR/$src" "$fmt" "$g" > "$rendered"; note="  (globs from $from)"
           fi ;;
      esac
    fi
    place "$rendered" "$dest"; say "add" "$dest$note"; n_written=$((n_written + 1))
    echo "$new_sha  $dest" >> "$NEW_LOCK"
    continue
  fi
  cur_sha="$(sha "$TARGET/$dest")"
  # A rule where only the globs line differs from what the kit installed was not
  # really changed: project-setup filled it. Compare without that line and carry
  # the project's globs into the new version.
  if [ "$MODE" = "update" ] && [ "$cur_sha" != "$new_sha" ]; then
    case "$src" in rules/*.md)
      g="$(rule_globs "$TARGET/$dest")"
      kit_g="$(rule_globs "$KIT_DIR/$src")"
      if [ -n "$g" ] && [ "$g" != "$kit_g" ]; then
        render_rule "$TARGET/$dest" "$fmt" "$kit_g" > "$TMP/plain"
        plain_sha="$(sha "$TMP/plain")"
        if [ "$plain_sha" = "$new_sha" ]; then
          n_same=$((n_same + 1)); echo "$new_sha  $dest" >> "$NEW_LOCK"; continue
        fi
        if [ "$plain_sha" = "$(locked_sha "$dest")" ]; then
          render_rule "$KIT_DIR/$src" "$fmt" "$g" > "$rendered"
          place "$rendered" "$dest"; say "update" "$dest  (kept the project's globs)"; n_written=$((n_written + 1))
          echo "$new_sha  $dest" >> "$NEW_LOCK"; continue
        fi
      fi ;;
    esac
  fi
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

# Rules that project-setup wrote and the kit does not have: give them to a tool
# that was added since.
[ "$MODE" = "install" ] || sync_rules missing

# Files a previous version installed that this version no longer has.
if [ "$MODE" = "update" ]; then
  grep -E '^[0-9a-f]{64}  ' "$LOCK" | sed 's/^[0-9a-f]*  //' | while IFS= read -r d; do
    if ! cut -d'|' -f2 "$TMP/plan" | grep -Fxq "$d"; then
      if [ -f "$TARGET/$d" ]; then
        why="no longer in the kit"
        case "$d" in
          .claude/*) [ "$HAS_CLAUDE" -eq 1 ] || why="for a tool you left out of --tool" ;;
          .cursor/*) [ "$HAS_CURSOR" -eq 1 ] || why="for a tool you left out of --tool" ;;
          .agents/*) [ "$HAS_AGENTS" -eq 1 ] || why="for a tool you left out of --tool" ;;
        esac
        say "gone" "$d  ($why; delete it by hand if unused)"
      fi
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

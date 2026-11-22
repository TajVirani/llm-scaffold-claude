#!/usr/bin/env bash
# File: Shared script (host-neutral, not a hook): decide whether a file write is allowed at the current workflow step.
# Purpose: One home for the write rules behind workflow-write-guard and codex-write-guard, so each host hook stays a thin adapter.
# Usage:
#   check-write.sh --cwd <payload cwd> --path <target> [--agent <agent_id or agent_type>] [--proposed <file>]
#     --cwd       payload cwd (a worktree for isolated sub-agents); relative --path values resolve against it.
#     --path      the file the tool would write (absolute or relative).
#     --agent     pass it when the payload carries agent_id (only sub-agent calls do; verified on Claude Code 2.1.300). Its value is used in the message only.
#     --proposed  file holding the full content the write would produce: for spec.md, denied if it changes `status`
#                 or `blocked_condition`, which only status-transition.sh may change; for a profile edited at 3.3-3.5, denied
#                 if it changes anything outside the `## Toolchain` section; for the backlog list of a done spec, allowed
#                 only if it appends one well-formed open line (see the rules below).
# Rules, in order (path classes compared case-insensitively, repo-relative to the worktree that holds the path):
#   spec     .workflow/specs/done/** (the Done folder)  deny always, any writer, any file. A finished spec is a closed record; this rule
#                                                   comes before the spec-file and glossary rules, so done/spec.md, done/.step and a
#                                                   glossary inside a moved spec are not read as a spec named `done` or as Tier A.
#   spec     .workflow/specs/work-backlog/**                  deny sub-agents. Main session: allow only when the origin spec's .step names 00.26
#                                                   (add a line) or 5.9 (the sign-off rulings), or when the newest .step of
#                                                   any spec names 0.1.4 (a new spec seeded from the item marks it promoted), or, checked
#                                                   last, when the origin spec's spec.md status is done (read with awk from
#                                                   .workflow/specs/<name>/spec.md, then .workflow/specs/done/<name>/spec.md) and
#                                                   --proposed is the current list plus one appended line that matches the line check
#                                                   in assets/work-backlog.md, is open and is numbered one above the highest B<n> on the
#                                                   list (no list yet: the template's first line with <NNN-slug> filled in, a blank
#                                                   line, then the B1 line). A done spec's write without --proposed is denied. The origin
#                                                   spec comes from the file name, the spec's backlog list <NNN-slug>.md; any other
#                                                   name is denied. A name old_<NNN-slug> names the Done folder spec renamed so at
#                                                   tracker adoption.
#                                                   .workflow/specs/work-backlog/ is not a spec folder: the spec.md/tasks.md/.step rules and the
#                                                   in-flight scan below ignore it.
#   spec     .workflow/specs/*/.step                          deny always. Only status-transition.sh writes the marker.
#   spec     .workflow/specs/*/spec.md                        deny sub-agents. Main session: allow only when that spec's .step names
#                                                   0.1.4, 0.1.6, 0.3.17, 0.3.19, 0.3.20, 0.5.1, 1.1, 2.5, 3.1, 3.14, 4.6, 5.1, 5.3 or 5.9,
#                                                   and (with --proposed) status/blocked_condition are unchanged (a new file must say status: draft).
#   spec     .workflow/specs/*/tasks.md,                      deny sub-agents. Main session: allow only when that spec's .step names 2.5 or 0.3.20
#            .workflow/specs/*/tasks/** (per-task bodies,    (creating or replacing the file); otherwise point at status-transition.sh set-task,
#            tasks/Tnn-<slug>.md)                            the only writer of task records. Bodies follow the same rule as the index.
#   spec     .workflow/initiatives/*/.step                    deny always. Only initiative-transition.sh writes the marker.
#   spec     .workflow/initiatives/*/initiative.md            deny sub-agents. Main session: allow only when that initiative's .step names 6.1, 6.7
#                                                   or 6.9; status, slice records and merge_pr change only through initiative-transition.sh.
#                                                   questions.md, design-log.md and codebase-map.md beside it are not guarded.
#   tier-a   .workflow/GLOSSARY.md, .workflow/GLOSSARY-MAP.md at any   deny sub-agents. Main session: allow when no feature is in flight (no .workflow/specs/*/spec.md
#            depth (per-context glossaries),         with a status other than done and no .workflow/initiatives/*/.step whose initiative.md is
#                                                   missing or not done: project-setup and standalone domain-modeling);
#            .workflow/capabilities.md, .workflow/rules.md,   otherwise allow only when the newest .step among in-flight specs and initiatives names an allowed step:
#            .workflow/decisions/**, .workflow/profiles/**           glossary files: 0.2.3, 0.3.15, 0.4.3, 5.3, 6.6 (the initiative term gate)
#                                                     .workflow/profiles/**: editing an existing file 5.3, or 3.3-3.5 while its Toolchain
#                                                       block still has a value starting `TODO:` (the placeholder run-toolchain.sh refuses),
#                                                       when the write changes nothing outside the `## Toolchain` section (checked with --proposed);
#                                                       creating a new file 00.19 or 5.3
#                                                     other Tier A (rules.md, capabilities.md, decisions/**): 0.3.7, 5.3, 5.7
#                                                   else redirect to a 5.2 proposal.
#   tier-a   .workflow/review-lessons.md              deny sub-agents. Main session: allow only when the newest .step among in-flight specs and
#                                                   initiatives names 5.7 (the retrospective); denied when no feature is in flight.
#   other    everything else                        allow.
#   (The in-flight scan skips .workflow/specs/work-backlog/.)
# Triggers/inputs: Reads the gitignored step markers .workflow/specs/NNN-slug/.step and .workflow/initiatives/NNN-slug/.step (formats owned by status-transition.sh and initiative-transition.sh: `step: "<node>"`, `updated_at: "<UTC>"`,
#   `seq: <n>`, optional `blocked_from`; "newest" is the highest seq, by lib/workflow-paths.sh wf_marker_order_key, and a marker
#   without seq, written before seq existed, is older than any with it and ordered among its kind by updated_at) and the spec.md and initiative.md frontmatter `status`, all from the spec checkout that holds the path (lib/workflow-paths.sh
#   wf_project_root: the main checkout or a spec worktree; a path in an agent worktree counts as the checkout the worktree sits in),
#   because gitignored state exists only there, not in agent worktrees. Needs mikefarah yq v4 only for Tier A checks and --proposed.
# Outputs/handoff: exit 0 allow (reason on stdout); exit 2 deny (reason on stderr); exit 1 usage or environment error (adapters should treat it as deny).
#   Host adapters translate this to their decision format.
# Called by: hooks/workflow-write-guard.sh (Claude) and hooks/codex-write-guard.sh (Codex), once per path, every class;
#   phase modules call it directly before writing on hosts without write hooks (advisory there).
# Notes: Accident prevention only. Bash writes bypass Write/Edit hooks; hard limits come from the permission deny rules Edit(.workflow/specs/*/.step) and Edit(.workflow/initiatives/*/.step).
# Sources: first-party.

set -euo pipefail

# shellcheck source=../../../lib/workflow-paths.sh
. "$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../../lib/workflow-paths.sh"

PROG=check-write.sh
# spec.md writers by step: 0.1.6/0.3.19/0.5.1/5.1 (the core spec steps), 0.1.4 (creation), 0.3.17 (deferred[]),
# 1.1 and 3.1 (baseline_revision: full path at 1.1, light path at 3.1), 3.14 (Known gaps, deferred[]),
# 4.6 (followup_review_recommended), 5.3 (provisional capability ids rewritten),
# 0.3.20 and 2.5 (budget written with tasks.md),
# 5.9 (a backlog item moved to the deferred shelf adds to deferred[]).
SPEC_STEPS="0.1.4 0.1.6 0.3.17 0.3.19 0.3.20 0.5.1 1.1 2.5 3.1 3.14 4.6 5.1 5.3 5.9"
TASKS_STEPS="2.5 0.3.20"
BACKLOG_STEPS="00.26 5.9"                         # work-backlog items (origin spec's .step)
BACKLOG_SEED_STEP="0.1.4"                         # newest .step of any spec (new spec seeded from an item)
# A done spec's step can no longer change, so its list takes no step: it takes one appended open line, checked against this template.
BACKLOG_TEMPLATE="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../assets/work-backlog.md"
INITIATIVE_STEPS="6.1 6.7 6.9"                    # initiative.md: entry, slice planning, slice emission (the initiative's own .step)
GLOSSARY_STEPS="0.2.3 0.3.15 0.4.3 5.3 6.6"       # the term gates (6.6 is the initiative one) and sign-off
TIER_A_STEPS="0.3.7 5.3 5.7"                     # every other Tier A path (rules.md, capabilities.md, decisions/**)
PROFILE_EDIT_STEPS="5.3"                          # an existing work profile file
PROFILE_TODO_STEPS="3.3 3.4 3.5"                  # an existing profile whose Toolchain block still has a TODO: value (run-toolchain.sh refuses it)
PROFILE_CREATE_STEPS="00.19 5.3"                  # a new work profile file (00.19 in-flow, 5.3 approved proposal)
REVIEW_LESSONS_STEPS="5.7"                        # the review-lessons file: only the retrospective records a lesson

die() { printf '%s: %s\n' "$PROG" "$1" >&2; exit 1; }
allow() { printf 'allow: %s\n' "$1"; exit 0; }
deny() { printf 'deny: %s\n' "$1" >&2; exit 2; }

usage() {
  echo "usage: check-write.sh --cwd <dir> --path <target> [--agent <id>] [--proposed <file>]" >&2
  exit 1
}

# in_list <word> "<space-separated list>"
in_list() {
  local w
  # shellcheck disable=SC2086 # split the list on purpose
  for w in $2; do [[ "$w" == "$1" ]] && return 0; done
  return 1
}

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

require_yq() {
  command -v yq >/dev/null 2>&1 || die "yq not found on PATH; install mikefarah yq v4 (the Python yq has different flags)"
  yq --version 2>/dev/null | grep -q 'mikefarah' || die "yq on PATH is not mikefarah yq v4 (the Python yq has different flags)"
}

# Lexically normalise an absolute path: drop empty and '.' segments, resolve '..'.
lex_norm() {
  local IFS=/ seg out=()
  set -f
  # shellcheck disable=SC2086 # split on '/' on purpose
  set -- $1
  set +f
  for seg in "$@"; do
    case "$seg" in
      ''|.) ;;
      ..) [[ ${#out[@]} -gt 0 ]] && unset 'out[${#out[@]}-1]' ;;
      *) out+=("$seg") ;;
    esac
  done
  if [[ ${#out[@]} -eq 0 ]]; then printf '/\n'; else printf '/%s\n' "${out[*]}"; fi
}

# Canonical absolute path: symlinks resolved in the longest existing ancestor (e.g. /tmp -> /private/tmp).
canon() {
  local p=$1 rest="" base
  while [[ ! -d "$p" ]]; do
    base=$(basename "$p")
    rest="/$base$rest"
    p=$(dirname "$p")
  done
  p=$(cd -P "$p" && pwd)
  [[ "$p" == "/" ]] && p=""
  printf '%s%s\n' "$p" "$rest"
}

# Nearest existing directory at or above a path.
existing_dir() {
  local p=$1
  while [[ ! -d "$p" ]]; do p=$(dirname "$p"); done
  printf '%s\n' "$p"
}

# toolchain_has_todo FILE : true when FILE's `## Toolchain` yaml block has a key whose value starts with `TODO:`.
toolchain_has_todo() {
  awk '
    /^## / { insec = ($0 ~ /^## Toolchain[[:space:]]*$/); inblock = 0; next }
    insec && /^```yaml/ { inblock = 1; next }
    insec && inblock && /^```/ { inblock = 0; insec = 0; next }
    inblock && /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*:[[:space:]]*["'"'"']?[[:space:]]*TODO:/ { found = 1; exit }
    END { exit !found }' "$1"
}

# outside_toolchain FILE : print FILE without its `## Toolchain` section (the heading through the line before the next `## `).
outside_toolchain() {
  awk '/^## / { insec = ($0 ~ /^## Toolchain[[:space:]]*$/) } !insec' "$1"
}

marker_get() {
  local file=$1 key=$2
  [[ -f "$file" ]] || return 0
  head -1 <<<"$(sed -n "s/^${key}:[[:space:]]*\"\{0,1\}\([^\"]*\)\"\{0,1\}[[:space:]]*$/\1/p" "$file")"
}

# frontmatter_status SPEC_MD : print the `status:` value of SPEC_MD's frontmatter, without quotes or a trailing comment;
# empty when the key is missing. awk, not yq, because the backlog rule runs before yq is required.
frontmatter_status() {
  awk '
    NR == 1 { if ($0 !~ /^---[[:space:]]*$/) exit; next }
    /^---[[:space:]]*$/ { exit }
    /^status:/ { sub(/^status:[[:space:]]*/, ""); gsub(/["'"'"']/, ""); sub(/[[:space:]#].*$/, ""); print; exit }' "$1"
}

# backlog_line_pattern : print the template's well-formed backlog line check as an ERE for one bare line. The template's own
# check runs on grep -n output, so its leading line-number match is dropped.
backlog_line_pattern() {
  sed -n "s/.*grep -vE '\(.*\)'\$/\1/p" "$BACKLOG_TEMPLATE" | sed 's/^\^\[0-9\]+:/^/'
}

# done_list_append_problem LIST PROPOSED HEADING LINE_PATTERN : print why PROPOSED is not LIST plus one appended open line that
# matches LINE_PATTERN and is numbered one above the highest B<n> on LIST; print nothing when it is. With LIST absent the
# expected start is HEADING and a blank line, and the line is B1.
done_list_append_problem() {
  local list=$1 proposed=$2 heading=$3 line_pattern=$4
  local current_text highest_number proposed_text kept_text appended_line next_number grep_status
  if [[ -f "$list" ]]; then
    current_text=$(cat "$list") || die "cannot read $list"
    highest_number=$(sed -n 's/^- \[[a-z]*\] B\([0-9][0-9]*\) .*/\1/p' "$list" | sort -n | tail -1) || die "cannot read the B<n> numbers of $list"
  else
    current_text=$heading$'\n'
  fi
  # 10# keeps a number written with a leading zero, such as B08, from being read as octal.
  next_number=$((10#${highest_number:-0} + 1))
  proposed_text=$(cat "$proposed") || die "cannot read $proposed"
  appended_line=${proposed_text##*$'\n'}
  kept_text=${proposed_text%$'\n'*}
  # A proposal with no line break has no list text before its one line, so the kept text is empty; that lets an empty list take its first line.
  [[ "$kept_text" != "$proposed_text" ]] || kept_text=""
  if [[ "$kept_text" != "$current_text" ]]; then
    printf 'the proposed list is not the current list plus one appended line\n'
    return 0
  fi
  if [[ "$appended_line" != "- [open] B$next_number "* ]]; then
    printf 'the appended line is not an open line numbered B%s, one above the highest on the list\n' "$next_number"
    return 0
  fi
  if grep -qE -- "$line_pattern" <<<"$appended_line"; then
    return 0
  else
    grep_status=$?
  fi
  [[ $grep_status -eq 1 ]] || die "cannot apply the line check from $BACKLOG_TEMPLATE"
  printf 'the appended line does not match the line check in the template\n'
}

# ---------------------------------------------------------------- arguments
CWD="" TARGET="" AGENT="" HAVE_AGENT=0 PROPOSED=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --cwd)      [[ $# -ge 2 ]] || usage; CWD=$2; shift 2 ;;
    --path)     [[ $# -ge 2 ]] || usage; TARGET=$2; shift 2 ;;
    --agent)    [[ $# -ge 2 ]] || usage; AGENT=$2; HAVE_AGENT=1; shift 2 ;;
    --proposed) [[ $# -ge 2 ]] || usage; PROPOSED=$2; shift 2 ;;
    -h|--help)  usage ;;
    *)          die "unknown argument: $1" ;;
  esac
done
[[ -n "$CWD" && -n "$TARGET" ]] || usage
[[ -d "$CWD" ]] || die "--cwd is not a directory: $CWD"
if [[ $HAVE_AGENT -eq 1 && -z "$AGENT" ]]; then AGENT="unknown"; fi
if [[ -n "$PROPOSED" && ! -f "$PROPOSED" ]]; then die "--proposed file not found: $PROPOSED"; fi

# ---------------------------------------------------------------- resolve the repo-relative path
CWD=$(cd -P "$CWD" && pwd)
[[ "$TARGET" == /* ]] || TARGET="$CWD/$TARGET"
ABS=$(canon "$(lex_norm "$TARGET")")

TOP=$(git -C "$(existing_dir "$ABS")" rev-parse --show-toplevel 2>/dev/null) \
  || TOP=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null) || TOP=""
[[ -n "$TOP" ]] || allow "not inside a git repository: $ABS"
TOP=$(cd -P "$TOP" && pwd)
case "$ABS" in
  "$TOP"/*) REL=${ABS#"$TOP"/} ;;
  *) allow "outside the project: $ABS" ;;
esac
LC=$(lower "$REL")

# ---------------------------------------------------------------- classify
CLASS=other KIND=""
# Lower-cased guarded roots from lib/workflow-paths.sh. Prefix tests compare whole segments ("$P"/*), so a
# look-alike folder such as specs-x/ beside the real one is not matched.
P_SPECS=$(lower "$WF_SPECS") P_BACKLOG=$(lower "$WF_WORK_BACKLOG") P_SPECS_DONE=$(lower "$WF_SPECS_DONE")
P_PROFILES=$(lower "$WF_PROFILES") P_DECISIONS=$(lower "$WF_DECISIONS")
P_RULES=$(lower "$WF_RULES") P_CAPABILITIES=$(lower "$WF_CAPABILITIES") P_INITIATIVES=$(lower "$WF_INITIATIVES")
P_REVIEW_LESSONS=$(lower "$WF_REVIEW_LESSONS")
SPEC_REST="" INITIATIVE_REST=""
[[ "$LC" != "$P_SPECS"/* ]] || SPEC_REST=${LC#"$P_SPECS"/}
[[ "$LC" != "$P_INITIATIVES"/* ]] || INITIATIVE_REST=${LC#"$P_INITIATIVES"/}
if [[ "$LC" == "$P_SPECS_DONE" || "$LC" == "$P_SPECS_DONE"/* ]]; then
  CLASS=spec KIND=done-folder                # checked first, because a finished spec's own files would otherwise match the spec-folder rules below
elif [[ "$LC" == "$P_BACKLOG" || "$LC" == "$P_BACKLOG"/* ]]; then
  CLASS=spec KIND=backlog                    # checked first: not a spec folder
elif [[ "$SPEC_REST" =~ ^[^/]+/\.step$ ]]; then
  CLASS=spec KIND=marker
elif [[ "$SPEC_REST" =~ ^[^/]+/spec\.md$ ]]; then
  CLASS=spec KIND=spec
elif [[ "$SPEC_REST" =~ ^[^/]+/tasks\.md$ ]]; then
  CLASS=spec KIND=tasks
elif [[ "$SPEC_REST" =~ ^[^/]+/tasks/.+ ]]; then
  CLASS=spec KIND=tasks                      # per-task bodies tasks/Tnn-<slug>.md, same writer rule as tasks.md
elif [[ "$INITIATIVE_REST" =~ ^[^/]+/\.step$ ]]; then
  CLASS=spec KIND=initiative-marker
elif [[ "$INITIATIVE_REST" =~ ^[^/]+/initiative\.md$ ]]; then
  CLASS=spec KIND=initiative
elif [[ "$LC" == "glossary.md" || "$LC" == */glossary.md || "$LC" == "glossary-map.md" || "$LC" == */glossary-map.md ]]; then
  CLASS=tier-a KIND=glossary                 # any depth, so the root glossary and per-context glossaries
elif [[ "$LC" == "$P_PROFILES" || "$LC" == "$P_PROFILES"/* ]]; then
  CLASS=tier-a KIND=profile
elif [[ "$LC" == "$P_REVIEW_LESSONS" ]]; then
  CLASS=tier-a KIND=review-lessons
elif [[ "$LC" == "$P_CAPABILITIES" || "$LC" == "$P_RULES" || "$LC" == "$P_DECISIONS" || "$LC" == "$P_DECISIONS"/* ]]; then
  CLASS=tier-a KIND=tier-a
fi

[[ "$CLASS" != "other" ]] || allow "$REL is not a guarded path"

WHO="main session"
[[ $HAVE_AGENT -eq 1 ]] && WHO="sub-agent ($AGENT)"

# ---------------------------------------------------------------- the Done folder
if [[ "$KIND" == "done-folder" ]]; then
  deny "$REL is in the Done folder $WF_SPECS_DONE/, which holds finished work; no file-tool write changes a finished spec, from any writer. Record a follow-up in a new spec instead."
fi

# ---------------------------------------------------------------- step marker
if [[ "$KIND" == "marker" ]]; then
  deny "$REL is the step marker; only skills/feature-workflow/scripts/status-transition.sh writes it (run: status-transition.sh step $WF_SPECS/<NNN-slug> <node-id>)."
fi

if [[ "$KIND" == "initiative-marker" ]]; then
  deny "$REL is the initiative step marker; only skills/feature-workflow/scripts/initiative-transition.sh writes it (run: initiative-transition.sh step $WF_INITIATIVES/<NNN-slug> <6.x>)."
fi

# ---------------------------------------------------------------- sub-agents
if [[ $HAVE_AGENT -eq 1 ]]; then
  deny "$REL is protected ($CLASS) and the write comes from a $WHO. Only the main session writes spec.md, tasks.md, $WF_WORK_BACKLOG/, initiative.md and Tier A, at approved steps. Return the proposed change (or the discovered-work report) in your output instead."
fi

ROOT=$(wf_project_root "$TOP") || die "cannot locate the spec checkout from $TOP"
ROOT=$(cd -P "$ROOT" && pwd)

# ---------------------------------------------------------------- work-backlog items
if [[ "$KIND" == "backlog" ]]; then
  ITEM=${REL:${#WF_WORK_BACKLOG}+1}
  # A Done spec renamed old_NNN-slug keeps its backlog list under that name, and only the Done folder holds such a spec.
  ORIGIN_NAME='(old_)?[0-9]+-[A-Za-z0-9][A-Za-z0-9._-]*'
  if [[ "$ITEM" =~ ^($ORIGIN_NAME)\.md$ ]]; then
    ORIGIN=${BASH_REMATCH[1]}
    ORIGIN_DIR=$WF_SPECS/$ORIGIN
    [[ "$ORIGIN" != old_* ]] || ORIGIN_DIR=$WF_SPECS_DONE/$ORIGIN
  else
    deny "$REL: the backlog holds one list per spec, $WF_WORK_BACKLOG/<origin NNN-slug>.md, written by the main session at 00.26 or 5.9."
  fi
  STEP=$(marker_get "$ROOT/$ORIGIN_DIR/.step" step)
  if [[ -n "$STEP" ]] && in_list "$STEP" "$BACKLOG_STEPS"; then
    allow "$REL: work-backlog item, main session at step $STEP ($ORIGIN_DIR)"
  fi
  NEW_AT="" NEW_STEP="" NEW_SPEC=""
  for mk in "$ROOT/$WF_SPECS"/*/.step; do
    [[ -f "$mk" ]] || continue
    [[ "$(lower "$(basename "$(dirname "$mk")")")" != "work-backlog" ]] || continue
    at=$(wf_marker_order_key "$mk")
    if [[ -z "$NEW_STEP" || "$at" > "$NEW_AT" ]]; then
      NEW_AT=$at NEW_STEP=$(marker_get "$mk" step) NEW_SPEC="$WF_SPECS/$(basename "$(dirname "$mk")")"
    fi
  done
  if [[ "$NEW_STEP" == "$BACKLOG_SEED_STEP" ]]; then
    allow "$REL: work-backlog item, main session seeding $NEW_SPEC at step 0.1.4"
  fi
  # A done spec sits at the top level until the merge and close moves it into the Done folder.
  ORIGIN_STATUS=""
  for origin_spec_md in "$ROOT/$WF_SPECS/$ORIGIN/spec.md" "$ROOT/$WF_SPECS_DONE/$ORIGIN/spec.md"; do
    if [[ -f "$origin_spec_md" ]]; then
      ORIGIN_STATUS=$(frontmatter_status "$origin_spec_md") || die "cannot read the status of $origin_spec_md"
      break
    fi
  done
  if [[ "$ORIGIN_STATUS" == "done" ]]; then
    APPEND_RULE="the list of a done spec takes only a main-session write that appends one well-formed open line numbered one above the highest B<n> on the list, or creates the list as the template's first line with the spec name, a blank line and one B1 line"
    [[ -n "$PROPOSED" ]] || deny "$REL: origin spec $ORIGIN is done and the write carries no proposed content to check; $APPEND_RULE."
    [[ -f "$BACKLOG_TEMPLATE" ]] || die "backlog template not found: $BACKLOG_TEMPLATE"
    LINE_PATTERN=$(backlog_line_pattern) || die "cannot read the line check in $BACKLOG_TEMPLATE"
    [[ -n "$LINE_PATTERN" ]] || die "no line check found in $BACKLOG_TEMPLATE"
    LIST_HEADING=$(head -1 "$BACKLOG_TEMPLATE") || die "cannot read the first line of $BACKLOG_TEMPLATE"
    LIST_HEADING=${LIST_HEADING/<NNN-slug>/$ORIGIN}
    APPEND_PROBLEM=$(done_list_append_problem "$ABS" "$PROPOSED" "$LIST_HEADING" "$LINE_PATTERN") || die "cannot check the proposed list for $REL"
    [[ -n "$APPEND_PROBLEM" ]] || allow "$REL: one open line appended to the list of done spec $ORIGIN, main session"
    deny "$REL: origin spec $ORIGIN is done and $APPEND_PROBLEM; $APPEND_RULE."
  fi
  deny "$REL: origin spec $ORIGIN_DIR is at step ${STEP:-<none>}; work-backlog lists are written only at 00.26 (a kept item's line) or 5.9 (the sign-off rulings) of the origin spec, or at 0.1.4 of a new spec seeded from the item. Set the step with status-transition.sh step $ORIGIN_DIR 00.26 | 5.9."
fi

# ---------------------------------------------------------------- tasks.md
if [[ "$KIND" == "tasks" ]]; then
  SPEC_NAME=${SPEC_REST%%/*}
  STEP=$(marker_get "$ROOT/$WF_SPECS/$SPEC_NAME/.step" step)
  if [[ -n "$STEP" ]] && in_list "$STEP" "$TASKS_STEPS"; then
    allow "$REL: main session at step $STEP"
  fi
  deny "$REL: current step is ${STEP:-<none>}; tasks.md and the task bodies under tasks/ are created or replaced only at 2.5 or 0.3.20. Change a task record with status-transition.sh set-task $WF_SPECS/$SPEC_NAME <task-id> --status <status> | --work-type <work-type>."
fi

# ---------------------------------------------------------------- spec.md
if [[ "$KIND" == "spec" ]]; then
  SPEC_NAME=${SPEC_REST%%/*}
  MARKER="$ROOT/$WF_SPECS/$SPEC_NAME/.step"
  STEP=$(marker_get "$MARKER" step)
  if [[ -z "$STEP" ]]; then
    deny "$REL: no step marker at $WF_SPECS/$SPEC_NAME/.step. spec.md is written only at $SPEC_STEPS; set the step first with status-transition.sh step $WF_SPECS/$SPEC_NAME <node-id>."
  fi
  if ! in_list "$STEP" "$SPEC_STEPS"; then
    deny "$REL: current step is $STEP; spec.md is written only at $SPEC_STEPS (single writer, 0.1.4). Status changes go through status-transition.sh, never Write/Edit."
  fi
  if [[ -n "$PROPOSED" ]]; then
    require_yq
    NEW_STATUS=$(yq --front-matter=extract '.status // ""' "$PROPOSED" 2>/dev/null) \
      || deny "$REL: cannot read the frontmatter of the proposed content; spec.md must keep valid frontmatter."
    NEW_COND=$(yq --front-matter=extract '.blocked_condition // ""' "$PROPOSED")
    if [[ -f "$ABS" ]]; then
      OLD_STATUS=$(yq --front-matter=extract '.status // ""' "$ABS" 2>/dev/null) || OLD_STATUS=""
      OLD_COND=$(yq --front-matter=extract '.blocked_condition // ""' "$ABS" 2>/dev/null) || OLD_COND=""
    else
      OLD_STATUS=draft OLD_COND=""
    fi
    if [[ "$NEW_STATUS" != "$OLD_STATUS" || "$NEW_COND" != "$OLD_COND" ]]; then
      deny "$REL: this write changes status or blocked_condition ('$OLD_STATUS' -> '$NEW_STATUS'). Status changes go only through status-transition.sh status $WF_SPECS/$SPEC_NAME <status>."
    fi
  fi
  allow "$REL: main session at step $STEP"
fi

# ---------------------------------------------------------------- initiative.md
if [[ "$KIND" == "initiative" ]]; then
  # Cut the folder name from the path as written so it keeps its case: the lower-cased copy would miss the real .step on a case-sensitive file system.
  INITIATIVE_NAME=${REL:${#WF_INITIATIVES}+1}
  INITIATIVE_NAME=${INITIATIVE_NAME%%/*}
  INITIATIVE_DIR="$WF_INITIATIVES/$INITIATIVE_NAME"
  STEP=$(marker_get "$ROOT/$INITIATIVE_DIR/.step" step)
  if [[ -n "$STEP" ]] && in_list "$STEP" "$INITIATIVE_STEPS"; then
    allow "$REL: main session at step $STEP"
  fi
  deny "$REL: the initiative is at step ${STEP:-<none>}; initiative.md is written only at $INITIATIVE_STEPS. Set the step first with initiative-transition.sh step $INITIATIVE_DIR <6.x>; status, slice records and merge_pr change only through initiative-transition.sh, never Write/Edit."
fi

# ---------------------------------------------------------------- Tier A
require_yq
# A feature is in flight while a spec is not done or an initiative is not done; the newest step marker among them decides.
IN_FLIGHT=0 BEST_AT="" BEST_STEP="" BEST_DIR=""
for spec in "$ROOT/$WF_SPECS"/*/spec.md; do
  [[ -f "$spec" ]] || continue
  [[ "$(lower "$(basename "$(dirname "$spec")")")" != "work-backlog" ]] || continue   # not a spec folder
  status=$(yq --front-matter=extract '.status // ""' "$spec" 2>/dev/null) || status="unreadable"
  [[ "$status" == "done" ]] && continue
  IN_FLIGHT=1
  dir=$(dirname "$spec")
  at=$(wf_marker_order_key "$dir/.step")
  st=$(marker_get "$dir/.step" step)
  [[ -n "$st" ]] || continue
  if [[ -z "$BEST_STEP" || "$at" > "$BEST_AT" ]]; then
    BEST_AT=$at BEST_STEP=$st BEST_DIR="$WF_SPECS/$(basename "$dir")"
  fi
done
# The marker, not initiative.md, marks an initiative in flight: initiative.md lives on the initiative branch, while the
# gitignored marker stays in its checkout whichever branch is checked out.
for mk in "$ROOT/$WF_INITIATIVES"/*/.step; do
  [[ -f "$mk" ]] || continue
  dir=$(dirname "$mk")
  if [[ -f "$dir/initiative.md" ]]; then
    status=$(yq --front-matter=extract '.status // ""' "$dir/initiative.md" 2>/dev/null) || status="unreadable"
    [[ "$status" == "done" ]] && continue
  fi
  IN_FLIGHT=1
  at=$(wf_marker_order_key "$mk")
  st=$(marker_get "$mk" step)
  [[ -n "$st" ]] || continue
  if [[ -z "$BEST_STEP" || "$at" > "$BEST_AT" ]]; then
    BEST_AT=$at BEST_STEP=$st BEST_DIR="$WF_INITIATIVES/$(basename "$dir")"
  fi
done

if [[ $IN_FLIGHT -eq 0 && "$KIND" == "review-lessons" ]]; then
  # Lessons come only out of a feature's retrospective, so with nothing in flight there is no step that may record one.
  deny "$REL is written only at $REVIEW_LESSONS_STEPS, the retrospective of a feature in flight, and no feature is in flight."
fi
[[ $IN_FLIGHT -eq 1 ]] || allow "$REL: Tier A, main session, no feature in flight"

case "$KIND" in
  glossary) STEPS=$GLOSSARY_STEPS WHAT="Glossary files are" ;;
  review-lessons) STEPS=$REVIEW_LESSONS_STEPS WHAT="The review-lessons file is" ;;
  profile)
    if [[ -e "$ABS" ]]; then STEPS=$PROFILE_EDIT_STEPS WHAT="An existing profile is"
    else STEPS=$PROFILE_CREATE_STEPS WHAT="A new profile is"; fi ;;
  *)        STEPS=$TIER_A_STEPS WHAT="Tier A is" ;;
esac
if [[ -z "$BEST_STEP" ]]; then
  deny "$REL is Tier A and a feature is in flight, but no in-flight spec has a step marker. $WHAT written only at $STEPS: set the step with status-transition.sh step $WF_SPECS/<NNN-slug> <node-id>, or propose the change in $WF_SPECS/<NNN-slug>/proposals.md for approval at 5.3."
fi
if in_list "$BEST_STEP" "$STEPS"; then
  allow "$REL: Tier A ($KIND), main session at step $BEST_STEP ($BEST_DIR)"
fi
if [[ "$KIND" == profile && -f "$ABS" ]] && in_list "$BEST_STEP" "$PROFILE_TODO_STEPS" && toolchain_has_todo "$ABS"; then
  # The exception exists only to fill the refused command, so the rest of the profile stays a 5.3 change.
  if [[ -z "$PROPOSED" || "$(outside_toolchain "$ABS")" == "$(outside_toolchain "$PROPOSED")" ]]; then
    allow "$REL: profile with a TODO: toolchain value, main session at step $BEST_STEP ($BEST_DIR); fill in the command run-toolchain.sh refused"
  fi
  deny "$REL is Tier A; at step $BEST_STEP only its ## Toolchain section may change, to fill the TODO: value run-toolchain.sh refused. Make that edit alone, and record any other change as a 5.2 proposal in $BEST_DIR/proposals.md for approval at sign-off (5.5)."
fi
REDIRECT="Record the change as a 5.2 proposal in $BEST_DIR/proposals.md for approval at sign-off (5.5) instead."
if [[ "$BEST_DIR" == "$WF_INITIATIVES"/* ]]; then
  if [[ "$KIND" == "glossary" ]]; then
    REDIRECT="A new or conflicting term waits for the initiative's term gate: initiative-transition.sh step $BEST_DIR 6.6, then the domain-modeling skill."
  else
    REDIRECT="Record the change as a 5.2 proposal in the proposals.md of a spec for approval at sign-off (5.5) instead."
  fi
fi
deny "$REL is Tier A; current step is $BEST_STEP ($BEST_DIR). $WHAT written only at $STEPS. $REDIRECT"

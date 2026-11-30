#!/usr/bin/env bash
# File: Hook (Codex adapter): the workflow write guard and the worktree check for Codex's `apply_patch` tool.
# Goals:
#   - Codex sends a file edit as `apply_patch` with the patch text in tool_input.command, not a file_path (verified on 0.155.1), so the
#     Claude guard (workflow-write-guard.sh) would see no path and allow. This adapter splits the patch into its paths and runs, for each
#     path, skills/feature-workflow/scripts/check-write.sh once, covering every path class: the same call the Claude guard makes.
#   - Deny the whole patch when any path is denied. Codex applies a PreToolUse deny, and deny wins over an allow from another hook (verified on 0.155.1).
# Behaviour:
#   - tool_name other than apply_patch: exit 0, no output. No skills/feature-workflow next to this hooks folder: exit 0 (workflow not installed).
#   - Paths: `*** Add File:`, `*** Update File:`, `*** Delete File:` and `*** Move to:` (parsed by the sourced _codex-patch.sh). Each is checked
#     as given; relative paths resolve against the payload `cwd` (Codex has no project-dir variable).
#   - --agent = agent_type (else agent_id) only when the payload carries agent_id: Codex adds agent_id/agent_type only inside a sub-agent.
#   - .workflow/specs/*/spec.md (status and blocked_condition change only through status-transition.sh):
#       Add File: the `+` lines are the proposed content, passed as check-write.sh --proposed (a new spec.md must say status: draft).
#       Update File: the hunks are not applied. Instead the `-` and `+` lines of top-level `status:` / `blocked_condition:` keys are compared;
#       any difference denies. Conservative: a body line that starts with `status:` and is edited also denies.
#       Either, when its lines cannot be read out of the patch: deny, fail closed, without asking check-write.sh.
#   - .workflow/specs/work-backlog/** (a done spec's list takes only one appended line, judged on the proposed content):
#       Add File: the `+` lines; Update File without `*** Move to:`: the hunks applied to the current file (codex_patch_apply). Either is
#       passed as check-write.sh --proposed. A Delete, a Move, or hunks that do not apply exactly pass no proposed content, which
#       check-write.sh denies for a done spec's list and does not need for any other.
#   - Worktree confinement, sub-agents only: the worktree is named by the spawn task_name, read from the session_meta agent_path on the
#     first line of the payload transcript_path (as post-implementation-audit.sh reads it from agent_transcript_path). When the name is
#     s<NNN>_... and .workflow/.worktrees/<task_name> exists in the spec checkout, every path is also checked by
#     skills/feature-workflow/scripts/check-worktree-scope.sh: a path inside the spec or main checkout but outside that worktree is denied,
#     except the agent's own result file under the spec's artifacts/, which the task_name names. No
#     session_meta agent_path in the transcript (unverified on 0.155.1 for PreToolUse; SubagentStart's transcript_path was seen to be the
#     sub-agent's own rollout) or no such worktree: no confinement.
#   - check-write.sh exit 0 for every path: allow (no output). Exit 2: deny with every denied path's reason. Any other exit, an
#     unparsable payload, a missing or unparsable patch: deny, fail closed.
#   - jq missing, or any failure before a decision: a static, hand-written deny JSON and exit 0 (as workflow-write-guard.sh does).
# Outputs/handoff: stdout is nothing or exactly one deny JSON (same shape as Claude's; verified on Codex):
#   {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"..."}}. Exit code always 0.
# Wiring: codex-hooks.template.json (written to <target>/.codex/hooks.json by install.sh): PreToolUse, matcher "apply_patch".
# Notes: Accident prevention only, as on Claude. Shell writes do not reach this hook.
#   .workflow/specs/*/.step has no Codex hard limit, so this guard is its only file-tool protection.
# Sources: first-party; check-write.sh CLI; workflow-write-guard.sh (fail-closed pattern).
# Requires: bash 3.2+, jq, awk; check-write.sh needs mikefarah yq v4 for Tier A and --proposed.

set -euo pipefail

DECIDED=0
TMP=""

deny_static_nojq() {
  printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"codex write guard error (denying, fail closed): jq not found; install jq to write files in this project"}}'
}
deny_static_error() {
  printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"codex write guard error (denying, fail closed): the guard failed before reaching a decision"}}'
}
deny_json() {
  DECIDED=1
  jq -cn --arg r "$1" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}' 2>/dev/null \
    || deny_static_error
  exit 0
}
# shellcheck disable=SC2329 # invoked by the EXIT trap
on_exit() {
  local rc=$?
  [ -z "$TMP" ] || rm -rf "$TMP"
  if [ "$rc" -ne 0 ] && [ "$DECIDED" -eq 0 ]; then
    DECIDED=1
    deny_static_error
    exit 0
  fi
}
trap on_exit EXIT

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
script=$here/../skills/feature-workflow/scripts/check-write.sh
[ -f "$script" ] || exit 0
# shellcheck source=_codex-patch.sh
source "$here/_codex-patch.sh"
# shellcheck source=../lib/workflow-paths.sh
. "$(cd -P "$here" && pwd)/../lib/workflow-paths.sh"

input=$(cat)
if ! command -v jq >/dev/null 2>&1; then
  DECIDED=1
  deny_static_nojq
  exit 0
fi
jq -e 'type == "object"' <<<"$input" >/dev/null 2>&1 || deny_json "codex write guard: unparsable hook payload; denying (fail closed)"
[ "$(jq -r '.tool_name // "" | strings' <<<"$input")" = apply_patch ] || exit 0

cwd=$(jq -r '.cwd // "" | strings' <<<"$input")
[ -n "$cwd" ] && [ -d "$cwd" ] || cwd=$PWD
agent_id=$(jq -r '.agent_id // "" | strings' <<<"$input")
agent_type=$(jq -r '.agent_type // "" | strings' <<<"$input")

TMP=$(mktemp -d "${TMPDIR:-/tmp}/codex-write-guard.XXXXXX")
codex_patch_text <<<"$input" >"$TMP/patch" \
  || deny_json "codex write guard: apply_patch payload has no patch text in tool_input.command; denying (fail closed)"
codex_patch_paths "$TMP/patch" >"$TMP/paths" 2>"$TMP/perr" \
  || deny_json "codex write guard: $(tr '\n' ' ' <"$TMP/perr" | sed 's/ *$//'); denying (fail closed)"

is_spec_md() {
  local l
  l=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  local specs_re
  specs_re=$(printf '%s' "$WF_SPECS" | tr '[:upper:]' '[:lower:]' | sed 's/[.]/\\./g')
  is_backlog_path "$1" && return 1
  grep -Eq "(^|/)$specs_re/[^/]+/spec\\.md\$" <<<"$l"
}

# is_backlog_path PATH : succeed when PATH lies under the work-backlog folder (case-insensitive, relative or absolute).
is_backlog_path() {
  local path_lower backlog_lower
  path_lower=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  backlog_lower=$(printf '%s' "$WF_WORK_BACKLOG" | tr '[:upper:]' '[:lower:]')
  case "$path_lower" in */"$backlog_lower"/* | "$backlog_lower"/*) return 0 ;; esac
  return 1
}

# section_is_moved INDEX : succeed when file section INDEX of the patch carries a `*** Move to:` line.
section_is_moved() {
  awk -F '\t' -v want="$1" '$1 == want && $2 == "move" { found = 1 } END { exit !found }' "$TMP/paths"
}

# status_keys <sign> : the top-level status/blocked_condition lines of one sign (- or +) in $TMP/body, sorted.
status_keys() {
  sed -nE "s/^[$1](status|blocked_condition)[[:space:]]*:/\\1:/p" "$TMP/body" | sed 's/[[:space:]]*$//' | LC_ALL=C sort
}

# Worktree name for a sub-agent: the last segment of the session_meta agent_path, when it is an orchestrator name s<NNN>_...
wt_name=""
if [ -n "$agent_id" ]; then
  transcript=$(jq -r '.transcript_path // "" | strings' <<<"$input")
  if [ -n "$transcript" ] && [ -f "$transcript" ]; then
    agent_path=$(head -n 1 "$transcript" | jq -r 'select(type == "object" and .type == "session_meta") | .payload
      | (.agent_path // .source.subagent.thread_spawn.agent_path // "") | strings' 2>/dev/null || true)
    wt_name=${agent_path##*/}
    [[ "$wt_name" =~ ^s[0-9]+_[a-z0-9_]+$ ]] || wt_name=""
  fi
fi
scope=$here/../skills/feature-workflow/scripts/check-worktree-scope.sh

# Callers run these helpers from `if`, `&&` or `||`, where set -e is off, so each step checks its own result. They also must not
#   exit on a failure: an exit inside a `>file` redirect would send the EXIT trap's deny JSON into that file and the hook would allow.

# read_section_body INDEX : write the hunk lines of file section INDEX of the patch to $TMP/body; fail when they cannot be read.
read_section_body() {
  codex_patch_body "$TMP/patch" "$1" >"$TMP/body" || return 1
}

# added_content INDEX : write the content Add File section INDEX creates (its `+` lines) to $TMP/proposed.<INDEX>; fail when that
#   content cannot be built.
added_content() {
  read_section_body "$1" || return 1
  sed -n 's/^+//p' "$TMP/body" >"$TMP/proposed.$1" || return 1
}

# backlog_proposed INDEX OP PATH : write the backlog list as file section INDEX would leave it to $TMP/proposed.<INDEX>; fail when
#   that content cannot be built, so check-write.sh gets no proposed content and denies the write when the list belongs to a done spec.
backlog_proposed() {
  local idx=$1 op=$2 path=$3 abs_path
  case "$path" in /*) abs_path=$path ;; *) abs_path=$cwd/$path ;; esac
  case "$op" in
    add) added_content "$idx" || return 1 ;;
    update)
      # A moved list leaves its old path empty, which no done spec's list may become, whatever the hunks add.
      ! section_is_moved "$idx" || return 1
      [ -f "$abs_path" ] || return 1
      read_section_body "$idx" || return 1
      codex_patch_apply "$TMP/body" "$abs_path" >"$TMP/proposed.$idx" || return 1 ;;
    *) return 1 ;;
  esac
}

reasons=()
while IFS=$'\t' read -r idx op path; do
  [ -n "$path" ] || continue
  proposed=""
  if is_spec_md "$path"; then
    if [ "$op" = add ]; then
      added_content "$idx" || deny_json "codex write guard: cannot build the content the patch proposes for $path; denying (fail closed)"
      proposed=$TMP/proposed.$idx
    elif [ "$op" = update ]; then
      read_section_body "$idx" || deny_json "codex write guard: cannot read the hunks the patch makes to $path; denying (fail closed)"
      removed_status_keys=$(status_keys -) || deny_json "codex write guard: cannot read the status lines the patch removes from $path; denying (fail closed)"
      added_status_keys=$(status_keys +) || deny_json "codex write guard: cannot read the status lines the patch adds to $path; denying (fail closed)"
      if [ "$removed_status_keys" != "$added_status_keys" ]; then
        reasons+=("$path: the patch changes status or blocked_condition; only status-transition.sh may change them (use status-transition.sh, then patch the rest)")
        continue
      fi
    fi
  elif is_backlog_path "$path"; then
    backlog_proposed "$idx" "$op" "$path" && proposed=$TMP/proposed.$idx
  fi
  if [ -n "$wt_name" ] && [ -f "$scope" ]; then
    rc=0
    bash "$scope" --cwd "$cwd" --worktree-name "$wt_name" --path "$path" >/dev/null 2>"$TMP/err" || rc=$?
    if [ "$rc" -ne 0 ]; then
      reason=$(tr '\n' ' ' <"$TMP/err" | sed 's/ *$//')
      [ -n "$reason" ] || reason="check-worktree-scope.sh exited $rc"
      [ "$rc" -eq 2 ] || reason="write guard error (denying, fail closed): $reason"
      reasons+=("$path: $reason")
      continue
    fi
  fi
  args=(--cwd "$cwd" --path "$path")
  [ -z "$agent_id" ] || args+=(--agent "${agent_type:-$agent_id}")
  [ -z "$proposed" ] || args+=(--proposed "$proposed")
  rc=0
  "$script" "${args[@]}" >/dev/null 2>"$TMP/err" || rc=$?
  [ "$rc" -ne 0 ] || continue
  reason=$(tr '\n' ' ' <"$TMP/err" | sed 's/ *$//')
  [ -n "$reason" ] || reason="check-write.sh exited $rc"
  [ "$rc" -eq 2 ] || reason="write guard error (denying, fail closed): $reason"
  reasons+=("$path: $reason")
done <"$TMP/paths"

[ "${#reasons[@]}" -eq 0 ] && exit 0
joined=$(printf '%s; ' "${reasons[@]}")
deny_json "apply_patch denied: ${joined%; }"

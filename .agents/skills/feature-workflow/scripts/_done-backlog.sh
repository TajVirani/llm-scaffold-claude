#!/usr/bin/env bash
# File: Sourced helper (not a hook, not executable on its own): the backlog rule for a done spec, sourced by check-write.sh.
# Purpose: A done spec's step can no longer change, so the step rules for .workflow/specs/work-backlog/<NNN-slug>.md cannot
#   let a late line onto its list. This file holds the check that does: the list takes one appended, well-formed open line
#   numbered one above the highest B<n>, or is created as the template's first line, a blank line and one B1 line.
#   Kept apart from check-write.sh so that script stays short; the verdicts and messages are check-write.sh's own.
# Usage: source it from check-write.sh; die, allow and deny must exist before done_spec_list_verdict runs. Then
#   done_spec_list_verdict ROOT ORIGIN ABS REL PROPOSED
#                                      when origin spec ORIGIN's spec.md status is done, allow or deny the write of the list
#                                      at ABS (shown as REL) with the proposed content in file PROPOSED (both exit); return 0
#                                      when it is not done, so the caller's own rules decide. ROOT is the spec checkout. Run it
#                                      in the current shell, never in $(...). Reads WF_SPECS and WF_SPECS_DONE from
#                                      lib/workflow-paths.sh, which check-write.sh sources first, and finds the template
#                                      ../assets/work-backlog.md from this file's own folder.
#   frontmatter_status SPEC_MD         stdout the unquoted `status:` value of SPEC_MD's frontmatter, or nothing.
#   backlog_line_pattern TEMPLATE      stdout TEMPLATE's line check as an ERE for one bare line.
#   done_list_append_problem LIST PROPOSED HEADING LINE_PATTERN TEMPLATE
#                                      stdout why PROPOSED is not LIST plus one valid appended line; nothing when it is.
# Exit: the functions use check-write.sh's codes: allow exits 0, deny exits 2, die exits 1 on a read error.
# Sources: first-party.

# frontmatter_status SPEC_MD : print the `status:` value of SPEC_MD's frontmatter, without quotes or a trailing comment;
# empty when the key is missing. awk, not yq, because the backlog rule runs before yq is required.
frontmatter_status() {
  awk '
    NR == 1 { if ($0 !~ /^---[[:space:]]*$/) exit; next }
    /^---[[:space:]]*$/ { exit }
    /^status:/ { sub(/^status:[[:space:]]*/, ""); gsub(/["'"'"']/, ""); sub(/[[:space:]#].*$/, ""); print; exit }' "$1"
}

# backlog_line_pattern TEMPLATE : print TEMPLATE's well-formed backlog line check as an ERE for one bare line. The template's
# own check runs on grep -n output, so its leading line-number match is dropped.
backlog_line_pattern() {
  sed -n "s/.*grep -vE '\(.*\)'\$/\1/p" "$1" | sed 's/^\^\[0-9\]+:/^/'
}

# done_list_append_problem LIST PROPOSED HEADING LINE_PATTERN TEMPLATE : print why PROPOSED is not LIST plus one appended open
# line that matches LINE_PATTERN, read from TEMPLATE, and is numbered one above the highest B<n> on LIST; print nothing when
# it is. With LIST absent the expected start is HEADING and a blank line, and the line is B1.
done_list_append_problem() {
  local list=$1 proposed=$2 heading=$3 line_pattern=$4 template=$5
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
  # grep exits 1 for no match and 2 for a bad pattern or a read error. Only 1 means the line is wrong, so any other status must stop the check with die, not deny the write.
  if grep -qE -- "$line_pattern" <<<"$appended_line"; then
    return 0
  else
    grep_status=$?
  fi
  [[ $grep_status -eq 1 ]] || die "cannot apply the line check from $template"
  printf 'the appended line does not match the line check in the template\n'
}

# done_spec_list_verdict ROOT ORIGIN ABS REL PROPOSED : allow or deny a write to the backlog list ABS of origin spec ORIGIN
# when that spec is done; return when it is not, so the step rules decide.
done_spec_list_verdict() {
  local root=$1 origin=$2 list_path=$3 list_rel=$4 proposed=$5
  local origin_status="" origin_spec_md append_rule scripts_dir backlog_template line_pattern list_heading append_problem
  # A done spec sits at the top level until the merge and close moves it into the Done folder.
  for origin_spec_md in "$root/$WF_SPECS/$origin/spec.md" "$root/$WF_SPECS_DONE/$origin/spec.md"; do
    if [[ -f "$origin_spec_md" ]]; then
      origin_status=$(frontmatter_status "$origin_spec_md") || die "cannot read the status of $origin_spec_md"
      break
    fi
  done
  [[ "$origin_status" == "done" ]] || return 0
  append_rule="the list of a done spec takes only a main-session write that appends one well-formed open line numbered one above the highest B<n> on the list, or creates the list as the template's first line with the spec name, a blank line and one B1 line"
  [[ -n "$proposed" ]] || deny "$list_rel: origin spec $origin is done and the write carries no proposed content to check; $append_rule."
  # cd -P follows the .claude/ symlinks into .agents/, where the template sits beside this skill's scripts.
  scripts_dir=$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd) || die "cannot locate the folder of ${BASH_SOURCE[0]}"
  backlog_template=$scripts_dir/../assets/work-backlog.md
  [[ -f "$backlog_template" ]] || die "backlog template not found: $backlog_template"
  line_pattern=$(backlog_line_pattern "$backlog_template") || die "cannot read the line check in $backlog_template"
  [[ -n "$line_pattern" ]] || die "no line check found in $backlog_template"
  list_heading=$(head -1 "$backlog_template") || die "cannot read the first line of $backlog_template"
  list_heading=${list_heading/<NNN-slug>/$origin}
  append_problem=$(done_list_append_problem "$list_path" "$proposed" "$list_heading" "$line_pattern" "$backlog_template") || die "cannot check the proposed list for $list_rel"
  [[ -n "$append_problem" ]] || allow "$list_rel: one open line appended to the list of done spec $origin, main session"
  deny "$list_rel: origin spec $origin is done and $append_problem; $append_rule."
}

#!/usr/bin/env bash
# update-agent.sh: show or change the model and effort of the agents and skills.
#
# Show (a tab-separated table: type, name, model, effort and what it does):
#   ./update-agent.sh                                  all agents, then all skills
#   ./update-agent.sh --list-all-agents
#   ./update-agent.sh --list-all-skills
#   ./update-agent.sh --list-agents "creative-director,producer"
#   ./update-agent.sh --list-skills "code-review,create-architecture"
#
# Change (prints a table of what changed, old -> new):
#   ./update-agent.sh agents --update "creative-director,producer" --model opus --effort high
#   ./update-agent.sh skills --update "code-review" --model sonnet
#   ./update-agent.sh agents --reset-all
#   ./update-agent.sh skills --reset-all
#   ./update-agent.sh all --reset
#   ./update-agent.sh all --reset-effort-only          the models stay; also: agents, skills
#   ./update-agent.sh all --reset-model-only           the efforts stay; also: agents, skills
#
# --model   opus, sonnet, haiku, fable, inherit, or a full ID such as claude-opus-5-6
# --effort  low, medium, high, xhigh, max, or inherit
# Leave one of them out and it stays as it is. --reset and --reset-all set both
# to inherit; the -only switches set just the one they name.
#
# inherit means the file pins nothing. Model: the session's. Effort: the
# session's too, or, on a model other than the session's, the level saved for
# that model (modelSettings in .claude/settings.json) or its default.
#
# Write skill names without the slash. If any name is wrong, nothing is changed.
# A skill's model is used when you type /skill-name, not when Claude starts the
# skill itself: see .claude/docs/model-tiers.md.
#
# In the UE-only template it also records the change in tools/ue/model-pins.tsv,
# so the next upstream sync keeps it, and refreshes the docs that name a tier.
# Nothing is staged or committed.
#
# Exit: 0 done; 1 a wrong name or option, or a file that could not be written.
set -uo pipefail
export LC_ALL=C
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

PINS=tools/ue/model-pins.tsv
TTY=0; WIDTH=0
if [ -t 1 ]; then TTY=1; WIDTH="$(stty size 2>/dev/null < /dev/tty | cut -d' ' -f2)"; fi

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
usage() { awk 'NR == 1 { next } !/^#/ { exit } { sub(/^# ?/, ""); print }' "${BASH_SOURCE[0]##*/}"; }

# --- The agents and skills there are, by name --------------------------------------
declare -A FILE=()
AGENTS=(); SKILLS=()
shopt -s nullglob
for f in .claude/agents/*.md; do n="${f##*/}"; n="${n%.md}"; AGENTS+=("$n"); FILE["agent/$n"]="$f"; done
for f in .claude/skills/*/SKILL.md; do n="${f%/SKILL.md}"; n="${n##*/}"; SKILLS+=("$n"); FILE["skill/$n"]="$f"; done
[ "${#FILE[@]}" -gt 0 ] || die "no agents or skills under $PWD/.claude"

# Print "type<TAB>name<TAB>model<TAB>effort<TAB>description" for each file, from
# its opening --- block. A model: or effort: line that is not there prints as
# inherit, which is what it means.
read_pins() {
  [ $# -gt 0 ] || return 0
  awk '
    # A YAML value as plain text on one line: quoted, bare, or a > or | block.
    function plain(s, q) {
      gsub(/[[:space:]]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); sub(/^[>|][-+0-9]* /, "", s)
      q = substr(s, 1, 1)
      if (length(s) < 2 || q != substr(s, length(s))) return s
      if (q == "\"") { s = substr(s, 2, length(s) - 2); gsub(/\\"/, "\"", s) }
      else if (q == "\047") { s = substr(s, 2, length(s) - 2); gsub(/\047\047/, "\047", s) }
      return s
    }
    function flush() { if (type != "") printf "%s\t%s\t%s\t%s\t%s\n", type, name, model, effort, plain(what) }
    FNR == 1 {
      flush()
      k = split(FILENAME, part, "/")
      if (part[k] == "SKILL.md") { type = "skill"; name = part[k - 1] }
      else { type = "agent"; name = part[k]; sub(/\.md$/, "", name) }
      model = effort = "inherit"; what = ""; in_what = 0
      fm = ($0 ~ /^---[[:space:]]*$/); next
    }
    fm && /^---[[:space:]]*$/ { fm = 0 }
    fm && in_what && /^[[:space:]]/ { what = what " " $0; next }
    { in_what = 0 }
    fm && /^description:/ { what = $0; sub(/^description:/, "", what); in_what = 1 }
    fm && /^(model|effort):/ {
      v = $0
      sub(/^[a-z]+:[[:space:]]*/, "", v); sub(/[[:space:]]+#.*$/, "", v)
      gsub(/["\047]/, "", v); sub(/[[:space:]]+$/, "", v)
      if (v != "") { if (/^model:/) model = v; else effort = v }
    }
    END { flush() }' "$@"
}

# Print rows from stdin under a header of tab-separated column names. Always one
# tab between columns. On a terminal the columns are also padded so they line up,
# and a "What it does" column gets one more tab before it and wraps inside its
# own space.
print_table() {
  awk -F '\t' -v head="$1" -v pad="$TTY" -v width="${WIDTH:-0}" '
    BEGIN { n = 1; row[1] = head; cols = split(head, c, "\t") }
    { row[++n] = $0 }
    END {
      for (i = 1; i <= n; i++) { split(row[i], c, "\t"); for (j = 1; j < cols; j++) if (length(c[j]) > w[j]) w[j] = length(c[j]) }
      for (j = 1; j < cols; j++) start = int((start + w[j]) / 8) * 8 + 8
      gap = (pad && cols > 4) ? "\t" : ""
      if (gap != "") start += 8
      room = (pad && cols > 4 && width - start >= 30) ? width - start : 0
      for (i = 1; i <= n; i++) {
        split(row[i], c, "\t")
        for (j = 1; j < cols; j++) printf "%s\t", (pad ? sprintf("%-" w[j] "s", c[j]) : c[j])
        printf "%s", gap
        if (!room) { print c[cols]; continue }
        k = split(c[cols], word, " "); line = word[1]
        for (j = 2; j <= k; j++) {
          if (length(line) + 1 + length(word[j]) < room) line = line " " word[j]
          else { print line; printf "%" start "s", ""; line = word[j] }
        }
        print line
      }
    }'
}

# Turn "a, b,c" into TARGETS (type/name). Names that do not exist are reported
# and counted in BAD.
TARGETS=(); BAD=0
pick() {
  local type="$1" n what="Not an agent"
  [ "$type" = skill ] && what="Not a skill"
  while IFS= read -r n; do
    if [ -n "${FILE["$type/$n"]:-}" ]; then TARGETS+=("$type/$n")
    else printf '%s: %s\n' "$what" "$n" >&2; BAD=$((BAD + 1)); fi
  done < <(printf '%s\n' "$2" | tr ',' '\n' | awk '
    { gsub(/^[[:space:]]+|[[:space:]]+$/, ""); sub(/^\//, "") } $0 != "" && !seen[$0]++')
  [ $((${#TARGETS[@]} + BAD)) -gt 0 ] || die "no names given"
}
pick_all() {
  local n
  [ "$1" = skill ] || for n in "${AGENTS[@]}"; do TARGETS+=("agent/$n"); done
  [ "$1" = agent ] || for n in "${SKILLS[@]}"; do TARGETS+=("skill/$n"); done
}
target_pins() {
  local t; local -a files=()
  for t in "${TARGETS[@]}"; do files+=("${FILE["$t"]}"); done
  read_pins "${files[@]}"
}

# Set model: and effort: in one file's opening --- block; an empty value leaves
# that line alone. Effort has no "inherit" value, so inherit removes the line. A
# new effort: line goes under model:.
set_pins() {
  local tmp rc
  tmp="$(mktemp)" || return 1
  M="$2" E="$3" awk '
    function effort() { if (e != "" && e != "inherit") print "effort: " e cr }
    BEGIN { m = ENVIRON["M"]; e = ENVIRON["E"] }
    FNR == 1 { pass++; fm = ($0 ~ /^---[[:space:]]*$/); if (!fm) exit 1; cr = ($0 ~ /\r$/) ? "\r" : ""; if (pass == 2) print; next }
    fm && /^---[[:space:]]*$/ {
      fm = 0
      if (pass == 2) { if (!has_m && m != "") print "model: " m cr; if (!has_m && !has_e) effort() }
    }
    pass == 1 { if (fm && /^model:/) has_m = 1; if (fm && /^effort:/) has_e = 1; next }
    fm && /^model:/ { if (m != "") print "model: " m cr; else print; if (!has_e) effort(); next }
    fm && /^effort:/ && e != "" { effort(); next }
    { print }' "$1" "$1" > "$tmp" && cp "$tmp" "$1"
  rc=$?
  rm -f "$tmp"
  return "$rc"
}

# Record the change in the template's pins file: the rows for TARGETS get the new
# values ("-" where one was left out), and the rest stay as they are.
record_pins() {
  local tmp rc
  tmp="$(mktemp)" || return 1
  {
    grep '^#' "$PINS"
    printf '%s\n' "${TARGETS[@]}" | tr '/' '\t' | M="$MODEL" E="$EFFORT" awk '
      BEGIN { FS = OFS = "\t"; m = ENVIRON["M"]; e = ENVIRON["E"] }
      { sub(/\r$/, "") }
      NR == FNR { want[$1 OFS $2] = 1; next }
      /^#/ || NF == 0 { next }
      ($1 OFS $2) in want && NF >= 4 { delete want[$1 OFS $2]; if (m != "") $3 = m; if (e != "") $4 = e }
      { print }
      END { for (k in want) print k, (m == "" ? "-" : m), (e == "" ? "-" : e) }' - "$PINS" | sort
  } > "$tmp" && cp "$tmp" "$PINS"
  rc=$?
  rm -f "$tmp"
  return "$rc"
}

# --- Change TARGETS to MODEL and EFFORT --------------------------------------------
change() {
  local before after changed type name m e failed=0 log
  before="$(target_pins | cut -f1-4)"
  while IFS=$'\t' read -r type name m e; do
    if [ -n "$MODEL" ] && [ "$MODEL" != "$m" ]; then m="$MODEL"; else m=""; fi
    if [ -n "$EFFORT" ] && [ "$EFFORT" != "$e" ]; then e="$EFFORT"; else e=""; fi
    [ -n "$m$e" ] || continue
    set_pins "${FILE["$type/$name"]}" "$m" "$e" || { printf 'ERROR: could not update %s\n' "${FILE["$type/$name"]}" >&2; failed=$((failed + 1)); }
  done <<< "$before"
  # The table comes from reading the files again, so it shows what is in them.
  after="$(target_pins | cut -f1-4)"
  changed="$(paste <(printf '%s\n' "$before") <(printf '%s\n' "$after") | awk -F '\t' '
    function step(a, b) { return a == b ? a : a " -> " b }
    $3 != $7 || $4 != $8 { printf "%s\t%s\t%s\t%s\n", $1, $2, step($3, $7), step($4, $8) }')"
  if [ -n "$changed" ]; then printf '%s\n' "$changed" | print_table $'Type\tName\tModel\tEffort'
  elif [ "$failed" -eq 0 ]; then echo "Nothing to change: already set." >&2; fi
  [ "$failed" -eq 0 ] || die "$failed file(s) could not be updated. Fix the cause and run the same command again."

  [ -f "$PINS" ] || return 0
  record_pins || die "the files are updated, but $PINS could not be written, so the next upstream sync would refuse to run. Run the same command again."
  if ! log="$(bash tools/ue/convert.sh --pins 2>&1)"; then
    printf '%s\n' "$log" >&2
    printf 'WARN: updated, but the docs that name a tier were not refreshed. Fix the above, then run bash tools/ue/convert.sh before you commit.\n' >&2
  fi
}

# --- Command line --------------------------------------------------------------------
SCOPE=""; ACTION=""; NAMES=""; MODEL=""; EFFORT=""
act() { [ -z "$ACTION" ] || die "$ACTION and $1 do not go together (try --help)"; ACTION="$1"; }
value() { [ "$2" -ge 2 ] && [ -n "$3" ] && [ "${3#--}" = "$3" ] || die "$1 needs a value (try --help)"; }
while [ $# -gt 0 ]; do
  case "$1" in
    agents|skills|all) [ -z "$SCOPE" ] || die "say agents, skills or all once"; SCOPE="$1" ;;
    --list-all-agents|--list-all-skills|--reset|--reset-all|--reset-effort-only|--reset-model-only) act "$1" ;;
    --list-agents|--list-skills|--update) act "$1"; value "$1" $# "${2:-}"; NAMES="$2"; shift ;;
    --model) value "$1" $# "${2:-}"; MODEL="$2"; shift ;;
    --effort) value "$1" $# "${2:-}"; EFFORT="$2"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1 (try --help)" ;;
  esac
  shift
done

case "$ACTION" in
  --update)
    case "$SCOPE" in agents|skills) ;; *) die "say which: agents --update ... or skills --update ..." ;; esac
    [ -n "$MODEL$EFFORT" ] || die "--update needs --model, --effort or both" ;;
  --reset*)
    [ -n "$SCOPE" ] || die "say what to reset: agents, skills or all"
    [ -z "$MODEL$EFFORT" ] || die "$ACTION sets values to inherit; use --update to set a model or effort" ;;
  *)
    [ -z "$SCOPE$MODEL$EFFORT" ] || die "nothing to do: add --update \"name,name\" or --reset-all (try --help)" ;;
esac
if [ -n "$MODEL" ]; then
  id='^[A-Za-z0-9._:/@-]*claude-[A-Za-z0-9._:/@-]+(\[1m\])?$'
  case "$MODEL" in
    opus|sonnet|haiku|fable|inherit|'opus[1m]'|'sonnet[1m]') ;;
    *) [[ $MODEL =~ $id ]] || die "unknown model: $MODEL (opus, sonnet, haiku, fable, inherit, or a full ID such as claude-opus-5-6)" ;;
  esac
fi
case "$EFFORT" in
  ''|low|medium|high|xhigh|max|inherit) ;;
  *) die "unknown effort: $EFFORT (low, medium, high, xhigh, max or inherit)" ;;
esac

case "$ACTION" in
  '') pick_all all ;;
  --list-all-agents) pick_all agent ;;
  --list-all-skills) pick_all skill ;;
  --list-agents) pick agent "$NAMES" ;;
  --list-skills) pick skill "$NAMES" ;;
  --update) pick "${SCOPE%s}" "$NAMES" ;;
  --reset|--reset-all) pick_all "${SCOPE%s}"; MODEL=inherit; EFFORT=inherit ;;
  --reset-effort-only) pick_all "${SCOPE%s}"; EFFORT=inherit ;;
  --reset-model-only) pick_all "${SCOPE%s}"; MODEL=inherit ;;
esac
case "$ACTION" in
  --update|--reset*)
    [ "$BAD" -eq 0 ] || die "nothing was changed"
    change ;;
  *)
    [ "${#TARGETS[@]}" -eq 0 ] || target_pins | print_table $'Type\tName\tModel\tEffort\tWhat it does'
    [ "$BAD" -eq 0 ] || exit 1 ;;
esac

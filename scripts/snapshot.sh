#!/bin/sh
# snapshot.sh <state> <id> <file>...: takes the snapshots of a fix attempt. Each file is copied (mode kept) to
# <state>/snapshots/<id>/<file> and, unless <state>/snapshots/original/ already holds <file> or <file>.absent (the
# run's first touch), to <state>/snapshots/original/<file>; a file that does not exist gets an empty <file>.absent
# instead. Then the copies are listed. Exit 0, 1 if a copy failed (that file then has no copy and no marker), 2 on
# a usage error.
# snapshot.sh -r <state> <id> <file>...: restores them, gated. A file may be restored only while it holds a state
# this run wrote: its snapshot copy itself (for a <file>.absent marker: still no file), or a line for it in the fix's
# trail <state>/snapshots/<id>.trail (the hashes the fixer or resolver recorded after each write; an `absent <file>`
# line: still absent). No manifest is read: one written after a developer edit hashes that edit. Any other content, or
# no line at all (an `unhashable <file>` line included), is a developer edit: `EDITED <file>`. A file with no copy in
# snapshots/<id>/ prints only `MISSING <file>`. If any file is EDITED or MISSING, nothing at all is copied: exit 1
# (EDITED) or 3 (MISSING only). Otherwise each file is copied back from snapshots/<id>/ through a temporary file beside
# it and a rename (a symlink keeps pointing at its target, which gets the copy), or deleted when snapshots/<id>/ holds
# <file>.absent, and printed as `RESTORED <file>`: exit 0. A copy or delete that fails prints `FAILED <file>`, leaves
# that file exactly as it was and gives exit 4 (a temporary file left by a killed restore is removed by the next one); run it again: restored files equal their copy and pass, and a failed
# one still holds the state that passed. Usage errors exit 2, and so do a path inside .hexamend/ (a manifest passed
# where a file belongs), a file list passed as one word (a part is a file, or two parts are paths and the folder of
# the whole word is missing) and a word holding a newline or tab; nothing is written.
# Run it from the repository root with sh (under zsh it turns on sh_word_split and no_nomatch), the file paths relative to the root.
[ -z "${ZSH_VERSION:-}" ] || setopt sh_word_split no_nomatch 2>/dev/null
usage() {
  echo "usage: snapshot.sh <state> <id> <file>... | snapshot.sh -r <state> <id> <file>..." >&2
  exit 2
}
restore=0
if [ "${1:-}" = "-r" ]; then restore=1; shift; fi
[ "$#" -ge 3 ] || usage
state=$1; id=$2; shift 2
[ -d "$state" ] || { echo "snapshot.sh: no state folder $state" >&2; exit 2; }
case $id in ''|*/*|original|.|..) echo "snapshot.sh: bad id $id" >&2; exit 2;; esac
nl='
'; tab=$(printf '\t')
for p do
  case $p in ''|/*|../*|*/../*|*/..|..) echo "snapshot.sh: path must be relative to the repository root: $p" >&2; exit 2;; esac
  case $p in .hexamend|.hexamend/*|./.hexamend|./.hexamend/*) echo "snapshot.sh: $p is inside .hexamend/; pass only the fix's files (-r takes no manifest)" >&2; exit 2;; esac
  case $p in *"$nl"*|*"$tab"*) echo "snapshot.sh: an argument holds a newline or tab, pass each file as its own word" >&2; exit 2;; esac
  # a file list passed as one word: caught when it does not exist and a part is a file, or two parts are paths and the folder of the whole word is missing
  case $p in *' '*)
    if [ ! -e "$p" ] && (set -f; n=0; for w in $p; do [ -f "$w" ] && exit 0; case $w in */*) n=$((n+1));; esac; done; [ "$n" -ge 2 ] && [ ! -d "$(dirname -- "$p")" ]); then
      echo "snapshot.sh: one argument holds several paths, pass each file as its own word: $p" >&2; exit 2
    fi;;
  esac
done
snap=$state/snapshots/$id
orig=$state/snapshots/original
if command -v sha256sum >/dev/null 2>&1; then
  sum_check() { sha256sum -c - >/dev/null 2>&1; }
else
  sum_check() { shasum -a 256 -c - >/dev/null 2>&1; }
fi

# copy_to <folder> <file>: <folder>/<file>, or an empty <folder>/<file>.absent when <file> does not exist
copy_to() {
  mkdir -p -- "$(dirname -- "$1/$2")" || return 1
  if [ -e "$2" ]; then
    # copy to a temporary file beside the folder (never inside it: everything inside is read as a fix file), then
    # rename, then drop a stale marker; on any failure leave neither a partial copy nor a stale marker, so a restore
    # prints MISSING and never copies a truncated file back or deletes an existing one
    if cp -p -- "$2" "$1.tmp.$$" && mv -f -- "$1.tmp.$$" "$1/$2" && rm -f -- "$1/$2.absent"; then
      printf '%s\n' "$1/$2"
    else
      rm -f -- "$1.tmp.$$" "$1/$2" "$1/$2.absent"; return 1
    fi
  else
    rm -f -- "$1/$2" && : > "$1/$2.absent" && printf '%s\n' "$1/$2.absent"
  fi
}

if [ "$restore" = 0 ]; then
  rc=0
  for p do
    copy_to "$snap" "$p" || rc=1
    if [ -e "$orig/$p" ]; then
      printf '%s (kept)\n' "$orig/$p"
    elif [ -e "$orig/$p.absent" ]; then
      printf '%s (kept)\n' "$orig/$p.absent"
    else
      copy_to "$orig" "$p" || rc=1
    fi
  done
  exit "$rc"
fi

# lines_for <list-file> <file>: the lines of <list-file> that name exactly <file> ("<sha256>  <file>" or "absent <file>")
lines_for() {
  [ -f "$1" ] || return 0
  while IFS= read -r l; do
    if [ "$l" = "absent $2" ]; then
      printf '%s\n' "$l"
      continue
    fi
    case $l in *'  '*) ;; *) continue;; esac
    h=${l%%  *}
    case $h in *[!0-9a-f]*) continue;; esac
    if [ "${#h}" -eq 64 ] && [ "${l#*  }" = "$2" ]; then printf '%s\n' "$l"; fi
  done < "$1"
}

# known <list-file> <file>: the file's current state is one that <list-file> records for it
known() {
  found=$(lines_for "$1" "$2")
  [ -n "$found" ] || return 1
  while IFS= read -r l; do
    if [ "$l" = "absent $2" ]; then
      [ -e "$2" ] || return 0
    elif [ -e "$2" ] && printf '%s\n' "$l" | sum_check; then
      return 0
    fi
  done <<LINES
$found
LINES
  return 1
}

edited=0; missing=0
for p do
  if [ ! -e "$snap/$p" ] && [ ! -e "$snap/$p.absent" ]; then printf 'MISSING %s\n' "$p"; missing=1; continue; fi
  good=0
  if [ -e "$snap/$p.absent" ] && [ ! -e "$p" ]; then
    good=1
  elif [ -f "$snap/$p" ] && [ -f "$p" ] && cmp -s -- "$snap/$p" "$p"; then
    good=1
  elif known "$snap.trail" "$p"; then
    good=1
  fi
  if [ "$good" = 0 ]; then printf 'EDITED %s\n' "$p"; edited=1; fi
done
[ "$edited" = 1 ] && exit 1
[ "$missing" = 1 ] && exit 3
rc=0; t=
trap 'rm -f -- "$t"' EXIT
trap 'exit 143' TERM INT HUP
for p do
  if [ -e "$snap/$p.absent" ]; then
    rm -f -- "$p" || { printf 'FAILED %s\n' "$p"; rc=4; continue; }
  else
    # a temporary file beside the destination, then a rename: a copy that fails midway never touches the file
    d=$p; if [ -L "$p" ]; then d=$(readlink -f -- "$p" 2>/dev/null) && [ -n "$d" ] || d=$p; fi
    # (cp -p keeps the mode, touch gives a fresh mtime so builds see the change); a stale temp an earlier killed
    # restore left beside the file is removed first, and the trap removes this one if the restore is stopped
    t=$(dirname -- "$d")/.hexamend-restore.$$
    rm -f -- "$(dirname -- "$d")"/.hexamend-restore.* 2>/dev/null
    { mkdir -p -- "$(dirname -- "$d")" && cp -p -- "$snap/$p" "$t" && touch -- "$t" && mv -f -- "$t" "$d"; } || { rm -f -- "$t"; printf 'FAILED %s\n' "$p"; rc=4; continue; }
  fi
  printf 'RESTORED %s\n' "$p"
done
exit "$rc"

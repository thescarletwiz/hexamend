#!/bin/sh
# manifest.sh <out> <file>...: writes <out>, the file manifest of a fix batch. One sha256sum line per file
# (`absent <file>` when it does not exist), then git's modified and untracked files (git ls-files -mo
# --exclude-standard), run without optional locks so the index is never refreshed. Outside a git work tree
# (non-git mode) the git part is one marker line instead. A file that exists but cannot be hashed (no read
# permission, a directory) gets an `unhashable <file>` line: it is never a hash line, so a restore never treats that
# file as one the run wrote. Reads only; writes nothing but <out>, through a temporary file beside it renamed at the
# end. Exit 0; exit 1 only when <out> cannot be written: then no <out> is left at all (an earlier one is removed).
# Exit 2, before <out> is written, on a file list passed as one word ("a b" where a part is a file, or two parts are paths and
# the folder of the whole word is missing) and on a word holding a newline or tab.
# Run it from the repository root with sh (under zsh it turns on sh_word_split), the file paths as the manifest
# should name them.
[ -z "${ZSH_VERSION:-}" ] || setopt sh_word_split 2>/dev/null
if [ "$#" -lt 1 ]; then
  echo "usage: manifest.sh <out> <file>..." >&2
  exit 2
fi
out=$1
shift
nl='
'; tab=$(printf '\t')
for f do
  case $f in *"$nl"*|*"$tab"*) echo "manifest.sh: an argument holds a newline or tab, pass each file as its own word" >&2; exit 2;; esac
  case $f in *' '*)
    if [ ! -e "$f" ] && (set -f; n=0; for w in $f; do [ -f "$w" ] && exit 0; case $w in */*) n=$((n+1));; esac; done; [ "$n" -ge 2 ] && [ ! -d "$(dirname -- "$f")" ]); then
      echo "manifest.sh: one argument holds several paths, pass each file as its own word: $f" >&2; exit 2
    fi;;
  esac
done
if command -v sha256sum >/dev/null 2>&1; then
  sum_file() { sha256sum -- "$1"; }
else
  sum_file() { shasum -a 256 -- "$1"; }
fi
rc=0
{
  for f do
    if [ -e "$f" ]; then
      h=$(sum_file "$f" 2>/dev/null) && [ -n "$h" ] && printf '%s\n' "$h" || printf 'unhashable %s\n' "$f"
    else
      printf 'absent %s\n' "$f"
    fi
  done
  if list=$(GIT_OPTIONAL_LOCKS=0 git ls-files -mo --exclude-standard 2>/dev/null); then
    if [ -n "$list" ]; then printf '%s\n' "$list"; fi
  else
    echo "non-git mode: no git file list"
  fi
} > "$out.tmp.$$" || rc=1
if [ "$rc" = 0 ] && mv -f -- "$out.tmp.$$" "$out"; then exit 0; fi
rm -f -- "$out.tmp.$$" "$out"
exit 1

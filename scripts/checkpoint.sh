#!/bin/sh
# checkpoint.sh <state> <key>=<value>...: writes <state>/checkpoint.json whole. Keys: cycle=<n>, phase=<batch id or step>,
# end_state=<ABORTED (resumable)|CLEAN|DONE WITH OPEN ITEMS>; phase always comes with cycle; a key not given keeps
# its value from the current checkpoint.json. Every write, end_state alone included, recomputes `hashes` ({path:
# sha256}; `absent` for a path that does not exist, a dangling link included; `unhashable` for one that cannot be read,
# such as a directory or a file without read permission): the scope manifest paths of <state>/params.md
# (the lines after its scope manifest heading, each stripped and its "- " bullet dropped, until a `#` line, a blank
# line or a `key: value` line; a heading with paths after its colon lists them comma-separated), then every ledger
# `files` path. `changed_files` is <state>/cycle-<cycle>/changed-files.txt when it exists, else kept; `parked` is the
# ids of ledger rows with decision defer-to-developer. `params_ref`, `recap_ref` and `ledger_ref` are fixed.
# Writes nothing but checkpoint.json, through a temporary file beside it renamed at the end.
# A current checkpoint.json that cannot be read is rebuilt from the given keys when cycle and phase are both given
# (a note on stderr; its end_state is lost, which reads as resumable).
# Prints `checkpoint <cycle> <phase> <n> hashes`. Exit 0. Exit 1 when the ledger cannot be read, the current
# checkpoint.json cannot be read and only end_state is given, or the write fails: checkpoint.json is left as it was.
# Exit 2, before anything is written, on a usage error: no state folder or params.md, a state folder outside
# <current folder>/.hexamend/state/, an unknown key, a word without `=`, a bad value (cycle not a number, phase with a
# space or other characters than letters, digits, `.`, `_`, `-`, an unknown end state), phase without cycle, a key
# given twice, several pairs passed as one word, or a word holding a newline or tab.
# Run it from the repository root: hashes are taken of the paths as params.md and the ledger name them.
usage() {
  echo "usage: checkpoint.sh <state> <key>=<value>... (keys: cycle, phase, end_state)" >&2
  exit 2
}
[ "$#" -ge 2 ] || usage
state=$1; shift
[ -d "$state" ] || { echo "checkpoint.sh: no state folder $state" >&2; exit 2; }
[ -f "$state/params.md" ] || { echo "checkpoint.sh: no $state/params.md" >&2; exit 2; }
case $(cd -- "$state" && pwd -P) in
  "$(pwd -P)/.hexamend/state/"?*) ;;
  *) echo "checkpoint.sh: $state is not under $(pwd -P)/.hexamend/state/: run it from the repository root" >&2; exit 2;;
esac
nl='
'; tab=$(printf '\t')
seen=' '
for a do
  case $a in *"$nl"*|*"$tab"*) echo "checkpoint.sh: an argument holds a newline or tab, pass each key=value as its own word" >&2; exit 2;; esac
  case $a in *=*) ;; *) echo "checkpoint.sh: not a key=value word: $a" >&2; exit 2;; esac
  k=${a%%=*}; v=${a#*=}
  case $v in *' 'cycle=*|*' 'phase=*|*' 'end_state=*) echo "checkpoint.sh: one argument holds several key=value pairs, pass each as its own word: $a" >&2; exit 2;; esac
  case $k in
    cycle) case $v in ''|*[!0-9]*) echo "checkpoint.sh: cycle must be a number: $v" >&2; exit 2;; esac;;
    phase) case $v in ''|*[!A-Za-z0-9._-]*) echo "checkpoint.sh: bad phase: $v" >&2; exit 2;; esac;;
    end_state) case $v in 'ABORTED (resumable)'|CLEAN|'DONE WITH OPEN ITEMS') ;; *) echo "checkpoint.sh: bad end_state: $v" >&2; exit 2;; esac;;
    *) echo "checkpoint.sh: unknown key: $k" >&2; exit 2;;
  esac
  case $seen in *" $k "*) echo "checkpoint.sh: $k given twice" >&2; exit 2;; esac
  seen="$seen$k "
done
case $seen in *" phase "*) case $seen in *" cycle "*) ;; *) echo "checkpoint.sh: phase needs cycle=<n> too" >&2; exit 2;; esac;; esac
command -v python3 >/dev/null 2>&1 || { echo "checkpoint.sh: python3 not found" >&2; exit 1; }
out=$state/checkpoint.json
msg=$(python3 -I - "$state" "$out.tmp.$$" "$@" <<'PY'
import hashlib, json, os, re, sys
state, tmp, pairs = sys.argv[1], sys.argv[2], sys.argv[3:]
new = dict(p.split("=", 1) for p in pairs)
cur = {}
cp = os.path.join(state, "checkpoint.json")
if os.path.exists(cp):
    try:
        cur = json.load(open(cp))
        if not isinstance(cur, dict):
            raise ValueError("not an object")
    except (OSError, ValueError) as e:
        if not ("cycle" in new and "phase" in new):
            sys.exit(f"checkpoint.sh: cannot read {cp}: {e}")
        print(f"checkpoint.sh: {cp} could not be read ({e}); rebuilt from the given keys", file=sys.stderr)
        cur = {}
if "cycle" in new:
    new["cycle"] = int(new["cycle"])
for k in ("cycle", "phase"):
    if k not in new and k not in cur:
        print(f"checkpoint.sh: no {k} yet: give {k}=", file=sys.stderr); sys.exit(2)
paths = []
def add(p):
    if p and p not in paths:
        paths.append(p)
lines = open(os.path.join(state, "params.md"), errors="replace").read().splitlines()
head = re.compile(r"^[#\s>*-]*scope manifest\b[^:]*:?\s*(.*)$", re.I)
for i, l in enumerate(lines):
    m = head.match(l)
    if not m:
        continue
    if m.group(1).strip():
        for p in m.group(1).split(","):
            add(p.strip().strip("`"))
        break
    for l2 in lines[i + 1:]:
        s = l2.strip()
        if s.startswith("#") or (not s and paths) or re.match(r"^[-*\s]*[\w ()]+:(\s|$)", s):
            break
        add(s.lstrip("- ").strip().strip("`"))
    break
rows = []
lp = os.path.join(state, "ledger.jsonl")
if os.path.exists(lp):
    try:
        rows = [json.loads(l) for l in open(lp) if l.strip()]
    except (OSError, ValueError) as e:
        sys.exit(f"checkpoint.sh: cannot read {lp}: {e}")
for r in rows:
    fs = r.get("files")
    for f in fs if isinstance(fs, list) else []:
        add(f.get("path") if isinstance(f, dict) else f if isinstance(f, str) else None)
h = {}
for p in paths:
    if not os.path.exists(p):
        h[p] = "absent"
        continue
    try:
        with open(p, "rb") as fh:
            h[p] = hashlib.sha256(fh.read()).hexdigest()
    except OSError:
        h[p] = "unhashable"
cycle = new.get("cycle", cur.get("cycle"))
cf = os.path.join(state, f"cycle-{cycle}", "changed-files.txt")
if os.path.isfile(cf):
    changed = [l.strip() for l in open(cf, errors="replace") if l.strip()]
else:
    changed = cur.get("changed_files", [])
out = {"params_ref": "params.md", "recap_ref": "recap.md", "cycle": cycle, "phase": new.get("phase", cur.get("phase")),
       "ledger_ref": "ledger.jsonl", "hashes": h, "changed_files": changed,
       "parked": [r["id"] for r in rows if r.get("decision") == "defer-to-developer" and "id" in r]}
es = new.get("end_state", cur.get("end_state"))
if es:
    out["end_state"] = es
try:
    with open(tmp, "w") as fh:
        json.dump(out, fh, indent=1)
        fh.write("\n")
except OSError as e:
    sys.exit(f"checkpoint.sh: cannot write {tmp}: {e}")
print(f"checkpoint {cycle} {out['phase']} {len(h)} hashes")
PY
)
rc=$?
if [ "$rc" = 0 ] && mv -f -- "$out.tmp.$$" "$out"; then printf '%s\n' "$msg"; exit 0; fi
rm -f -- "$out.tmp.$$"
[ "$rc" = 2 ] && exit 2
exit 1

---
# .hexamend/config.md: one agent-neutral config shared by all agents.
# Written by `init`, edited by `update-config`. Every key is optional; an absent
# or commented-out key is unset and the default applies (the level decides).
# Uncomment a key only to choose a value. An explicit invocation argument
# overrides a key here.
# level: medium         # light | medium | deep; unset = medium
# autonomy: hybrid      # interactive | hybrid | autonomous; unset = hybrid
# base: develop         # base branch for the diff; unset = develop (main for hotfix/*)
# base-branches:        # bases per branch kind; unset = the base rule above
#   feature: develop
#   hotfix: main
branch-pattern: ""       # regular expression searched in the branch name; its first capturing group is the issue key, e.g. "^[a-z]+/([A-Z][A-Z0-9]*-[0-9]+)"; empty = no key extraction
tracker: ""              # issue tracker name or connector (e.g. jira, github); empty = none
project-key: ""          # tracker project key (e.g. PROJ)
rules: []                # extra house-rule files, e.g. [docs/CONVENTIONS.md]
# tests: cover-fixes    # report | cover-fixes | full; unset = by level
test-cmd: ""             # gate commands run in check mode, never with --fix
lint-cmd: ""
build-cmd: ""
typecheck-cmd: ""
share-config: false      # true: .hexamend/.gitignore keeps config.md tracked
---

# Notes

Free text for the reviewer: design context, upcoming work, areas to treat with care.
Read at the start of every run; keep it short.

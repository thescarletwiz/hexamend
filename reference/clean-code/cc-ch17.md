# Clean Code ch.17 Smells and Heuristics -> review rules

Tags: always / usually / judgment / rarely. "LIMITS" = caveats the book itself states (none stated = "-").
Book-wide note (conclusion): the list is incomplete and implies a value system; clean code is not produced by following rules mechanically.

| Code | Smell | Detectable check (diff) | Tag | LIMITS stated |
|---|---|---|---|---|
| C1 | Inappropriate information in comments | Comment holds author, date, ticket/SPR id, change history | always | Comments only for technical notes about code/design |
| C2 | Obsolete comment | Diff changes code but leaves adjacent comment describing old behavior; comment contradicts code | always | Best not to write comments that will go stale |
| C3 | Redundant comment | Comment restates code (`i++; // increment i`); Javadoc that only echoes signature / empty @param/@return | always | Comments should say what code cannot |
| C4 | Poorly written comment | Rambling, ungrammatical, states the obvious, long | usually | - |
| C5 | Commented-out code | Added/retained blocks of commented code | always | VCS remembers it, delete |
| E1 | Build needs >1 step | New manual steps, extra artifacts needed to build | usually | Ideal: checkout + one build command |
| E2 | Tests need >1 step | Tests can't be run with one command/button | usually | - |
| F1 | Too many arguments | Function/ctor with >3 params (0 best, then 1,2,3) | usually | >3 "very questionable", avoid "with prejudice" |
| F2 | Output arguments | Param mutated as result; caller reads param after call | usually | Alternative: change state of the object called on |
| F3 | Flag arguments | Boolean param selecting behavior | usually | Same family as G15 |
| F4 | Dead function | New/touched method with no callers | always | Delete; VCS remembers |
| G1 | Multiple languages in one file | Embedded HTML/SQL/JS/XML strings, mixed languages in one source file | judgment | Realistically >1 is needed; minimize number and extent |
| G2 | Obvious behavior unimplemented (least surprise) | Function whose name implies behavior it lacks (e.g. string->enum ignoring case/abbreviations) | usually | - |
| G3 | Incorrect behavior at boundaries | Off-by-one, empty/null/max cases unhandled or untested | always | Don't trust intuition; test each boundary |
| G4 | Overridden safeties | Disabled warnings/linters, skipped/ignored failing tests, suppressed checks, hand-set serialVersionUID-style overrides | usually | Manual override "may be necessary, always risky" |
| G5 | Duplication | Copy-pasted blocks; repeated switch/if chains on same condition; similar algorithms w/ different lines | usually | Book's #2 rule; patterns (polymorphism, Template Method, Strategy) are the fixes |
| G6 | Wrong level of abstraction | Base class/interface holds detail-specific constants/methods (e.g. percentFull on Stack) | judgment | "Hardest thing"; no quick fix; faking (return 0) is a lie |
| G7 | Base class knows derivatives | Base references subclass names | usually | Exception: fixed, tightly coupled, same-jar sets (state machines) |
| G8 | Too much information | Wide public API, many public/protected members or fields, exposed constants/helpers | usually | - |
| G9 | Dead code | Unreachable branches, empty try/catch that can't throw, uncalled utils, impossible cases | always | Delete |
| G10 | Vertical separation | Local declared far above first use; private helper far below first caller | usually | Declare vars just above first use; private fns just below first use |
| G11 | Inconsistency | Same concept named/handled differently from rest of codebase | usually | Matters only once a convention exists |
| G12 | Clutter | Empty default ctor, unused vars/fns, comments adding nothing | always | - |
| G13 | Artificial coupling | General enum/constant/static placed in specific class "for convenience" | usually | - |
| G14 | Feature envy | Method mostly calls getters/setters of another object | judgment | Sometimes necessary (report formatter must not live in domain class: SRP/OCP/CCP) |
| G15 | Selector arguments | Boolean/enum/int arg picks behavior (dangling `false`) | usually | Prefer many functions to passing a selector |
| G16 | Obscured intent | Run-on expressions, Hungarian notation, magic numbers | usually | - |
| G17 | Misplaced responsibility | Constant/logic located where reader wouldn't expect it | usually | Judge by least surprise; use function names as guide |
| G18 | Inappropriate static | Static method on instance data / that could need polymorphism | judgment | `Math.max` is fine static; if in doubt make nonstatic |
| G19 | Missing explanatory variables | Dense calc / regex group indexes / chained expressions unnamed | usually | "Hard to overdo" |
| G20 | Function name doesn't say what it does | Name ambiguous about mutation vs return, units; must read body to know | usually | - |
| G21 | Not understanding the algorithm | Pile of ifs/flags that "work" by trial; special cases patched in | judgment | Exploration is fine; must then understand and refactor |
| G22 | Logical dependency not physical | Module hardcodes assumption about another (e.g. PAGE_SIZE in reporter, not asked from formatter) | judgment | - |
| G23 | Prefer polymorphism to if/else/switch | switch/if-chain on type; same switch in multiple places | judgment | Ch.6: switch OK where adding functions is likelier than adding types; "one switch" rule: one switch per selection type, creating objects |
| G24 | Non-standard conventions | Violates team coding standard (naming, braces, var placement) | usually | Which convention doesn't matter, consistency does |
| G25 | Magic numbers | Raw numeric/string literal with unclear meaning (incl. test data like 7777, "John Doe") | usually | Self-evident ones OK (5280 feet/mile, `*2` in circumference, 8 hrs/day); use library consts (Math.PI) |
| G26 | Imprecision | Assume first match is only match; float for money; no null check; no locking on concurrent data; ArrayList where List fits; protected by default | usually | - |
| G27 | Structure over convention | Naming/comment convention used where abstract method/base class could enforce | judgment | - |
| G28 | Unencapsulated conditionals | Compound boolean inline in if/while | usually | Extract fn explaining intent |
| G29 | Negative conditionals | `!isNotX`, negated-named predicates | usually | "when possible" |
| G30 | Function does more than one thing | Function with multiple sections/loop+check+action | judgment | See over-engineering section |
| G31 | Hidden temporal coupling | Methods must run in order but nothing enforces it | judgment | Extra syntactic complexity accepted to expose true complexity |
| G32 | Arbitrary structure | Nested public class that need not be nested; layout without reason | usually | Public non-utility classes top-level in package |
| G33 | Unencapsulated boundary conditions | `level+1` / `-1` repeated | usually | Name in variable (nextLevel) |
| G34 | Functions descend >1 abstraction level | Function mixes high-level intent with low-level syntax (string/HTML building) | judgment | "May be hardest" to follow; separating reveals new levels |
| G35 | Configurable data buried low | Default/config constants inside low-level function instead of passed from top | usually | - |
| G36 | Transitive navigation | `a.getB().getC().doX()` chains | usually | Law of Demeter; offer service on immediate collaborator |
| J1 | Long import lists | Many single-class imports from one package (2+) | rarely | Java-specific; wildcard may cause name clashes (qualify); specific imports useful for legacy mock discovery |
| J2 | Inheriting constants | Class implements constants interface | usually | Use static import |
| J3 | Constants vs enums | `public static final int` families as codes | usually | Java 5+; enums may carry methods/fields |
| N1 | Non-descriptive names | Names like x, q, z, doX, data; opaque | usually | Names = 90% of readability; re-evaluate as meaning drifts |
| N2 | Name at wrong abstraction level | Name leaks implementation (phoneNumber in generic Modem) | judgment | Hard; fix on each pass |
| N3 | Non-standard nomenclature | Ignores pattern names (Decorator), toString, project ubiquitous language | usually | - |
| N4 | Ambiguous names | doRename wrapping renamePage | usually | Long ok if called from one place |
| N5 | Short names for long scopes | Single-letter var over long scope | usually | `i`,`j` fine for ~5-line scope; don't over-lengthen small scopes |
| N6 | Encodings | m_, f, type/scope prefixes, subsystem prefixes | usually | - |
| N7 | Names hide side effects | getX that creates; verb understating action | usually | e.g. createOrReturnOos |
| T1 | Insufficient tests | Behavior/branch in diff with no test | usually | Criterion: everything that could break is tested |
| T2 | Use a coverage tool | Uncovered if/catch bodies in changed code | usually | - |
| T3 | Skipping trivial tests | Trivial code untested | rarely | Documentary value exceeds cost (book states; but contrast with ch16 leaving trivial lines uncovered, 84.9%) |
| T4 | Ignored test = ambiguity question | `@Ignore`/commented test without stated ambiguity | usually | Use for unclear requirements only |
| T5 | Boundary conditions untested | No tests at edges | usually | - |
| T6 | Test exhaustively near bugs | Bug fix with one narrow test | judgment | Bugs congregate |
| T7 | Patterns of failure | (diagnostic) | judgment | - |
| T8 | Coverage patterns | (diagnostic) | judgment | - |
| T9 | Slow tests | Sleeps, network/IO in unit tests | usually | Slow tests get dropped |

## Smells that are themselves over-engineering risks when applied mechanically

- G5 DRY: book calls it near-top rule, but applied to superficial similarity (two blocks that change for different reasons) yields wrong abstractions, flag params (F3/G15), Template Method hierarchies. Require same reason to change. Rule of three is reviewer's counterweight, not in book.
- G30 do one thing / G34 one abstraction level: unbounded extraction yields tiny one-caller functions, indirection, harder navigation; book's own example splits 4 lines into 3 functions.
- G23 polymorphism over switch: book itself concedes switch is right when functions are more volatile than types; replacing a single stable switch with class hierarchy is over-engineering. Flag only repeated switches on same selector.
- G27 structure over convention, G22 make logical dependency physical, G31 temporal-coupling "bucket brigade": add types/params/abstractions; justified only when misuse is plausible.
- G19 explanatory variables ("hard to overdo"), G28 encapsulate conditionals, G33 boundary vars: trivial single-use wrappers add noise.
- G25 magic numbers: constant per literal (TWO, WORK_HOURS_PER_DAY) is clutter; book exempts self-evident literals.
- G8 too much info / G36 Demeter: mechanical enforcement yields forwarding/wrapper methods on every hop.
- G14 feature envy: moving logic into domain class couples it to presentation (book's report example).
- G18 prefer nonstatic: making helpers instance methods "just in case" is speculative.
- F1/F3 argument limits: replacing params with a parameter object just to hit count (not in book) hides cohesion.
- J1 wildcard imports: conflicts with most style guides, tooling; low value.
- T3 "don't skip trivial tests": test-for-test's-sake on getters.
- E/T metrics (T2 coverage): chasing percentage; book's own refactor lowered coverage.

## Objective vs subjective smells

Mechanically checkable (diff/lint):
C1, C3 (echo-Javadoc, `// increment i`), C5, F1 (count>3), F2 (mutated param), F3/G15 (boolean/enum selector param), F4/G9/G12 (unused symbols, unreachable, empty ctor, unused vars), G1 (embedded languages), G4 (suppressions, @Ignore, disabled warnings), G7 (base names subclass), G10 (distance decl-to-use), G25 (literals), G29 (negated names/`!isNot`), G32 (needless nested public class), G33 (repeated `x+1`), G36 (chained getters), J1, J2, J3, N6 (prefixes), N5 (name length vs scope), T2 (coverage), T4, T9 (sleeps/IO), E1/E2 (build/test steps), G5 (identical clumps; repeated switch on same selector).

Semi-objective (needs reading logic, but evidence-based):
C2 (comment vs changed code), G2, G3/T5/T1 (boundary cases untested), G11 (vs existing codebase conventions), G13, G18, G20, G26 (null/float money/locking), G35, G14, G31, G22, N7, N4, N3, G24 (vs team standard).

Subjective / taste (suggest only, low confidence):
C4, G6, G8 (how much is "too much"), G16, G17, G19, G21, G23, G27, G28, G30, G34, N1, N2, T6, T7, T8, G10 judgment calls on small distance.

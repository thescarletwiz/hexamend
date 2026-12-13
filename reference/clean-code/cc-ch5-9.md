# Clean Code ch.5-9 -> code-review rules (printed pages)

| Rule | Detectable smell | When to FIX | LIMITS / book's own exceptions | Page |
|---|---|---|---|---|
| Team style beats personal style; automate it | New code in a style differing from surrounding files (braces, indent, naming); hand-reformatting noise in diff | Mismatch with the project's formatter/conventions | Rules are whatever the team agreed; no universal style. Prefer an automated formatter over review comments | 76, 90 |
| Keep files small | New/grown file >~500 lines; one file mixing unrelated topics | File well above project norm and mixes concerns | ~200 typical, 500 upper limit; "not a hard and fast rule" | 77 |
| Newspaper ordering | Low-level helpers/details at top, high-level entry point buried at bottom; filename doesn't say what it contains | Top-level concept hard to find in a file you touched | Stylistic; languages that require define-before-use invert it (fn. 2) | 77, 84 |
| Vertical openness (blank line between concepts) | Package/imports/functions/logical steps crammed with no blank lines | Distinct concepts jammed together | -- | 78 |
| Vertical density (related lines together) | Blank lines or noise comments splitting tightly related lines (e.g. paired fields) | Noise separates things that belong together | -- | 79 |
| Declare locals near use; loop vars in loop header | Locals declared at top far from first use in a long function; loop var declared outside loop | Distance between declaration and use is large | In short functions top-of-function is fine; in long ones declare at top of block/just before loop is acceptable | 80-81 |
| Instance variables at top of class, one known place | Fields scattered mid-class | Fields declared among methods | Language convention governs (C++ scissors rule was used); key is one well-known place | 81 |
| Callers above callees; related functions adjacent | Callee defined far from caller; variants of same operation (overloads, assertX/assertY) scattered | Reader must hop around to follow a flow | Not applicable across separate files; keep closely related concepts together unless there is a strong reason | 82-84 |
| Constants at the right level | Well-known default/config constant buried in a low-level function | Constant hidden in a function that shouldn't own it | Pass it down from where it is meaningful | 83 |
| Line width | Lines >120 chars; horizontal scrolling | Over ~120 | 80 is "a bit arbitrary"; up to 100-120 OK. Never pack to 200 | 85-86 |
| Horizontal spacing signals relations | Spaces missing around assignment; space before call paren; operator precedence not visible | Dense/ambiguous expression | Formatters flatten precedence spacing; minor | 86 |
| No column alignment | Aligned declarations/assignments in columns | Alignment used to organize a long list | Real smell is the length of the list (split the class), not lack of alignment; formatters undo it | 87-88 |
| Indent every scope; no collapsed one-liner scopes | Whole if/while/method bodies on one line; unindented blocks | Collapsed scope in changed code | Author found every collapse got reverted | 88-89 |
| Dummy-body loops made visible | `while(..);` with `;` on same line | Empty loop body on same line or unbraced | Avoid dummy bodies if possible; else indent `;` on its own line | 90 |
| Objects hide data, expose behavior; no reflexive getters/setters | Every private field has get/set; interface exposes representation (getGallons vs getPercentFuelRemaining) | Class exposes internals of a genuine object | Pure data structures/DTOs may expose fields; abstraction needs real thought, not a layer of accessors | 93-95 |
| Choose objects vs data structures by change axis | `instanceof`/type-switch over shapes repeated across functions (procedural) in a spot where new types are likely; or polymorphic classes where new operations are likely | Mismatch between the likely axis of change and the structure | Procedural/data structure is better when adding functions; OO when adding types. "Everything is an object is a myth." Visitor has own costs | 95-97 |
| Law of Demeter / train wrecks | `a.getB().getC().getD()` chains on objects; callers navigating object internals | Chain traverses real objects (behavior-bearing) | Does not apply to pure data structures (chain/field access fine). Split into locals is only cosmetic; better: tell the object to do the thing (ctx.createScratchFileStream) | 97-100 |
| No hybrids | Class with public fields/accessors AND significant business logic | Half-object half-struct | Worst of both worlds; decide which it is | 99 |
| DTOs / beans | Beans with getters/setters adding no behavior | -- | Plain DTO is fine and useful at DB/socket boundaries; bean encapsulation gives little benefit (don't bother adding more) | 100 |
| Active Record = data structure | Business rules added to Active Record/ORM entity | Rules on a row-mapped class | Put rules in separate objects that wrap the record | 101 |
| Exceptions over return codes/flags | Caller checks status code/flag after each call; nested ifs of error checks around happy path | Error handling obscures the logic | If it obscures logic, it's wrong | 103-105 |
| try/catch/finally scopes (transaction-like) | Catch leaves state inconsistent; resource not cleaned in finally | State after catch inconsistent | Write tests forcing exceptions, then build the try scope first | 105-106 |
| Unchecked exceptions | New checked exception forcing `throws` through many layers | Signature changes ripple through callers who don't care | Checked OK for critical libraries where callers must catch. Language-dependent (C#/Python/Ruby have none) | 106-107 |
| Context in exceptions | `throw new Exception()` / empty or generic message; catch that drops operation info | Message lacks failing operation and failure type | Stack trace alone doesn't give intent | 107 |
| Exception classes by caller need; wrap third-party APIs | Many near-identical catch blocks with same handling; third-party exception types leaking | Duplicated catch bodies for one 3rd-party call | One exception class per area is often fine; add classes only if callers catch one and let another pass | 107-109 |
| Special Case object for normal flow | try/catch used to implement a normal business default (e.g. no meal expense -> per diem) | Exception used for expected branch | Not always wanted: sometimes you do want to abort | 109-110 |
| Don't return null | Return null; callers with many `!= null` checks; nested null-check pyramids | Null returned from own methods; many checks | Fix by exception, special-case object, or empty collection. Wrap null-returning third-party calls | 110-111 |
| Don't pass null | Null passed as argument; defensive null-check/throw/assert at each entry | Passing null intentionally | Fine only when an API requires it. Checks/asserts don't solve it; forbid null by default instead of validating everywhere | 111-112 |
| Don't spread boundary types (Map etc.) | Raw `Map`/third-party type returned from or accepted by public APIs; casts at each use | Type with wider capability than needed is passed around | Not every use of Map must be wrapped; just keep it inside a class/closely related family | 114-115, 120 |
| Few places touch third-party code; wrap/adapter | 3rd-party calls scattered through codebase | Vendor API used in many places | Wrapping is advised as best practice, not mandatory per call | 109, 120 |
| Learning tests / boundary tests | New 3rd-party library used with no test pinning expected behavior | Upgrade risk on a critical dependency | Not our job to test 3rd-party code; learning tests are low-cost "better than free" | 116-118 |
| Define the interface you wish you had | Design blocked or polluted by an undefined external API | Client code shaped by an unfinished API | Use own interface + adapter + fake | 118-119 |
| Tests as first-class code | Messy, duplicated, hard-to-read tests; "quick and dirty" tests | Tests heavy with noise/setup | Dirty tests are as bad as or worse than no tests | 123-124 |
| Readable tests (build-operate-check, test DSL) | Repeated setup/parse/cast noise; assertions that make eye bounce between name and sense | Detail hides intent of test | DSL evolves via refactoring, not designed up front | 124-129 |
| Dual standard for test code | Efficiency concerns in test helpers | -- | Test code may be less efficient (memory/CPU), never less clean | 127, 130 |
| One concept per test (min asserts) | Test fn tests several unrelated behaviors in sequence; huge test with sections | Several independent concepts in one test | Single-assert is a "good guideline"; author's own tests have multiple asserts; splitting may cause duplication and too much mechanism | 130-132 |
| F.I.R.S.T. | Slow tests; ordering dependence; network/env dependence; manual log inspection; tests written after the fact | Test depends on another test, env, or human eyes | -- | 132-133 |
| Three laws of TDD / timely | Production code with no test; tests written long after | New logic lacks a test | Book prescribes strict TDD; reviewer can only flag missing tests | 122-123, 133 |

## Anti-over-engineering signals

- Formatting: line limit "not hard and fast"; arbitrary 80 not mandatory; do not hand-tweak alignment or precedence spacing that formatters undo (p. 85-87). Team style is decided in about 10 minutes (p. 90).
- Don't wrap every Map/third-party use: the advice is to keep it inside a class or close family, not encapsulate everything (p. 115).
- Single exception class per area is often enough; add classes only if callers catch them differently (p. 109).
- Single-assert rule rejected when splitting causes duplicate code and Template Method/@Before machinery: "too much mechanism for such a minor issue" (p. 130).
- Test DSL grows from refactoring, not up-front design (p. 127).
- Mature programmers know "everything is an object" is a myth; simple data structures/DTOs plus procedures are legitimate. Visitor/dual-dispatch brings its own costs (p. 97, 96 fn.).
- Don't force getters/setters/beans on data structures; adding beans gives no real benefit (p. 100).
- Don't create objects for what is a data structure; avoid hybrids rather than adding layers (p. 99).
- Checked exceptions cost more than they give in general application code (p. 107).
- Null: too many checks is the problem, not too few; avoid piling defensive validation/assertions (p. 110-112).
- Boundary learning tests only where you need to learn the API; "not our job to test third-party code" (p. 116).
- Do not design the wished-for interface elaborately: keep minimal and adapt later (p. 119).

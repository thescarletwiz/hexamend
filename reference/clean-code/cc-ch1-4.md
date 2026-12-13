# Clean Code ch.1-4 distilled for code review (printed pages)

Book's own framing (p.13): these are one "school of thought" stated as absolutes, not universal truths; some are controversial. Treat as strong defaults, not hard gates.

## Ch.1 Clean Code

| Rule | Detectable smell | When to FIX | LIMITS / exceptions (book) | p. |
|---|---|---|---|---|
| Leave code cleaner (Boy Scout) | Diff touches a function and leaves an obvious nearby wart (bad name, small dup, composite if) | Small, local cleanups in code you are already changing | Cleanup "doesn't have to be something big"; tiny steps only | 14 |
| Read-cost over write-cost | Terse/clever code that saves typing but needs scrolling to other modules to understand | When a reader must hop to other files/functions to decode a line | Reading:writing is >10:1, so reading wins even if writing is harder | 13-14 |
| No duplication (Beck's rules priority: tests pass > no dup > expressive > minimal entities) | Same logic/shape repeated in diff; copy-paste with tweaks | Duplication signals a missing concept; extract and name it | Fewer entities (classes/methods) is the LOWEST-priority rule, below the other three | 10-11 |
| Expressiveness / one thing per object or method | Class/method doing >1 job | Extract Method / split class | -- | 11 |
| Code is not clean without tests | New/changed logic with no unit/acceptance test | Flag missing tests for behavior changes | -- | 9 |
| Care for detail, complete error handling, consistent naming | Swallowed errors, leaks, races, inconsistent naming in same change | Flag inattention-to-detail items | -- | 8 |
| Minimal dependencies, clear minimal API, one way to do one thing | Several ways added for the same task; wide API/dependency surface | Reduce to one way | -- | 9 |
| Surprise-free ("each routine is pretty much what you expected") | Function body does something its name/context doesn't predict | Rename or restructure | -- | 11-12 |
| Mess slows everything; "later equals never" | "Will clean up later" / TODO-as-excuse for known-bad code | Do not accept known mess on schedule pressure | Authors say schedule pressure is not a valid reason; mess makes you slower immediately | 3-6 |
| Small early abstractions around common ops (e.g., find-in-collection) | Raw collection/storage detail leaked across call sites | Wrap behind a tiny abstraction so impl can change | Only "a few fairly simple ways" needed; don't implement arbitrary behavior | 11 |

## Ch.2 Meaningful Names

| Rule | Detectable smell | When to FIX | LIMITS / exceptions | p. |
|---|---|---|---|---|
| Intention-revealing names | Name needs a comment (`int d; // days`); magic indexes/values (`x[0]==4`); vars like `theList`, `list1` | Name lacks why/what/unit; reader must know hidden context ("implicity") | Fine to rename later; cheap with tools | 18-19 |
| Avoid disinformation | `accountList` that is not a List; names like `hp`, `aix`; near-identical long names; `l`/`O` as vars | Name implies wrong type/meaning or is visually confusable | Even for real Lists, don't encode type in name (see Encodings) | 19-20 |
| Meaningful distinctions | `a1,a2`; `Product` vs `ProductInfo`/`ProductData`; noise words (`Variable`, `Table`, `NameString`, `theZork`); `getActiveAccount/Accounts/AccountInfo` | Two names differ only by noise/number; caller can't tell which to use | Prefix conventions ok if they carry real distinction | 20-21 |
| Pronounceable names | `genymdhms`, `DtaRcrd102`, `pszqint` | Can't be said aloud in conversation | -- | 21-22 |
| Searchable names | Single-letter names or bare numeric literals (`7`, `5`, `34`) used outside tiny scope | Used/seen in multiple places or needs grep-ability; use named constants | Single-letter OK only for locals in short methods; name length should match scope size; loop `i,j,k` ok (never `l`) | 22-23, 25 |
| Avoid encodings (Hungarian, `m_` prefix, `I` interface prefix) | `phoneString`, `m_dsc`, `IShapeFactory` | Type/scope baked into name | Obsolete given typed languages/IDEs; if one must be encoded, encode the implementation (`ShapeFactoryImp`), not the interface | 23-24 |
| Avoid mental mapping | Single-letter vars as placeholders (`r` = url sans host); `c` because `a`,`b` taken | Reader has to translate name to a concept | Loop counters with tiny scope are the accepted exception; "clarity is king" | 25 |
| Class names = nouns; avoid `Manager`, `Processor`, `Data`, `Info` | Verb class names; vague suffix classes | Rename to concrete noun | -- | 25 |
| Method names = verbs; `get/set/is` for accessors/predicates | Noun-named methods; non-verb actions | Rename | Follows javabean convention (language-specific) | 25 |
| Static factory methods over overloaded constructors | Overloaded constructors with ambiguous args | Use named factories (consider private ctors) | "Generally better", not absolute | 25 |
| Don't be cute | `HolyHandGrenade`, `whack()`, `eatMyShorts()` | Slang/jokes as names | -- | 26 |
| One word per concept | `fetch`/`retrieve`/`get` mixed; `Manager`+`Controller`+`Driver` mixed | Same concept, different words across codebase | Must be consistent so names stand alone without comments | 26 |
| Don't pun | `add` used for both "sum two values" and "insert into collection" | Same word, different semantics | One-word-per-concept applies only if semantics are truly equivalent | 26-27 |
| Solution-domain names (CS terms, patterns) for technical things | Invented names for queue/visitor/etc. | Use `JobQueue`, `AccountVisitor` | Reader is a programmer | 27 |
| Problem-domain names when no CS term exists | Meaningless names for domain concepts | Use domain term so a domain expert can be asked | -- | 27 |
| Add meaningful context | `state`, `number`, `verb` loose in a long method; unexplained groupings of vars | Group into class/function (`Address`, `GuessStatisticsMessage`); prefix only as last resort | Don't over-split just for context (see anti-over-eng) | 27-29 |
| No gratuitous context | `GSD` prefix on every class; `GSDAccountAddress` | Strip redundant prefixes | Shorter is better "so long as it is clear"; add no more context than needed | 29-30 |
| Rename freely | Fear of renaming | Rename when better name found | Don't be stopped by surprising teammates | 30 |

## Ch.3 Functions

| Rule | Detectable smell | When to FIX | LIMITS / exceptions | p. |
|---|---|---|---|---|
| Small; then smaller | Long function (~>20 lines "hardly ever"; 100+ is a red flag); nested blocks | Function mixes concerns, has sections/nesting | Author admits no research backs it, only experience; lines ~<150 chars | 34-35 |
| Blocks/indent | Nested if/while bodies >1 line; indent depth >2 | Make block body a descriptive call | -- | 35 |
| Do one thing (all steps one level below the name) | Can extract a function whose name is not merely a restatement of the code; function has sections (declarations/init/sieve) | When extraction yields a meaningfully named sub-step | Stop when extracting only restates the code (e.g., `includeSetupsAndTeardownsIfTestPage`) | 35-36 |
| One level of abstraction per function | High-level call mixed with low-level detail (`.append("\n")`) | Mixed levels; details accreting | -- | 36 |
| Stepdown rule | Callees defined far from/above callers; no top-down narrative | Order so each function is followed by those one level down | -- | 37 |
| Switch/if-else chains | `switch` on type code, repeated in several functions | Duplicated across functions, or grows when types are added: polymorphism + factory | Tolerable if appears once, creates polymorphic objects, hidden behind inheritance; "every circumstance is unique" | 37-39 |
| Descriptive names (long ok) | Short enigmatic function name; comment standing in for name | Rename; try several names | Long descriptive name > short enigmatic name > long comment; keep phrasing consistent across siblings | 39-40 |
| Arguments: 0 best, 1, 2, avoid 3, 4+ needs special justification | Param lists >2-3; hard to order args | Wrap related args into object; make dyad a method/field | Points, `assertEquals(1.0, amt, .001)` are accepted dyads/triads; dyads "aren't evil"; varargs treated as one arg | 40-43 |
| Monadic forms: question, transform, or event | Single arg that fits none | Rename/restructure; event form needs clarity | -- | 41 |
| No flag (boolean) arguments | `render(true)` | Split into two functions | Author kept one only to limit refactor scope | 41 |
| No output arguments | `appendFooter(StringBuffer s)` mutating the arg | Return value, or mutate owner (`report.appendFooter()`) | Pre-OO necessity; `this` acts as the output arg | 41, 45 |
| No side effects / hidden temporal coupling | Function named `check*` that also mutates (e.g., `Session.initialize()`) | Hidden change to params, fields, globals | If coupling unavoidable, say so in name (but that violates do-one-thing) | 44 |
| Command-query separation | `if (set(attr, val))` - function changes state AND returns status | Split into command and query | -- | 45-46 |
| Exceptions over error codes | `if (op() == E_OK)` nesting; shared `Error` enum | Replace codes with exceptions; avoids dependency magnet | -- | 46-48 |
| Extract try/catch bodies; error handling is one thing | try/catch with logic in body; code after catch | Extract bodies; `try` should be first statement, nothing after catch/finally | -- | 46-47 |
| DRY | Same algorithm repeated (4x in Listing 3-1) | Extract; duplication = bloat + N-fold change + omission risk | "May be the root of all evil" (rhetorical) | 48 |
| Single entry/exit (Dijkstra) | Complaint about multiple `return`/`break`/`continue` | Do NOT demand it in small functions | Benefit only in large functions; occasional multi-return/break/continue "does no harm", can be clearer; `goto` only in large funcs, avoid | 48-49 |
| Write first draft messy, then refine under tests | Refactor with no tests | Refactor only with tests passing | Nobody writes it clean on first pass | 49 |

## Ch.4 Comments

| Rule | Detectable smell | When to FIX | LIMITS / exceptions | p. |
|---|---|---|---|---|
| Comments as last resort ("failure to express in code"); don't comment bad code - rewrite it | Comment explaining a confusing block | Rename/extract so comment is unneeded | Comments sometimes necessary; best is the one you found a way not to write | 53-55 |
| Comments rot/lie | Comment far from the code it describes, or stale vs. diff | Diff changes code but not adjacent comment | Inaccurate comments worse than none | 54 |
| Explain in code | `// eligible?` above compound condition | Replace with named function/variable (`isEligibleForFullBenefits()`) | -- | 55, 67 |
| Redundant / noise comments | `/** Default constructor. */`, `/** The day of the month. */`, `@return the day`, restating code | Delete | Scary noise: copy-paste errors in them | 60-66 |
| Misleading comments | Comment subtly differs from behavior | Fix or delete | -- | 63 |
| Mandated comments (javadoc on every function/var) | Boilerplate `@param` for obvious params | Delete | Policy requiring them is "just plain silly" | 63 |
| Journal / changelog comments; bylines (`/* Added by Rick */`) | Edit history in header | Delete; VCS has it | Pre-VCS habit | 63-64, 68 |
| Commented-out code | `//` dead code lines | Delete | VCS remembers; others won't dare delete it | 68-69 |
| Don't use a comment where function/variable works | Comment above long expression | Extract variable/function | -- | 67 |
| Position markers (`// Actions ////`) | Banner comments | Remove in general | Rare, sparing use OK when benefit is significant | 67 |
| Closing-brace comments (`} // while`) | Brace labels | Shorten function instead | Only plausible for long, deeply nested functions | 67-68 |
| HTML in comments | `<p/>`, `<pre>` in source comments | Remove; tool should format | -- | 69 |
| Nonlocal information | Comment describes a default/behavior defined elsewhere (`Defaults to 8082`) | Move/remove | Comment must describe nearby code | 69-70 |
| Too much information | Pasted RFC text, history essays | Cut; keep reference | -- | 70 |
| Inobvious connection | Comment needs its own explanation (`+200` bytes, filter byte) | Clarify or fix code | -- | 70 |
| Function headers / non-public javadoc | Header on a short function; javadoc on internal code | Rely on a good name; drop javadoc | Javadoc for PUBLIC API is good - but must still be accurate/local | 59, 70-71 |
| Mumbling | Comment needing other modules to decode (`// No properties files means all defaults are loaded`) | Rewrite until self-sufficient or delete | -- | 59-60 |
| **Good comments** (keep): legal header; informative (regex format; abstract-method return); intent/rationale; clarification of unalterable library/arg values; warning of consequences (`not thread safe`, slow test); TODO; amplification (`trim is important`); public-API javadoc | -- | Don't flag these | Informative: prefer renaming first; clarification: risk of being wrong, verify; legal: reference license, no legal tomes, collapse; TODO: not an excuse for bad code, prune regularly; javadoc: must not mislead | 55-59 |

## Anti-over-engineering signals

- Rule 4 of Beck's simple code (minimize classes/methods) is last priority (p.10) - but it exists: don't create entities with no payoff.
- Function extraction stops when the extracted name merely restates the code (p.36). Do not flag a 3-liner as "does more than one thing" if extraction would only paraphrase.
- Small-functions advice is experiential, "can't justify" with research (p.34); line counts (~20) are guidance, not a gate. Kent Beck's 2-4 line example is idealized.
- Single-entry/exit rule: do not demand it for small functions; multiple returns/break/continue acceptable (p.49).
- Switch: tolerated when once, building polymorphic objects, hidden behind inheritance (p.38). Don't demand polymorphism for a single isolated switch.
- Early abstractions limited to "a few fairly simple ways" of doing the needed thing; don't implement arbitrary behavior (p.11).
- Code should contain "only what is necessary," matter-of-fact not speculative (p.9); minimal/smaller is better (p.9).
- Names: add no more context than necessary; shorter is better if clear; no gratuitous prefixes (p.29-30). Single-letter OK in tiny scope; `i/j/k` loops fine (p.22, 25). Scope size drives name length.
- Argument objects: only when args are a real concept ("deserves a name of its own"), not just to hit a count (p.43). Dyads (Points) and some triads are legitimate.
- Comments: do not add them to clear code; do not demand javadoc on non-public code or mandate per-function docs (p.63, 71). Position-banner and closing-brace comments only for long funcs (p.67). But genuine "why"/intent/warning comments are good - don't strip them.
- Naming/refactoring noise: Boy Scout cleanup should be small and local (p.14); don't turn a feature PR into a sweeping rename/restructure.
- Book's own caveat: opinions are one school, "every circumstance is unique," authors violate their own rules (p.13, 39).

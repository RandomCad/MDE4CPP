# Plan: DiamondProblem model + test restructuring

## Context
`TestSuite/copyTest` holds the diamond class hierarchy (Base <- Sub1, Sub2 <- Merge, all with `init(i)`/`toString()`) and its tests as `testApplication` annotations. `TestSuite/externalCopyTest` holds the same tests but references `copyTest` via `references="../../copyTest/model/copyTest.ecore#/"`. The goal is to give the hierarchy its own model (`DiamondProblem`), test it level by level, and rebuild the copy tests on top of it. Tests live in `eAnnotations source="http://tu-ilmenau.de/sse/testApplication"` (`includes`, `testCase.<name>`). `src_gen`, `application/bin|include|test` and `.gradle` are gitignored, so only the `.ecore`, `build.gradle`, `settings.gradle`, `generate` and `generate.bat` files are committed.

Working tree note: `copyTest/model/copyTest.ecore` has uncommitted WIP (added `<limits.h>` include, a shortened `test1` that contradicts itself by asserting `e1` as both `3` and `1`, and a new `testCase.Base` with INT_MIN/-5/0/5/INT_MAX). I will not commit or modify that file in step 1 (it is "don't remove the old copy test"). I will use it as the template for the new tests and keep it out of commits via path-specific `git add`.

## Workflow rules (from the request)
- Before each of the 4 steps ends, propose the commit message with AskUserQuestion. If the user declines, propose a new one and ask again, and commit only once approved.
- Commit trailer: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`.
- Never push. Stage only the new or changed files for that step.

## Step 0 – Branch
`git switch -c feat/diamond-problem-tests` from `feat/ecore-test-application-annotation` (the WIP file carries over, so it stays uncommitted).

## Step 1 – New model `DiamondProblem` (commit 1)
Create `TestSuite/DiamondProblem/` by copying the layout of `copyTest/`:
- `model/DiamondProblem.ecore`: package `DiamondProblem`, nsURI `http://sse.tu-ilmenau.de/DiamondProblem`, nsPrefix `DiamondProblem`. It has the classes Base, Sub1, Sub2, Merge with their attributes and operations copied verbatim from `copyTest.ecore`. The `testApplication` annotation holds only the `includes` for now. Merge's `toString` body ends with `std::endl`, which is why expected strings end with `\n`; keep it as is.
- `model/generate`, `model/generate.bat`: copy from `copyTest/model/` and replace the model name.
- `build.gradle`, `settings.gradle`: copy from `copyTest/` and replace `CopyTest`/`copyTest` with `DiamondProblem`. The root `settings.gradle` auto-discovers `**/build.gradle`, so there is no registration step.
- Check `copyTest/build.gradle` for anything hand-written beyond generated boilerplate, and compare it with `externalCopyTest/build.gradle`.
- Skip `.aird` (Sirius diagram), `.project`, `.cproject`.
- Verify: run the `generate` script (or `gradlew generateModel --model=...`) in the background and check that `src_gen/DiamondProblem` is produced.

## Step 2 – toString tests per hierarchy level (commit 2)
Add `testCase.*` to the DiamondProblem annotation, modelled on the `testCase.Base` WIP (INT_MIN, -5, 0, 5, INT_MAX values):
- `toStringBase`: `Base` after `init(i)` -> `"b:<i>,"`.
- `toStringSub1`: `"b:<i>,s1:<i>,"`.
- `toStringSub2`: `"b:<i>,s2:<i>,"`.
- `toStringMerge`: `"b:<i>,s1:<i>,b:<i>,s2:<i>,m:<i>\n"`.
- `toStringMerge` stays value-parametrised via the five values as in `testCase.Base`.
- Subtype-access tests (`init` propagation and independent inits):
  - `initPropagatesFromMerge`: `Merge->init(i)` must propagate through every level, so all five fields (b, s1, b, s2, m) equal `i`. Check via `toString` and, where the API allows, via the getters on the `Sub1`/`Sub2`/`Base` views.
  - `initThroughSubtypes`: `merge->init(1)`, then `shared_ptr<Sub1>(merge)->init(2)` and `shared_ptr<Sub2>(merge)->init(3)`. Expected: `"b:2,s1:2,b:3,s2:3,m:1\n"`. This shows each branch is independently addressable and `m` is untouched.
  - `initThroughBase`: `Base` views reached through `Sub1` and `Sub2` (the conversion `Merge` -> `Base` directly is ambiguous because of non-virtual diamond inheritance), with `init(4)` via the Sub1 path and `init(5)` via the Sub2 path. If `init` is virtual, dispatch reaches `Sub1::init`/`Sub2::init` and sets `b` and `s1`/`s2` together, giving `"b:4,s1:4,b:5,s2:5,m:1\n"`. If it is not virtual, only the `b`s change: `"b:4,s1:2,b:5,s2:3,m:1\n"`. I will read the generated headers to see which one it is, and use that as the expectation, documenting the reason in a comment.
  - If a conversion does not compile or is not allowed, I will drop that case and say so in the commit message proposal.
- Build with the generated test application and run it (`application/test/DiamondProblemTest`) to confirm expectations.

## Step 3 – Rename externalCopyTest to externalDiamondProblemTest and point it at DiamondProblem (commit 3)
The new hierarchy tests (toString per level, not the subtype-access tests) are identical to those in DiamondProblem, so externalCopyTest no longer tests copying. Use `git mv` for the folder `externalCopyTest` -> `externalDiamondProblemTest` (name is my default, easy to change) and rename inside it: `model/externalCopyTest.ecore` -> `externalDiamondProblemTest.ecore` (package name, nsURI, nsPrefix), `build.gradle` (task and project names, `relatedModels = ['DiamondProblem','ecore']`, `dependsOn` compile/build DiamondProblem instead of CopyTest), `settings.gradle`, `generate`, `generate.bat`. Change the reference to `../../DiamondProblem/model/DiamondProblem.ecore#/`, the include to `DiamondProblem/impl/MergeImpl.hpp`, and set the test cases to the step 2 hierarchy tests. Delete stale ignored build output of the old folder only if it blocks the build. Check for other references to `externalCopyTest` with grep. Build and run to confirm internal and external give identical results.

## Step 4 – copyTest as an external test on DiamondProblem (commit 4)
- Rework `copyTest` so it has no own class hierarchy: `references="../../DiamondProblem/model/DiamondProblem.ecore#/"`, mirroring how `externalCopyTest` does it (`relatedModels = ['DiamondProblem','ecore']` and `dependsOn` `compileDiamondProblem`/`buildDiamondProblem` in its `build.gradle`, replacing `copyTest`).
- Remove the hierarchy from `copyTest.ecore` (classes Base/Sub1/Sub2/Merge), leaving an annotation-only package; update includes to `DiamondProblem/impl/MergeImpl.hpp` and `<limits.h>`.
- Cleanup: remove the commented `std::cout` lines and unused variables (`testResultN`, `m3`/`e2` where unused); tests with one purpose each.
- "Non-changing copy": the existing tests mix `*e1 = *m1` assignment and copies, and some assertions check shared/static state. Move them from comparing against a fixed `static` expected string to asserting `copy == copied`: create a copy (`copy()` and copy-constructor) of an initialised object, assert `toString()` equals the original's, then change the original (`init(...)`) and assert the copy is unchanged.
- Keep the WIP `Base` test content if still valid, and fold the WIP test1 into a consistent test (the current contradictory asserts must go).
- Update `externalCopyTest` references only if the tests there still need `copyTest` classes (they would then reference DiamondProblem too; confirm during implementation).

## Verification
For each step, regenerate (`generate` script or `gradlew generateModel`), build with `gradlew` in the TestSuite project, and run the produced test binary under `application/test/`. Run long builds in the background with output logged to the scratchpad. Final check: `git log --oneline` shows 4 commits, `git status` shows only the pre-existing WIP in `copyTest.ecore` (or its resolved form in commit 4).

## Open assumptions
- Branch name `feat/diamond-problem-tests`.
- The WIP in `copyTest.ecore` is superseded by step 4 and is left untouched until then.
- "Previous test suite" in step 3 means the committed `HEAD` copyTest tests.

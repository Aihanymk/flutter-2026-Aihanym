# NOTES — Practice 15: Interview Day

> Everything in `<…>` is something only I can fill in: what I saw, timed, heard or recorded. I do not invent it.

## Level 1 — Ninety seconds on GitHub

**Profile:** github.com/Aihanymk
- [ ] real name, photo, bio "Flutter developer · KBTU · 2026"
- [ ] pinned: `travel-planner` (Lab 2) and `flutter-2026-Aihanym` (all practices)

**Lab 2 repository:** [github.com/Aihanymk/travel-planner](https://github.com/Aihanymk/travel-planner)
- [ ] description: "Flutter REST client: countries from REST Countries, my trips on MockAPI, offline cache, signed Android release"
- [ ] topics: `flutter`, `dart`, `provider`
- [x] public; the README in the starter order: one sentence, two screenshots (catalogue, offline), run lines with `USE_FAKES`, architecture in five lines, 42 tests, team table, decisions
- [x] tree: `lib/core`, `lib/features`, `test` at the top; no `build/`, no `key.properties`, no `.jks`
- [x] no secrets in history: `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties -e keys.local` prints only `android/key.properties.example`
- [x] Release: [v1.0.1](https://github.com/Aihanymk/travel-planner/releases/tag/v1.0.1) "Travel Planner 1.0.1 (2)" with the arm64 APK; v1.0.0 before it
- [x] the change after v1.0.0 went through a pull request (#1)

**About the history.** The repository was made near the end, so most commits are from a few days, and `git log --oneline` reads like a plan only from there on. I cannot rewrite that now; the 12 Decisions in the README tell the plan instead. Next project: its own repository from day one, a branch and a PR per feature.

**Contribution graph:** <what the last two months look like, e.g. "commits on the day of each practice" or "one push per week">.
What a reviewer concludes from it: <…>

**My profile, 90 seconds, private window:**
- saw: <…>
- did not see / had to search for: <…>

**Classmate's profile (<name>), 90 seconds:**
- saw: <…>
- what I would ask them first (three sentences): <…>

## Level 2 — CV

- `docs/cv.pdf`: one page, the project paragraph with a link, skills split into "keep" and "learning" (`docs/cv.md` is its source text). No LinkedIn yet.
- A person who hires developers (a Flutter developer I know, middle/team lead) would ask first: "Your CV says sealed error types and 42 tests in Travel Planner. Explain simply how you isolated the network layer, so the tests run without internet and check specific errors like a 401 or a timeout."
  - My answer: the repositories sit behind interfaces, and `ApiClient` takes an `http.Client` in its constructor; the tests give it a `MockClient` that returns 401, 500, or throws a `SocketException` or `TimeoutException`, and the sealed `ApiException` makes each case a separate type the test can expect.
- A person who does not (my younger sister, not in IT) would ask first: "What does a signed, obfuscated Android release mean, and why does an app need a demo mode without internet if everyone has a connection?"
  - What it taught me: the CV line is written for developers. For everyone else it needs one plain sentence: "the app is ready to install and update like a store app, and it can be shown anywhere, even with no Wi-Fi in the exam room".

## Level 3 — Twenty questions

- Written in `INTERVIEW.md`. Checked against the slides; wrong or vague: **10** (missed that Provider is built on `InheritedWidget`) and **15** (the slides stress type promotion, `?.` and `??`; I talked mostly about `!`). Both rewritten.
- Pair practice with Aknur, 10 rounds each. Starred (over 40 s or "it depends"): **3**, **12**, **16**. On 3 and 16 I listed every place in the project instead of one; 12 began with "it depends".
- **Recording** (5 answers: 3, 7, 10, 13, 18). Two things I would change:
  1. Pace: I rush the definition in one breath, then pause for 3–4 seconds before the "one level deeper" sentence while I remember the code. Fix: slow the first sentence down, and decide the deeper fact before I start.
  2. Length and fillers: moving from theory to my code, I add "ну" and "как бы", and answer 13 (`ApiException`, sealed classes) grew to almost a minute. Fix: one file, one fact, stop.

## Level 4 — Three warm-ups (20 minutes each, timer on)

| Warm-up | Folder | How far I got in 20 min | Where I stalled | What I'd say at minute 18 |
|---|---|---|---|---|
| 1 Counter + ChangeNotifier + 2nd screen | `warmups/warmup1_counter` | <…> | <…> | <…> |
| 2 List from a failing fake repo | `warmups/warmup2_list` | <…> | <…> | <…> |
| 3 Form + validators + unit test | `warmups/warmup3_form` | <…> | <…> | <…> |

**Warm-up 2, second attempt (two days later, without looking):**
first attempt <… min>, second attempt <… min>, difference **<… min>**.
Plan in the first two minutes without hesitation: <yes / no>.

## Level 5 — Stories

The three stories are in `INTERVIEW.md`. Told to the group: <which one>, timed <… s>.

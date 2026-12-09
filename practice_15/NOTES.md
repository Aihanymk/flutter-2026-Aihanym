# NOTES — Practice 15: Interview Day

> Everything in `<…>` is something only I can fill in: what I saw, timed, heard or recorded. I do not invent it.

## Level 1 — Ninety seconds on GitHub

**Profile:** github.com/Aihanymk
- [x] real name and bio "Flutter developer · KBTU · 2026"
- [ ] photo: still the default avatar
- [x] pinned: `meal-planner` (final project) and `travel-planner` (Lab 2), both with descriptions

**Lab 2 repository:** [github.com/Aihanymk/travel-planner](https://github.com/Aihanymk/travel-planner)
- [x] description: "Flutter REST client: countries from REST Countries, my trips on MockAPI, offline cache, signed Android release"
- [x] topics: `flutter`, `dart`, `provider`
- [x] public; the README in the starter order: one sentence, two screenshots (catalogue, offline), run lines with `USE_FAKES`, architecture in five lines, 42 tests, team table, decisions
- [x] tree: `lib/core`, `lib/features`, `test` at the top; no `build/`, no `key.properties`, no `.jks`
- [x] no secrets in history: `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties -e keys.local` prints only `android/key.properties.example`
- [x] Release: [v1.0.1](https://github.com/Aihanymk/travel-planner/releases/tag/v1.0.1) "Travel Planner 1.0.1 (2)" with the arm64 APK; v1.0.0 before it
- [x] the change after v1.0.0 went through a pull request (#1)

**About the history.** The repository was made near the end, so most commits are from a few days, and `git log --oneline` reads like a plan only from there on. I cannot rewrite that now; the 12 Decisions in the README tell the plan instead. Next project: its own repository from day one, a branch and a PR per feature.

**Contribution graph:** 76 contributions in the last year. Almost empty until late November: one day in February, one in September; then a dense block in the last two weeks of November and early December (four new repositories on Dec 3–8, 44 commits in December, pull requests in a team project).
What a reviewer concludes from it: the course practices were done, but they are not visible as steady work; most of the history is a short burst at the end. Next time: commit each practice on the day I do it, with my own email, so the graph shows the semester.

**My profile, 90 seconds, private window:**
- saw: my name and bio "Flutter developer · KBTU · 2026"; two pinned repositories with clear descriptions (meal-planner and travel-planner, both Dart); December activity with pull requests in kassymkuralay/bis-project (one with 2 review comments).
- did not see / had to search for: there is no photo (the default avatar), no location and no links; the course repository flutter-2026-Aihanym is not pinned, so the practices are one click further; and my personal website and smart-campus-room-checker are visible in the activity but not explained anywhere on the profile.

**Classmate's profile (Kassym Gulnaz, @gu1nazz), 90 seconds:**
- saw: a real photo, name and pronouns; bio "KBTU`28 Flutter developer · KBTU · 2026", location KBTU, LinkedIn and Telegram links; two pinned repositories: flutter-2026-Gulnaz (with a clear description: practices 11–15 and Lab 2 Reading Tracker, offline cache, tests, signed APK) and java_oop; 180 contributions in the last year, spread over Sep–Nov and a busy December (76 commits, 62 of them in the Flutter repo), plus a pull request to a classmate's team project.
- did not see / had to search for: Lab 2 has no repository of its own, so the Reading Tracker is hidden inside the course repository and I could not see its README or screenshots from the profile; java_oop has no description; the bio repeats "KBTU" and has a stray backtick in "KBTU`28".
- what I would ask them first (three sentences): Your Reading Tracker lives inside the course repository — how do I run just that app, and would you move it into its own repository with screenshots in the README? You opened a pull request in bis-project that got two comments — what did the reviewers ask you to change, and did you agree? And what is java_oop, since it is pinned but has no description?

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

The three stories are in `INTERVIEW.md`. Told to the group: **the bug story** (emoji that broke the decoder), in five beats:

1. **Symptom:** two of 37 tests failed with "Contains invalid characters".
2. **Wrong first guess:** the test fixture was broken; I wanted to delete the 🇰🇿 and ₸ from it.
3. **What found it:** the stack trace pointed into Latin-1 inside `package:http`; `response.body` falls back to Latin-1 when the server sends no charset, so the real app would have shown garbage.
4. **The fix:** `jsonDecode(utf8.decode(response.bodyBytes))`, and tests send bytes, like a server.
5. **The habit:** real non-ASCII data in test fixtures, and I read the trace before I "fix" a test.

**Timed: about 2 minutes.** The aim was 50–70 seconds, so it was about twice too long: I explained every beat in detail instead of one sentence each.

The group asked:
- "If the server sends another encoding, won't `utf8.decode` crash? Did you pass `allowMalformed: true`?" — No, on purpose. JSON between systems must be UTF-8 (RFC 8259), so anything else is a broken answer. `utf8.decode` throws `FormatException`, `ApiClient.decode` turns it into `BadResponseException`, and the screen shows "Unexpected data" with Retry. `allowMalformed` would silently show `�` instead of an error.
- "Why not add `Content-Type: application/json; charset=utf-8` in the test instead of switching to `bodyBytes`?" — Because the test would pass and the app would stay broken: a real server may send no charset, and `response.body` would fall back to Latin-1. The fix belongs in the app (always UTF-8 from bytes); the test sends bytes with no charset header on purpose, which is exactly the dangerous case.

What I would tell differently:
1. One sentence per beat, five beats, one minute; details only when someone asks.
2. Put the "header" answer inside beat 4 ("I fixed the app, not the test: adding a charset header would hide the bug"), since it is the first thing developers ask.

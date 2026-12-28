# tsqltap marketing results log

One entry per week, newest first. Record the numbers the same way each time (commands below), say what was posted where, and compare against [STRATEGY.md](./STRATEGY.md)'s targets. Record misses as honestly as hits.

## How each number is measured

```bash
# PyPI (pypistats excludes known mirrors with mirrors=false)
curl -s https://pypistats.org/api/packages/tsqltap/recent
curl -s "https://pypistats.org/api/packages/tsqltap/overall?mirrors=false"   # daily figures
curl -s https://pypi.org/pypi/tsqltap/json | jq -r '.info.version'            # released version

# GitHub (14-day rolling windows: record every week or the data is lost)
gh api repos/semics-tech/tsqltap --jq '{stars:.stargazers_count,forks:.forks_count,watchers:.subscribers_count}'
gh api repos/semics-tech/tsqltap/traffic/views --jq '{count,uniques}'
gh api repos/semics-tech/tsqltap/traffic/popular/referrers
gh issue list -R semics-tech/tsqltap --state all --search "created:>=<date> -author:app/dependabot -author:semics-tech"
gh api -X GET search/code -f q='"tsqltap" filename:pyproject.toml' --jq .total_count   # dependents (1 = this repo)

# Search rank: Google signed out for "tSQLt alternative", "pgTAP SQL Server", "SQL Server unit testing pytest"
```

"PyPI, no-release week" means a 7-day window with no publish in it. Compare only those.

## Week 2: Mon 28 Dec 2026

**Numbers**

| Metric                          | Value                                      | vs week 1                                |
| ------------------------------- | ------------------------------------------ | ---------------------------------------- |
| PyPI, 21 to 27 Dec              | 176 (98, 24, 38, 10, 1, 4, 1)              | 142. Release week (0.1.1 on 21 Dec), not comparable |
| PyPI, 22 to 27 Dec (after release day) | 78 in 6 days                        | Christmas, and weekends still drop to 1 to 4 |
| Stars / forks / watchers        | 0 / 0 / 0                                  | no change                                |
| GitHub views, 14 days           | 16 views, 15 unique, all on 21 Dec         | 1 / 1                                    |
| Referrers, 14 days              | none recorded                              | no change                                |
| Outside issues / PRs            | 0 / 0                                      | no change                                |
| Context7                        | not indexed                                | no change                                |

**Honest read**

- All 15 visitors came on release day and went straight to the example files, the licence and `use-without-python.md`. Several of the paths end in `).`, which means they came from a site that turned the README's links into plain text and kept the closing bracket. Those visitors hit a 404. It looks like release-tracking sites or bots rather than people, and it left no referrer. It didn't repeat after the release.
- Outside the release day, nothing moved.

**Against the plan**

- `docs/tsqlt-alternative.md`: **not written.** Slipped a week.
- Context7: checked, tsqltap isn't indexed. `llms.txt` not drafted.

**Next (28 Dec to 3 Jan)**

1. Write `docs/tsqlt-alternative.md`. This is the one piece of work for tsqltap this week.

## Week 1: first check (Mon 21 Dec 2026)

Two days after the baseline, so this is a first reading, not a result.

**Numbers**

| Metric                              | Value                                   | vs baseline |
| ----------------------------------- | --------------------------------------- | ----------- |
| PyPI, 14 to 20 Dec (no release)     | 142 (27, 29, 27, 41, 15, 2, 1)          | 139         |
| Released version on PyPI            | **0.1.1** (21 Dec)                      | was 0.1.0   |
| Stars / forks / watchers            | 0 / 0 / 0                               | no change   |
| GitHub views, 14 days               | 1 view, 1 unique                        | no change   |
| Referrers, 14 days                  | none                                    | no change   |
| Outside issues / PRs                | 0 / 0                                   | no change   |

**Honest read**

- Downloads drop to 2 and 1 at the weekend. That looks like weekday automation, not people. It fits with one repo view in two weeks.
- Next week's figure will include the 0.1.1 release, so it can't be compared with this one.

**Against the plan**

- T1: the homepage is set and 0.1.1 shipped (#56, #57). `docs/tsqlt-alternative.md` isn't written yet.
- T2: **Awesome-SQLServer is dropped.** All six outside PRs since March are still open and none has merged, so a seventh would sit there too.

**Next (21 to 27 Dec)**

1. Write `docs/tsqlt-alternative.md`: tSQLt and tap side by side, every snippet run, gaps first.
2. Check whether Context7 indexes tsqltap, and draft `llms.txt`.

## Week 0: baseline (Sat 19 Dec 2026)

**Numbers**

| Metric                                  | Value                                         |
| --------------------------------------- | --------------------------------------------- |
| PyPI last 7 days (no release)           | 139                                           |
| PyPI last 30 days                       | 630                                           |
| PyPI daily, 11 to 18 Dec                | 17, (12 and 13 Dec missing), 27, 29, 27, 41, 15 |
| Released version on PyPI                | 0.1.0 (18 Oct). 0.1.1 is in the CHANGELOG but not on PyPI |
| Stars / forks / watchers                | 0 / 0 / 0                                     |
| GitHub views, 14 days                   | 1 view, 1 unique                              |
| Referrers, 14 days                      | none                                          |
| Clones, 14 days                         | 40, 31 unique (CI and agents)                 |
| Outside issues / PRs / discussions      | 0 / 0 / 0                                     |
| Dependents (GitHub code search)         | 0 outside this repo                           |

**Honest read**

- About 140 downloads a week with almost no repo visits means the downloads aren't people discovering the project. They can't be attributed to anyone, so they aren't the target metric. Stars, views and referrers are.
- tsqltap is listed automatically on the pytest plugin list, and the remote-sql-agent README links it. Nothing else points at it.
- The biggest leak: PyPI still serves 0.1.0, so anyone who does find it misses the GitHub Action, `tap.sql` and the 0.1.1 fixes.

**Next (21 to 27 Dec)**

1. Set the About-box homepage to the PyPI page.
2. Raise the 0.1.1 release with the dev routine as an issue.
3. Write `docs/tsqlt-alternative.md`.

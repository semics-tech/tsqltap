# tsqltap marketing strategy

_Written 2026-12-19. Owner: the OSS marketing chat. Results go in [RESULTS.md](./RESULTS.md) every week._

The question this plan answers: **can tsqltap get noticed by the SQL Server developers who'd use it?** Nobody outside the project has visibly found it yet. The first job is to make it findable where SQL Server testing is discussed and searched for, then to see whether anyone tries it. The decision date is **18 Jan 2027**.

## 1. Baseline (19 Dec 2026)

How each number was measured is in [RESULTS.md](./RESULTS.md#how-each-number-is-measured).

| Metric                                       | Today                                    | Notes                                                                                                   |
| -------------------------------------------- | ---------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| PyPI downloads, last 7 days (mirrors excluded) | 139                                      | pypistats `recent`. No release since 0.1.0 on 18 Oct, so this is a no-release week                       |
| PyPI downloads, last 30 days                 | 630                                      | daily figures range from 2 to 61, with no obvious pattern                                               |
| Latest version on PyPI                       | **0.1.0** (18 Oct)                       | the CHANGELOG records a 0.1.1 and several unreleased fixes that aren't on PyPI                          |
| GitHub stars / forks / watchers              | 0 / 0 / 0                                |                                                                                                         |
| GitHub views, last 14 days                   | 1 view, 1 unique                         | effectively nobody is visiting the repo                                                                 |
| GitHub referrers, last 14 days               | none                                     |                                                                                                         |
| GitHub clones, last 14 days                  | 40, 31 unique                            | CI and agents, not a demand signal                                                                      |
| Outside issues / PRs / discussions           | 0 / 0 / 0                                | all 15 issues were opened by the project                                                                |
| Public repos depending on it                 | 0                                        | GitHub code search for `tsqltap` in `pyproject.toml`: only this repo                                    |
| pytest plugin list                           | listed automatically                     | the `Framework :: Pytest` classifier puts it on docs.pytest.org's plugin list                           |
| Links from our own projects                  | remote-sql-agent README (#142)           |                                                                                                         |

**Honest reading:** about 140 PyPI downloads a week with no release and no dependents, but only one repo view in two weeks. Those downloads aren't people who found the repo. They're most likely mirrors and scanners that pypistats doesn't filter out, or someone's CI. I can't attribute them, so **GitHub views, referrers and stars are the metrics that count here**, and they're all at zero. Nobody has been told about tsqltap yet.

## 2. Who it's for

1. **SQL Server teams who tried tSQLt and gave up**, or never started, because of the CLR requirement, the clunky API or slow maintenance (tSQLt's last push was May 2026). They already believe in database unit tests and want something lighter.
2. **Teams with a dacpac / SSDT project and a CI pipeline** who want each run to get a disposable SQL Server container, with nothing added to the dacpac.
3. **Postgres people who know pgTAP** and now work on SQL Server. "pgTAP for SQL Server" explains tsqltap in four words.
4. **DBAs who won't install Python.** `tap.sql` runs from SSMS or `sqlcmd` on its own, so the T-SQL library is useful even without the pytest runner.

**Not for:** teams that need tSQLt's full mocking surface today (spies, fake functions) or GUI test runners (Redgate SQL Test, dbForge). Azure SQL Database is untested.

## 3. Positioning

**One line:** _pgTAP-style tests for SQL Server: assertions in T-SQL, run by pytest, a fresh container every run. No CLR._

Proof points, in order:

1. **No CLR, nothing added to your dacpac.** This is the first objection to tSQLt, and tsqltap removes it.
2. **A disposable SQL Server container per run**, with `--tsqltap-keep` for fast local reruns.
3. **pgTAP's assertion style** (`results_eq`, `throws_ok`, `row_count_is`), which is proven and readable.
4. **It works without Python**: `tap.sql` from SSMS or `sqlcmd`.
5. A GitHub Action and an Azure Pipelines example ship with it.

**Against the alternatives:**

| Alternative                         | What it is                                                | Our honest line                                                                                         |
| ----------------------------------- | --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| tSQLt (467 stars)                   | The standard SQL Server unit-test framework; needs CLR     | Mature with a bigger mocking surface. tsqltap needs no CLR and gives every run a clean container.       |
| Redgate SQL Test / dbForge Unit Test | Commercial GUIs on top of tSQLt                           | Paid GUIs. tsqltap is free, CI-first and text-based.                                                    |
| tSQLt.Edge                          | tSQLt-compatible framework for SQL Server 2019/2022, NuGet | Same tSQLt API. tsqltap is pgTAP-style with pytest and containers.                                      |
| T-TEST (new, pure T-SQL)            | Announced on SQLServerCentral in 2026                     | Also no CLR. tsqltap adds the runner and disposable containers. Watch it: it's aimed at the same pain.   |

## 4. Channels worth trying

Everything that speaks for Oli or opens a PR on someone else's repo needs his yes first.

| Channel                                                                               | Why                                                                                                | Cost                                    | Note                                                                                          |
| ------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- | --------------------------------------- | --------------------------------------------------------------------------------------------- |
| **`docs/tsqlt-alternative.md`** (a comparison and migration page)                    | "tSQLt alternative" is the search phrase, and AI assistants answer it from pages like this         | a docs PR                               | Side-by-side tSQLt → tap code, plus honest gaps.                                              |
| **Ship 0.1.1 to PyPI**                                                                | The PyPI page shows 0.1.0 without the GitHub Action, `tap.sql` or the fixes. A release is news     | dev routine                             | Raised as an issue for the dev routine.                                                       |
| **Repo About box**                                                                    | No homepage set                                                                                    | free                                    | Point it at the PyPI page.                                                                    |
| **NajiElKotob/Awesome-SQLServer** (active April 2026)                                | The SQL Server awesome list that is still maintained                                               | one PR (Oli's yes)                      | **Dropped 21 Dec:** 0 of 6 outside PRs merged since March.                                                             |
| **SQLServerCentral forums** ("Testing" / "SQL Server Development")                    | Where T-TEST announced itself, and where SQL Server people discuss testing                         | one post (Oli's account, parked)        | Parked until Oli wants to post.                                                               |
| **r/SQLServer**                                                                       | The right audience                                                                                 | Oli's Reddit (parked)                   | Parked.                                                                                       |
| **Context7 / `llms.txt`**                                                             | So assistants know the API when someone asks "how do I unit test T-SQL without tSQLt"              | a docs PR; Context7 submission is a yes | Check whether Context7 already indexes it.                                                    |
| **Cross-links from our own projects**                                                 | remote-sql-agent already links it. MongoLite doesn't fit                                           | free                                    | Done where it fits.                                                                           |

## 5. Four-week plan (21 Dec 2026 to 17 Jan 2027)

Developer attention drops over Christmas, so the first two weeks are evergreen work.

| #   | Week          | Experiment                                                                      | Metric                                           | Target by 18 Jan                     |
| --- | ------------- | ------------------------------------------------------------------------------- | ------------------------------------------------ | ------------------------------------ |
| T1  | 21 Dec        | About-box homepage; `docs/tsqlt-alternative.md`; issue for a 0.1.1 PyPI release | page live; release shipped                       | both done                            |
| T2  | 28 Dec        | `llms.txt` and Context7 check; Awesome-SQLServer PR dropped                     | `llms.txt` live; indexed on Context7 or not      | `llms.txt` live                      |
| T3  | 4 Jan         | One community post (SQLServerCentral or r/SQLServer) if Oli says yes            | referrers from that site; stars                  | ≥ 10 unique visitors from it, +3 stars |
| T4  | 11 Jan        | Search check: "tSQLt alternative", "pgTAP SQL Server"                           | rank (Google, signed out)                        | repo or docs page in the top 20      |

### The decision on 18 Jan

Signs of traction (any two): 5 or more stars; 25 or more unique visitors in a 14-day window; one outside issue, discussion or PR; one public repo depending on `tsqltap`. If none move, tsqltap stays a tool for Oli's own projects and gets a light monthly check only.

# A tSQLt alternative for SQL Server unit tests

If you want to unit test T-SQL and tSQLt doesn't suit you, tsqltap is another way to do it. You still write tests in T-SQL. The difference is where they run: pytest starts a disposable SQL Server container, builds your database in it, runs the tests and throws it away.

This page covers when to stay with tSQLt, what changes if you move, and how to move one test class at a time.

## When to stay with tSQLt

- **You can't run Docker.** tsqltap's runner needs Docker and Python 3.12 or later. You can [install `tap` on its own](./use-without-python.md), but then you lose the container, the isolation and the CI report.
- **You run tests directly in Azure SQL Database or Managed Instance.** tsqltap tests against the SQL Server box engine in a container. Running `tap` in Azure SQL is untested.
- **You need to fake functions.** tSQLt has `FakeFunction`. tsqltap mocks tables and procedures only.
- **You have a large suite that works.** Rewriting it for its own sake isn't worth it.

tsqltap is also young (version 0.1), and far fewer people have used it.

## What's different

|                            | tsqltap                                                      | tSQLt                                                   |
| -------------------------- | ------------------------------------------------------------ | ------------------------------------------------------- |
| Where a test lives         | a `.test.sql` file                                           | a stored procedure in a test class schema               |
| What runs it               | `pytest`                                                     | `EXEC tSQLt.RunAll` inside the database                 |
| The server                 | a container started for the run                              | one you provide                                         |
| CLR                        | not needed                                                   | its install enables CLR on the server                   |
| Faked tables               | keep checks, defaults, keys and triggers unless you say not to | constraints are removed; defaults and identity are opt-in |
| Code that commits          | `isolation=snapshot` restores the database afterwards        | needs care, because tests run inside a transaction      |
| CI report                  | JUnit XML with one test case per assertion                   | XML output that you export from the database            |

## The same test in both

The procedure under test adds a trust, then calls `dbo.usp_Notify` with a message. We want to know that it notifies once, without writing a real notification.

With tSQLt:

```sql
EXEC tSQLt.NewTestClass 'TrustTests';
GO
CREATE PROCEDURE TrustTests.[test adding a trust notifies once]
AS
BEGIN
	EXEC tSQLt.FakeTable 'dbo.Trust';
	EXEC tSQLt.SpyProcedure 'dbo.usp_Notify';

	EXEC dbo.usp_AddTrust @TrustCode = 'T3', @RegionCode = 'X', @Name = N'Three';

	SELECT Message INTO #Actual FROM dbo.usp_Notify_SpyProcedureLog;
	SELECT TOP (0) * INTO #Expected FROM #Actual;
	INSERT #Expected (Message) VALUES (N'added T3');

	EXEC tSQLt.AssertEqualsTable '#Expected', '#Actual';
END;
```

With tsqltap, in `tests/sql/trust.test.sql`:

```sql
EXEC tap.fake_table N'dbo.Trust';
EXEC tap.spy_procedure N'dbo.usp_Notify';

EXEC dbo.usp_AddTrust @TrustCode = 'T3', @RegionCode = 'X', @Name = N'Three';

EXEC tap.results_eq N'SELECT Message FROM tap.[SpyLog_dbo_usp_Notify]'
	, N'VALUES (N''added T3'')'
	, N'adding a trust notifies once';
EXEC tap.throws_ok N'INSERT dbo.Trust (TrustCode, RegionCode, Name, OpenedOn, Score) VALUES (''T4'', ''X'', N''Four'', ''2026-01-01'', 500)'
	, 547, N'%CK_Trust_Score%'
	, N'the score check still applies on the fake table';
```

The second assertion passes because the fake table keeps its CHECK constraint. The cost of tsqltap's style is the doubled quotes: queries are passed as strings.

The tsqltap version runs in this repo's CI (`tests/sql/tsqlt_alternative_doc.test.sql`). The tSQLt version is there for comparison and isn't run.

## Which assertion replaces which

| tSQLt                              | tsqltap                                                                  |
| ---------------------------------- | ------------------------------------------------------------------------ |
| `AssertEquals`, `AssertEqualsString` | `tap.[is]` (strings compare case-sensitively)                          |
| `AssertNotEquals`                  | `tap.isnt`                                                               |
| `AssertLike`                       | `tap.matches`                                                            |
| `AssertEqualsTable`                | `tap.bag_eq`, or `tap.results_eq` when order matters                     |
| `AssertEmptyTable`                 | `tap.is_empty`                                                           |
| `AssertObjectExists`               | `tap.has_table`, `has_view`, `has_proc`, `has_function`                  |
| `ExpectException`                  | `tap.throws_ok`                                                          |
| `ExpectNoException`                | `tap.lives_ok`                                                           |
| `Fail`                             | `tap.fail`                                                               |
| `FakeTable`                        | `tap.fake_table` (add `@tsqlt_compatible = 1` for tSQLt's behaviour)     |
| `SpyProcedure`                     | `tap.spy_procedure`                                                      |
| `ApplyConstraint`, `ApplyTrigger`  | not needed: constraints and triggers are kept (foreign keys need `@keep_fks = 1`) |
| `FakeFunction`                     | no equivalent                                                            |

## Moving one class at a time

tsqltap can run an existing tSQLt suite and report it next to new tests. This bridge is experimental.

1. Publish tSQLt and your test classes as one of the dacpacs in `[tool.tsqltap]`.
2. Add a `.test.sql` file containing `-- tsqltap: tsqlt=all`, or `tsqlt=TrustTests` for a single class.
3. Run `uv run pytest`. Each tSQLt result appears as an assertion in the same report.
4. Rewrite a class when you next need to change it, then delete the old one.

To try it on an empty database first, follow the [quickstart](../README.md#quickstart-about-10-minutes). It takes about 10 minutes, plus the first download of the SQL Server image.

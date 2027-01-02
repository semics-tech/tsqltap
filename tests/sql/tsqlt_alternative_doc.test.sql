/* The example in docs/tsqlt-alternative.md. Keep the two in step. */
SET NOCOUNT ON;

EXEC tap.fake_table N'dbo.Trust';
EXEC tap.spy_procedure N'dbo.usp_Notify';

EXEC dbo.usp_AddTrust @TrustCode = 'T3', @RegionCode = 'X', @Name = N'Three';

EXEC tap.results_eq N'SELECT Message FROM tap.[SpyLog_dbo_usp_Notify]'
	, N'VALUES (N''added T3'')'
	, N'adding a trust notifies once';
EXEC tap.throws_ok N'INSERT dbo.Trust (TrustCode, RegionCode, Name, OpenedOn, Score) VALUES (''T4'', ''X'', N''Four'', ''2026-01-01'', 500)'
	, 547, N'%CK_Trust_Score%'
	, N'the score check still applies on the fake table';

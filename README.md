# BBMA CSAK Breakout EA

MT5 Expert Advisor. Current source: `BBMA_CSAK_Breakout.mq5` (v1.03). Historical snapshots are in `versions/`. See `CHANGELOG.md`.

Compile in MetaEditor and test in Strategy Tester/demo before live use. Compilation and backtesting have not yet been performed.

Trailing stop defaults: enabled, start 1000 points, distance 200 points.

Fibonacci modes: FIBO_HIGH_LOW=0 (default), FIBO_SWING=1 (signal plus InpSwingLookback preceding closed candles, default 10), FIBO_BODY=2 (open/close).

 v1.03 revision: added FIBO_BODY=2; retained numeric settings 0=high/low and 1=swing for compatibility. Compile/backtest pending.

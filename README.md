# BBMA CSAK Breakout EA

MT5 Expert Advisor. Current source: `BBMA_CSAK_Breakout.mq5` (v1.03). Historical snapshots are in `versions/`. See `CHANGELOG.md`.

Compile in MetaEditor and test in Strategy Tester/demo before live use. Compilation and backtesting have not yet been performed.

Trailing stop defaults: enabled, start 1000 points, distance 200 points.

Fibonacci modes: FIBO_CANDLE (default, full wick range) or FIBO_SWING (signal plus InpSwingLookback preceding closed candles, default 10).

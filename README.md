# BBMA CSAK Breakout EA

MT5 Expert Advisor. Current source: `BBMA_CSAK_Breakout.mq5` (v1.03). Historical snapshots are in `versions/`. See `CHANGELOG.md`.

Compile in MetaEditor and test in Strategy Tester/demo before live use. Compilation and backtesting have not yet been performed.

Trailing stop defaults: enabled, start 1000 points, distance 200 points.

Fibonacci modes: FIBO_HIGH_LOW=0 (default), FIBO_SWING=1 (signal plus InpSwingLookback preceding closed candles, default 10), FIBO_BODY=2 (open/close).

 v1.03 revision: added FIBO_BODY=2; retained numeric settings 0=high/low and 1=swing for compatibility. Compile/backtest pending.

## v1.04 — Retest entry
- Four entry modes: breakout, Mid BB, MA5/10 (default), Fibonacci 0.382–0.618.
- Retest uses subsequent closed candles, maximum 5 by default; optional rejection requires directional body and close beyond zone.
- Original Fibonacci anchors and SL/TP locked; MA50 rechecked on retest close. Cancel on opposite raw CSAK, SL/TP touch, expiry or existing position.
- One market-order attempt on next bar; pending setup is in memory only and resets on restart. No intrabar touch entry.
- Compilation and backtest pending.

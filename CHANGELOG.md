## v1.04 — Retest entry
- Four entry modes: breakout, Mid BB, MA5/10 (default), Fibonacci 0.382–0.618.
- Retest uses subsequent closed candles, maximum 5 by default; optional rejection requires directional body and close beyond zone.
- Original Fibonacci anchors and SL/TP locked; MA50 rechecked on retest close. Cancel on opposite raw CSAK, SL/TP touch, expiry or existing position.
- One market-order attempt on next bar; pending setup is in memory only and resets on restart. No intrabar touch entry.
- Compilation and backtest pending.

# Changelog

## v1.03
- Three selectable modes: full CSAK candle high/low (default), swing extreme to CSAK directional wick, or original candle body (open/close).
- Swing uses signal candle plus 10 preceding closed candles by default (configurable); no future bars or pivot confirmation.
- Chart Fibonacci and order TP/SL share the same anchors. KYP 1.618 and Invalid -0.618 unchanged.
- Entry and trailing rules unchanged. Compilation/backtest pending.

## v1.02
- Optional trailing stop on every tick, default enabled.
- Trigger at 1000 points, trail 200 points behind executable price (nominal initial lock 800 points).
- Only matching symbol and magic; preserve TP and never loosen SL.
- Respect broker stop/freeze distances and tick size; skip invalid modifications.
- Entry rules unchanged. Compilation and backtest pending.

## v1.01
- Require signal candle open and close on opposite sides of its closed-bar Mid BB (strict inequalities).
- Retain MA5/10 high/low and optional MA50 close filters.
- Remove previous-candle threshold checks and unused indicator reads.
- Preserve body Fibonacci, KYP TP, Invalid SL, inputs and execution logic.
- Static review only; MetaEditor compilation and MT5 backtest pending.

## v1.00
- Original supplied source archived under versions/.

 v1.03 revision: added FIBO_BODY=2; retained numeric settings 0=high/low and 1=swing for compatibility. Compile/backtest pending.

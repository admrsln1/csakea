# Changelog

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

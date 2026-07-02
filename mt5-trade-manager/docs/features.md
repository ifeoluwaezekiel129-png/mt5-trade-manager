# Features

---

## 🧮 Auto Lot Size Calculator

### What it does
Calculates the correct position size in real time and displays it on the panel. Updates every second.

### Formula
```
Recommended Lots = (Balance × RiskPercent%) ÷ (SL_Pips × PipValue_per_lot)
```

Where `PipValue_per_lot` is derived from the symbol's tick value, tick size, and point size — correctly handling 5-digit FX pairs (e.g. EURUSD), 3-digit pairs (e.g. USDJPY), metals (XAUUSD), and indices.

### Panel display
- **Risk %** — your configured risk percentage
- **SL Pips** — the stop-loss distance you entered as `ManualStopLossPips`
- **Rec. Lots** — the calculated lot size, rounded down to the broker's lot step
- **Risk $** — the exact dollar amount at risk with this lot size

### Use case
Before placing a trade, glance at "Rec. Lots" and enter that size. No spreadsheet, no mental arithmetic, no risk of over-sizing on a high-conviction trade.

---

## ⟳ Break-Even Button

### What it does
Moves the stop-loss of every open position on the current chart symbol to entry price plus a configurable buffer. Works on both buy and sell positions.

### Manual mode (button click)
Press the **Break-Even** button. All qualifying positions are updated immediately. A position whose SL is already at or beyond break-even is skipped.

### Automatic mode (`AutoBreakEven = true`)
The EA monitors every tick. The moment a position's profit exceeds `BreakEvenTriggerPips`, the SL is automatically moved to `openPrice ± BreakEvenBufferPips`. No button press required.

### Logic detail
- **Buy:** `newSL = openPrice + (BreakEvenBufferPips × point × pipFactor)`
- **Sell:** `newSL = openPrice − (BreakEvenBufferPips × point × pipFactor)`
- Existing SL that is already better than the new level is never moved backwards.

### Use case
You are in a 20-pip winning trade. Instead of watching the screen and manually dragging the SL line, press the button (or let auto-BE handle it) and walk away knowing the trade cannot close at a loss.

---

## ½ Partial Close

### What it does
Closes a configurable percentage (`PartialClosePercent`) of every open position on the chart symbol with a single button press.

### Volume calculation
```
closeVol = floor((position.Volume × PartialClosePercent%) ÷ lotStep) × lotStep
closeVol = max(SYMBOL_VOLUME_MIN, closeVol)
// Ensure at least SYMBOL_VOLUME_MIN remains open
if closeVol >= position.Volume:
    closeVol = position.Volume - SYMBOL_VOLUME_MIN
```

Volume is validated against both `SYMBOL_VOLUME_STEP` and `SYMBOL_VOLUME_MIN` before the broker request is sent, preventing order rejection.

### Use case
You have 4 open EUR/USD longs averaging +45 pips. Press **Partial Close** to bank 50 % of the gain across all four positions and let the rest run. One click, zero manual maths.

---

## ↕ Trailing Stop Manager

### What it does
Automatically adjusts the stop-loss of open positions to follow price as it moves in your favour. Toggle on/off at any time from the **Trail Stop** button.

### Fixed Pips mode (`TRAIL_FIXED`)
The SL trails `TrailingStopPips` behind the current bid (buy) or ask (sell). It moves only when price improves by at least `TrailingStepPips` — this prevents excessive broker requests on every tick.

```
Buy:  newSL = bid − (TrailingStopPips × pip)
      Move only if: newSL > currentSL + TrailingStepPips × pip
                    AND newSL > openPrice   ← in-profit guard
```

### ATR mode (`TRAIL_ATR`)
Uses a live `iATR(period)` reading multiplied by `ATR_Multiplier`. In high-volatility sessions the trail widens; in quiet periods it tightens. The step is set at 25 % of the current ATR value.

```
trailDist = ATR(14) × 1.5
stepDist  = ATR(14) × 0.25
```

### In-profit guard
The trailing stop only moves the SL when the new level is *beyond* the position's open price. This prevents the trail from placing a worse SL during the early moments of a trade.

### Use case
You enter a USD/JPY breakout trade. Enabling the ATR trail means you can set a target and forget — the SL chases the trend automatically and closes you out only if price reverses meaningfully.

---

## ⛔ Daily Max Loss Protection

### What it does
Compares current equity against the equity at the start of the trading day. If the difference breaches the configured limit, the EA halts all automated actions and optionally closes every open position.

### Threshold options
| Setting | Behaviour |
|---------|-----------|
| `DailyMaxLossPercent = 3.0` | Limit = day-open balance × 3 % |
| `DailyMaxLossDollars = 150` | Limit = $150 (overrides % when > 0) |

Setting `DailyMaxLossDollars > 0` takes priority and is preferred for prop-firm accounts with exact dollar drawdown limits.

### On breach
1. `g_TradingHalted` is set to `true`
2. Panel status bar changes to red: **⛔ TRADING HALTED – MAX LOSS**
3. MT5 `Alert()` fires a pop-up
4. If `StopTradingOnMaxLoss = true`, all open positions on the symbol are closed immediately
5. Auto break-even and trailing stop cease to operate

### Daily reset
At the start of each new calendar day (midnight broker time), `g_TradingHalted` resets to `false` and day-open balance/equity are re-captured. The trader starts fresh.

### Manual override
The **Halt/Resume** button toggles `g_TradingHalted` at any time — useful for re-enabling after a manual review, or for forcing a halt mid-session.

### Use case
A prop-firm trader with a 5 % daily drawdown limit sets `DailyMaxLossPercent = 4.5` as an early warning buffer. When hit, all positions close automatically and they cannot trade further that day — protecting their funded account.

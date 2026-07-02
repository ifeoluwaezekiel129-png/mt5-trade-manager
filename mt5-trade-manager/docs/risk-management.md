# Risk Management Guide

## Lot Size Formula

The position size formula used by the EA is the standard fixed-fractional position sizing model:

```
Risk Amount ($) = Account Balance × (RiskPercent / 100)

Pip Value (per lot) = (Tick Value / Tick Size) × Point × Pip Factor

Recommended Lots = Risk Amount / (Stop Loss Pips × Pip Value)
```

Then rounded **down** to the nearest lot step and clamped between `MinLotSize` and `MaxLotSize`.

### Example — EURUSD (5-digit broker)

```
Balance         = $3,679.89
RiskPercent     = 1.0 %
Risk Amount     = $36.80

Tick Value      = $1.00 (per pip, per standard lot)
SL Pips         = 20
Pip Value       = $10.00 / lot (standard for EURUSD)

Lots = $36.80 / (20 × $10.00)
     = $36.80 / $200.00
     = 0.184 → rounds down to 0.18 lots
```

This matches exactly what the panel displays in the screenshots.

### Instrument Pip Factor

| Instrument | Digits | Pip Factor | Notes |
|-----------|--------|-----------|-------|
| EURUSD, GBPUSD | 5 | ×10 | 5-digit FX |
| USDJPY, EURJPY | 3 | ×10 | 3-digit FX |
| XAUUSD (Gold) | 2 | ×1 | Price-quoted in USD per troy oz |
| US30, NAS100 | varies | ×1 | Index points |
| BTCUSD | 2 | ×1 | Crypto |

---

## Daily Loss Protection

### The Two Modes

**Percentage mode** (default):
```
Max Loss = Day-Open Balance × (DailyMaxLossPercent / 100)
```
Best for accounts where you think in percentage terms. Naturally scales as your account grows.

**Dollar mode** (`DailyMaxLossDollars > 0`):
```
Max Loss = DailyMaxLossDollars
```
Best for prop-firm accounts with a hard dollar drawdown limit.

### When Does It Trigger?

On every tick, the EA checks:
```
Today's Loss = Day-Open Equity − Current Equity
if Today's Loss >= Max Loss AND NOT already halted:
    → Halt all activity
    → Close all positions (if StopTradingOnMaxLoss = true)
    → Fire alert
```

Note it uses **equity** (not balance) for the loss calculation. This means unrealised losses in open positions count towards the daily limit — you cannot hide a loss by keeping a position open.

### Day Reset Logic

The "day" is defined by broker server time. At the first tick after midnight server time, the EA:
1. Resets `g_TradingHalted` to `false`
2. Re-captures the new day-open balance and equity
3. Logs the reset to the Experts journal

---

## Break-Even Risk Profile

When break-even is applied (either via button or auto), the position's theoretical risk profile changes:

```
Before BE:  Maximum loss = initial stop-loss distance × lot size × pip value
After BE:   Maximum loss = 0 (position cannot close at a loss)
            Minimum gain = buffer pips × lot size × pip value
```

A `BreakEvenBufferPips = 2` ensures the position always closes with at least a 2-pip gain even in a worst-case snap-back.

---

## Trailing Stop and Risk

When trailing is active, the position's risk is dynamic:

- **Before in-profit:** trailing does not move SL (in-profit guard prevents placing SL worse than open price)
- **Once profitable:** SL follows price, locking in progressively more profit
- **On reversal:** position closes at `(current price - trail distance)`, which in a sustained trend represents locked-in profit

### Choosing Trail Distance

| Style | Fixed Trail | ATR Mode |
|-------|------------|----------|
| Scalping (1–5 min) | 10–15 pips | ATR(7) × 1.0 |
| Day trading (15–60 min) | 20–30 pips | ATR(14) × 1.5 |
| Swing trading (4H–D1) | 50–100 pips | ATR(14) × 2.0 |

Wider trails survive noise but give back more profit. ATR mode auto-adapts, making it generally preferable for all-session trading.

---

## Prop Firm Configuration

For traders on funded accounts with strict rules:

```
RiskPercent          = 0.5     ← conservative to stay within daily limit
DailyMaxLossDollars  = 450     ← firm's exact dollar limit - safety buffer
StopTradingOnMaxLoss = true    ← mandatory: close everything
AutoBreakEven        = true    ← protect every trade once profitable
BreakEvenTriggerPips = 10      ← early protection
TrailingMode         = TRAIL_ATR
ATR_Multiplier       = 1.2     ← tighter trail to lock profit quickly
```

---

## General Risk Warnings

> **Trading foreign exchange and CFDs involves substantial risk of loss.**
>
> - This EA is a risk-management tool, not a profit guarantee
> - No position-sizing formula eliminates the risk of loss
> - Always test settings on a **demo account** before live deployment
> - Past performance of any settings profile is not indicative of future results
> - Never risk money you cannot afford to lose

# Recommended Settings Profiles

Choose the profile closest to your trading style and adjust from there. All profiles assume a standard USD-denominated account.

---

## Profile 1 — Prop Firm Challenger

For traders on funded accounts with strict daily drawdown rules (e.g. 4–5 % max daily loss).

```
=== RISK MANAGEMENT ===
RiskPercent          = 0.5
DailyMaxLossDollars  = [firm limit × 0.80]   ← 20% safety buffer below firm limit
StopTradingOnMaxLoss = true

=== LOT CALCULATOR ===
ManualStopLossPips   = 20

=== BREAK-EVEN ===
BreakEvenTriggerPips = 10
BreakEvenBufferPips  = 1
AutoBreakEven        = true      ← always protect entries automatically

=== PARTIAL CLOSE ===
PartialClosePercent  = 50

=== TRAILING STOP ===
UseTrailingStop      = true
TrailingMode         = TRAIL_ATR
ATR_Period           = 14
ATR_Multiplier       = 1.2       ← tighter trail, lock profit fast
TrailingStepPips     = 3
```

**Why:** The prop firm rules demand tight risk control. Auto break-even removes every risk-free trade from your max-loss calculation. ATR trailing locks profit during trending sessions.

---

## Profile 2 — FX Day Trader (London / NY Session)

For discretionary traders targeting 20–50 pip moves on M15 / H1 charts.

```
=== RISK MANAGEMENT ===
RiskPercent          = 1.0
DailyMaxLossPercent  = 3.0
StopTradingOnMaxLoss = true

=== LOT CALCULATOR ===
ManualStopLossPips   = 20

=== BREAK-EVEN ===
BreakEvenTriggerPips = 15
BreakEvenBufferPips  = 2
AutoBreakEven        = false     ← manual control: press button at your discretion

=== PARTIAL CLOSE ===
PartialClosePercent  = 50        ← take half at first target, trail the rest

=== TRAILING STOP ===
UseTrailingStop      = false
TrailingMode         = TRAIL_FIXED
TrailingStopPips     = 20
TrailingStepPips     = 5
```

**Workflow:** Enter trade → Wait for +20 pips → Press **Partial Close** (take 50 %) → Press **Break-Even** → Enable **Trail Stop** → Walk away.

---

## Profile 3 — Gold (XAUUSD) Trader

Gold moves in larger ranges. Pips must be scaled accordingly (1 pip on XAUUSD ≈ $0.10 per 0.01 lot).

```
=== RISK MANAGEMENT ===
RiskPercent          = 1.0
DailyMaxLossPercent  = 3.0
StopTradingOnMaxLoss = true

=== LOT CALCULATOR ===
ManualStopLossPips   = 50        ← Gold SL is typically 30–80 pips

=== BREAK-EVEN ===
BreakEvenTriggerPips = 30
BreakEvenBufferPips  = 5
AutoBreakEven        = true

=== TRAILING STOP ===
UseTrailingStop      = false
TrailingMode         = TRAIL_ATR
ATR_Period           = 14
ATR_Multiplier       = 2.0       ← Gold needs a wider trail due to volatility
TrailingStepPips     = 10
```

---

## Profile 4 — Conservative Swing Trader (H4 / D1)

Fewer trades, larger moves, less screen time.

```
=== RISK MANAGEMENT ===
RiskPercent          = 0.5       ← smaller risk per trade, larger SLs
DailyMaxLossPercent  = 2.0       ← conservative daily limit
StopTradingOnMaxLoss = false     ← prefer manual review before stopping

=== LOT CALCULATOR ===
ManualStopLossPips   = 80        ← swing SL is typically 50–150 pips

=== BREAK-EVEN ===
BreakEvenTriggerPips = 50
BreakEvenBufferPips  = 5
AutoBreakEven        = true

=== PARTIAL CLOSE ===
PartialClosePercent  = 33        ← take one-third at first target

=== TRAILING STOP ===
UseTrailingStop      = false     ← enable manually once trade is comfortably in profit
TrailingMode         = TRAIL_ATR
ATR_Period           = 14
ATR_Multiplier       = 2.5
TrailingStepPips     = 15
```

---

## Adjusting for Your Account Size

The lot calculator adjusts automatically as your balance changes. The only value you need to update before each trade is `ManualStopLossPips` to match your actual intended stop-loss distance for that specific setup.

| Trade type | Typical SL (pips) |
|------------|-------------------|
| Scalp (M1-M5) | 5 – 15 |
| Intraday (M15-H1) | 15 – 40 |
| Swing (H4-D1) | 50 – 150 |
| XAUUSD | 30 – 100 |
| US30/NAS100 | 50 – 200 |

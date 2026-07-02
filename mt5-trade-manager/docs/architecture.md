# Architecture

## File Structure

```
src/
└── MT5_Trade_Manager.mq5   (single-file EA, ~710 lines)
```

The EA is intentionally delivered as a single `.mq5` file with no external dependencies beyond the standard MQL5 library includes:
- `<Trade\Trade.mqh>` — `CTrade` for position modification and close
- `<Trade\PositionInfo.mqh>` — `CPositionInfo` for reading position properties
- `<Trade\AccountInfo.mqh>` — `CAccountInfo` for balance, equity

---

## Event Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                        MT5 RUNTIME                              │
│                                                                 │
│  OnInit()                                                       │
│    ├── trade.SetExpertMagicNumber(202400)                       │
│    ├── trade.SetTypeFilling(ORDER_FILLING_FOK)                  │
│    ├── iATR() handle (if TRAIL_ATR selected)                    │
│    ├── CaptureDayStart()  ── baseline balance + equity          │
│    ├── BuildPanel()       ── create all chart objects           │
│    ├── UpdatePanel()      ── populate values                    │
│    └── EventSetTimer(1)   ── 1-second refresh                   │
│                                                                 │
│  OnTick() [every broker tick]                                   │
│    ├── CheckDayReset()    ── midnight balance snapshot          │
│    ├── CheckDailyMaxLoss() ── equity vs threshold               │
│    ├── RunAutoBreakEven() ── (if AutoBreakEven = true)          │
│    ├── RunTrailingStop()  ── (if g_TrailingActive = true)       │
│    └── button flags       ── consume g_ClickBE / g_ClickPartial │
│          ├── RunBreakEven()                                     │
│          └── RunPartialClose()                                  │
│                                                                 │
│  OnTimer() [every 1 second]                                     │
│    └── UpdatePanel()      ── refresh all displayed values       │
│                                                                 │
│  OnChartEvent()                                                 │
│    └── CHARTEVENT_OBJECT_CLICK                                  │
│          ├── BTN_BE      → g_ClickBE = true                    │
│          ├── BTN_PARTIAL → g_ClickPartial = true               │
│          ├── BTN_TRAIL   → g_TrailingActive toggle             │
│          └── BTN_HALT    → g_TradingHalted toggle              │
│                                                                 │
│  OnDeinit()                                                     │
│    ├── EventKillTimer()                                         │
│    ├── DeletePanel()      ── ObjectsDeleteAll(0, "TM_")        │
│    └── IndicatorRelease() ── free ATR handle                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## Thread-Safety Pattern

MQL5 is single-threaded per chart, but `OnChartEvent()` and `OnTick()` can interleave. The EA uses a flag pattern to avoid executing trade operations inside `OnChartEvent()` (which is an event handler and should return quickly):

```mql5
// OnChartEvent sets a flag:
if(sparam == PFX+"BTN_BE") g_ClickBE = true;

// OnTick consumes it:
if(g_ClickBE) { RunBreakEven(); g_ClickBE = false; }
```

This ensures all CTrade calls happen inside `OnTick()` — the correct execution context.

---

## Global State Variables

| Variable | Type | Purpose |
|----------|------|---------|
| `g_DayStartBalance` | double | Balance at day open — used in risk % calc |
| `g_DayStartEquity` | double | Equity at day open — baseline for loss monitor |
| `g_LastDayBar` | datetime | Timestamp of current day's midnight — triggers reset |
| `g_TradingHalted` | bool | Blocks auto-BE and trailing when true |
| `g_TrailingActive` | bool | Trailing stop on/off state |
| `g_ClickBE` | bool | Flag: execute break-even on next tick |
| `g_ClickPartial` | bool | Flag: execute partial close on next tick |
| `g_ATR_Handle` | int | iATR indicator handle (INVALID_HANDLE when unused) |

---

## Panel Object Naming

All chart objects use the prefix `TM_` (defined as `#define PFX "TM_"`). This allows `ObjectsDeleteAll(0, "TM_")` to cleanly remove every panel object on deinit without affecting other objects on the chart.

Object names follow the pattern `TM_<SECTION>_<ELEMENT>`, e.g.:
- `TM_BAL_VAL` — balance value label
- `TM_BTN_BE` — break-even button
- `TM_DIV1` — first divider line

---

## Pip Factor Handling

A pip is 10 points for 5-digit FX (e.g. EURUSD with 5 decimal places) and 3-digit pairs (e.g. USDJPY with 3 decimal places). For all other instruments (indices, metals, etc.) a pip equals one point.

```mql5
int pipFactor = (digits == 5 || digits == 3) ? 10 : 1;
double pipDistance = pips * point * pipFactor;
```

This same `pipFactor` is applied consistently in:
- `CalculateLotSize()`
- `RunBreakEven()` / `RunAutoBreakEven()`
- `RunTrailingStop()`

This avoids the common bug of using different pip calculations in different parts of the same EA.

---

## Lot Calculation Detail

```mql5
pipValue = (tickValue / tickSize) * point * pipFactor;
lots     = riskAmount / (slPips * pipValue);
lots     = floor(lots / lotStep) * lotStep;   // round DOWN to step
lots     = clamp(lots, MinLotSize, MaxLotSize);
```

`MathFloor` (not `MathRound`) is used deliberately — always round down to avoid accidentally risking more than configured.

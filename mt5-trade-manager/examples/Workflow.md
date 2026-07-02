# Live Session Workflow

A step-by-step guide to using MT5 Trade Manager across a full trading session.

---

## Before the Session

### 1. Attach the EA

1. Drag **MT5 Trade Manager** onto your primary chart (e.g. EURUSD M15).
2. Set `RiskPercent` to your session risk target (e.g. `1.0`).
3. Set `DailyMaxLossPercent` to your session stop limit (e.g. `3.0`).
4. Enable **Allow Algo Trading** in the Common tab.
5. Click OK. Verify panel shows **● READY** in green.

### 2. Check the Daily Loss Monitor

Confirm the panel shows:
- **Today's Loss:** `$0.00`
- **Max Loss:** matches your limit
- **Remaining:** equals Max Loss (fresh day)

If the EA was already running from a previous session (e.g. overnight), check that a day-reset occurred (balance re-captured).

---

## Entering a Trade

### 3. Size Your Position

Before placing the order:

1. Look at your analysis — identify where your stop-loss will be placed.
2. Count the pip distance from entry to stop.
3. Set `ManualStopLossPips` in the EA inputs to that value.
4. Read **Rec. Lots** on the panel. This is your position size.
5. Read **Risk $** to confirm the dollar amount is acceptable.
6. Enter the trade with that exact lot size.

> **Example:** You want to buy EURUSD with a 20-pip stop.  
> Panel shows: Rec. Lots = **0.18 lots**, Risk $ = **$36.80**  
> You place a 0.18 lot buy order.

---

## Managing the Trade

### 4. Break-Even — When Price Moves in Your Favour

Once the trade is `BreakEvenTriggerPips` in profit:

**Manual:** Press the **⟳ Break-Even** button.  
**Automatic (if enabled):** The EA applies it without any action from you.

The SL moves to entry + 2 pips (buffer). The trade is now risk-free.

### 5. Partial Close — Banking the First Target

When price reaches your first take-profit level:

1. Press **½ Partial Close**.
2. 50 % of your position closes at market.
3. The remaining 50 % continues running with its SL already at break-even.

You have locked in profit and are riding the remainder for free.

### 6. Trail the Remainder

Once you want the remaining position to follow the trend:

1. Press **↕ Trail Stop** to enable trailing.
2. Panel status changes to **TRAIL: ON**.
3. The SL trails price automatically — no further action needed.
4. Press **↕ Trail Stop** again at any time to disable.

---

## Daily Loss Protection in Action

If the session goes badly:

- As losses accumulate, **Today's Loss** increases on the panel.
- **Remaining** decreases.
- When **Remaining** reaches zero, the EA fires an alert and halts.
- If `StopTradingOnMaxLoss = true`, all positions are closed automatically.
- Status bar turns red: **⛔ TRADING HALTED – MAX LOSS**.

You cannot override this with the action buttons (Break-Even, Partial Close, Trailing all check `g_TradingHalted`). Use **⛔ Halt/Resume** to manually re-enable if needed after reviewing your situation.

---

## End of Session

1. Disable trailing (press **↕ Trail Stop** — status shows TRAIL: OFF).
2. Close any remaining positions manually or let them run overnight.
3. The EA can remain attached overnight — it will reset automatically at midnight.

---

## Multi-Chart Use

If you trade multiple instruments:

- Attach the EA to each instrument's chart with appropriate settings.
- Each instance tracks its own daily loss baseline independently.
- The lot calculator updates automatically to the symbol of each chart.
- The Halt/Resume button affects only the EA instance on that chart.

---

## Quick Reference Card

| Action | How |
|--------|-----|
| Size a trade | Read "Rec. Lots" on panel (update `ManualStopLossPips` first) |
| Move SL to break-even | Press **⟳ Break-Even** |
| Close half the position | Press **½ Partial Close** |
| Start trailing the stop | Press **↕ Trail Stop** |
| Suspend all auto-actions | Press **⛔ Halt/Resume** |
| Check today's loss remaining | Read "Remaining" on panel |

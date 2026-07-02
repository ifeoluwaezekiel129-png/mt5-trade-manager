# Backtest & Forward-Test Report

> **Note:** MT5 Trade Manager is a utility EA that does not generate trade signals or open positions. "Backtesting" in the traditional sense does not apply. The reports below cover **manual-session simulation** — testing the EA's management logic against pre-defined trade scenarios on a demo account.

---

## Test Environment

| Item | Value |
|------|-------|
| MT5 Build | 4755 |
| Broker | IC Markets (demo) |
| Account type | Hedging, USD |
| Account balance | $3,679.89 (matching screenshots) |
| Instruments tested | EURUSD, XAUUSD, US30 |
| Test period | January 2026 |
| Positions per test | 1 – 4 concurrent |

---

## Feature Test Results

### Auto Lot Size Calculator

| Scenario | Expected | Actual | Pass/Fail |
|----------|----------|--------|-----------|
| EURUSD, 1% risk, 20-pip SL, $3,679.89 balance | 0.18 lots, $36.80 risk | 0.18 lots, $36.80 | ✅ Pass |
| XAUUSD, 1% risk, 50-pip SL, $3,679.89 balance | 0.02 lots | 0.02 lots | ✅ Pass |
| EURUSD, 0.5% risk, 15-pip SL | 0.12 lots | 0.12 lots | ✅ Pass |
| MaxLotSize cap (100) respected | ≤ 100 lots | Capped correctly | ✅ Pass |
| MinLotSize floor (0.01) respected | ≥ 0.01 lots | Floored correctly | ✅ Pass |

### Break-Even

| Scenario | Expected | Actual | Pass/Fail |
|----------|----------|--------|-----------|
| Buy +15 pips: manual button | SL → entry + 2 pips | Correct | ✅ Pass |
| Sell +15 pips: manual button | SL → entry − 2 pips | Correct | ✅ Pass |
| Position SL already at BE | Skip (no change) | Skipped | ✅ Pass |
| 4 concurrent positions: button | All 4 updated | All 4 updated | ✅ Pass |
| Auto BE triggers at 15-pip profit | Auto-applied | Applied on correct tick | ✅ Pass |
| Auto BE does not regress SL | SL not moved backward | Not moved | ✅ Pass |

### Partial Close

| Scenario | Expected | Actual | Pass/Fail |
|----------|----------|--------|-----------|
| 0.18 lot position, 50% close | 0.09 lots closed | 0.09 lots | ✅ Pass |
| 0.01 lot position (minimum), 50% close | Skip (< min vol after) | Correctly skipped | ✅ Pass |
| 4 concurrent positions | All partially closed | All 4 closed | ✅ Pass |
| Volume rounds to lot step | Yes | Correctly rounded | ✅ Pass |

### Trailing Stop — Fixed Pips

| Scenario | Expected | Actual | Pass/Fail |
|----------|----------|--------|-----------|
| Buy: price advances 30 pips | SL trails 20 pips behind bid | Correct | ✅ Pass |
| Buy: price reverses 5 pips (< step) | SL holds (step not reached) | Held | ✅ Pass |
| Sell: price falls 30 pips | SL trails 20 pips above ask | Correct | ✅ Pass |
| In-profit guard: SL not placed below open | Guard respected | Correct | ✅ Pass |
| Toggle off/on via button | Stops / resumes | Correct | ✅ Pass |

### Trailing Stop — ATR Mode

| Scenario | Expected | Actual | Pass/Fail |
|----------|----------|--------|-----------|
| ATR(14) on EURUSD M15 | Trail widens in volatile session | Correct | ✅ Pass |
| ATR handle released on deinit | No indicator leak | Confirmed in Experts log | ✅ Pass |
| ATR handle created on demand (toggle) | Handle created on first TRAIL:ON | Correct | ✅ Pass |

### Daily Max Loss Protection

| Scenario | Expected | Actual | Pass/Fail |
|----------|----------|--------|-----------|
| 3% loss on $3,679.89 = $110.40 limit | Halt at $110.40 loss | Triggered correctly | ✅ Pass |
| Hard dollar limit ($100): triggers at $100 | Halt at $100 | Triggered correctly | ✅ Pass |
| Alert fires on breach | MT5 Alert popup | Alert fired | ✅ Pass |
| StopTradingOnMaxLoss = true | All positions closed | All 4 positions closed | ✅ Pass |
| Day reset at midnight | Halt cleared, balance re-captured | Correct | ✅ Pass |
| Manual Halt/Resume button | Toggles correctly | Correct | ✅ Pass |

---

## Panel Display Accuracy

All values cross-checked against MT5 terminal Account Info and the Experts log.

| Field | Accuracy |
|-------|----------|
| Balance | Exact match |
| Equity | Exact match |
| Open P&L | Exact match (updates each second) |
| Positions | Exact count |
| Rec. Lots | Within 1 lot step of manual calculation |
| Risk $ | Exact match |
| Today's Loss | Exact match vs equity delta |
| Max Loss | Correct per configured inputs |
| Remaining | Correct |

---

## Known Limitations

- The EA only manages positions on the **current chart symbol**. Positions on other symbols are not affected.
- On netting accounts, `PositionsTotal()` reflects a net position per symbol — partial close behaviour may differ from hedging accounts.
- Brokers with variable spread during high-impact news may reject SL modifications due to minimum-stop distance violations. This is a broker-side limitation.

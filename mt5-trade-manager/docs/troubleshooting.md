# Troubleshooting

---

## Panel Does Not Appear

**Symptom:** EA loads without error but no panel is visible.

**Fixes (try in order):**
1. Check that "Allow Algo Trading" is enabled — right-click the chart → Expert Advisors → Properties → Common tab.
2. Check the panel position: `PanelX` and `PanelY` might place it off-screen. Reset both to `20`.
3. Right-click the chart → Chart Properties → tick "Show object names".
4. Open the Objects list (Ctrl+B) and search for `TM_`. If objects exist, they are off-screen — adjust `PanelX`/`PanelY`.
5. Remove and re-attach the EA.

---

## Compile Errors

**Symptom:** MetaEditor shows errors when compiling.

| Error message | Cause | Fix |
|--------------|-------|-----|
| `'ENUM_TRAIL_MODE' - undefined` | Old cached copy of the file | Download fresh from `src/` |
| `'strict' is not allowed` | Old `.mq5` file with MQL4 directives | Use the v2.01 source |
| `Cannot create indicator handle` | MT5 build too old | Update MetaTrader 5 |

---

## Positions Not Modified (Break-Even / Trailing)

**Symptom:** Panel shows positions, but clicking Break-Even does nothing; Experts log shows no action.

**Checks:**
1. **Symbol mismatch** — EA only manages positions on the chart's current symbol. If your positions are on GBPUSD and the EA is on EURUSD, nothing happens. Move the EA to the correct chart.
2. **Algo trading disabled** — the `CTrade` object requires algo trading permission. Enable it in properties.
3. **SL already better** — break-even skips positions whose existing SL is already at or beyond the break-even level.
4. **Broker won't allow modification** — some brokers reject SL changes if the new SL is too close to current price (minimum stop distance). Check the Experts log for error codes.

**Error code quick reference:**
| Code | Meaning |
|------|---------|
| 4756 | Invalid stop order — likely too close to price (broker min stop) |
| 10016 | Invalid stops — same as above |
| 10018 | Market is closed |
| 10019 | Not enough money |
| 10025 | Too many requests — step distance too small |

---

## Partial Close Rejected

**Symptom:** "Partial close FAILED" in Experts log.

**Common causes:**
- `closeVol` is below `SYMBOL_VOLUME_MIN` — the calculated close volume is smaller than the broker's minimum. Increase `PartialClosePercent` or the position size.
- `closeVol >= position.Volume` — after partial close there would be nothing left. The EA prevents this but logs a skip.
- Broker does not support partial closes on this instrument type (rare — affects some ECN accounts for indices).

---

## Daily Max Loss Not Triggering

**Symptom:** Equity has dropped below the limit but trading continues.

**Checks:**
1. `DailyMaxLossDollars` is set to a non-zero value and is very large — it overrides `DailyMaxLossPercent`. Check your inputs.
2. `g_DayStartEquity` may have been captured during a deep drawdown (e.g. EA was attached mid-session with positions already losing). The comparison uses day-open equity, not peak equity.
3. Open P&L is unrealised — check that `DailyMaxLossPercent` is set to a level that your unrealised loss has actually reached.

---

## Trailing Stop Not Moving

**Symptom:** `TRAIL: ON` shown on panel, but SL does not follow price.

**Checks:**
1. **In-profit guard** — trailing only moves SL when the new level is beyond the position's open price. If price has not moved enough in your favour, the guard prevents any move.
2. **Step distance** — SL only moves if price improves by at least `TrailingStepPips`. If the step is set too large, moves are infrequent.
3. **ATR mode — no data** — if ATR mode is selected but the ATR indicator returns no data (chart just opened, not enough bars), trailing is skipped. Switch to a chart with sufficient history.
4. **Halted** — if `g_TradingHalted = true` (daily loss or manual halt), trailing is paused.

---

## ATR Handle Error on Init

**Symptom:** EA fails to load; Experts log shows "ERROR: Cannot create ATR indicator handle."

**Cause:** `UseTrailingStop = true` and `TrailingMode = TRAIL_ATR` are set but the chart has insufficient history for the ATR period.

**Fix:** Switch to a chart with more candle history, or temporarily set `TrailingMode = TRAIL_FIXED` until the chart loads enough data, then switch back.

---

## Panel Values Show "---" and Never Update

**Symptom:** All panel value labels stay at `---` and do not refresh.

**Cause:** `OnTimer()` is not firing — this happens if the EA was compiled in an old MT5 build that had issues with `EventSetTimer()`.

**Fix:** Update MetaTrader 5, recompile, re-attach.

---

## Getting More Help

1. Check the [FAQ](faq.md) for common questions.
2. Enable verbose logging: the EA prints all actions to the **Experts** tab (Ctrl+T in MT5 terminal).
3. Open an issue using the [Bug Report template](../.github/ISSUE_TEMPLATE/bug_report.md), including your MT5 build number and the full Experts log.

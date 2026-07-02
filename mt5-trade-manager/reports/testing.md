# Testing Notes

## QA Methodology

MT5 Trade Manager is tested through **manual functional testing** on demo accounts. Automated unit testing is not supported natively in MQL5, so each feature is verified by direct observation on a live price feed.

---

## Test Checklist (v2.01)

Run this checklist after every code change before committing.

### Compile
- [ ] MetaEditor reports 0 errors, 0 warnings on clean compile
- [ ] EA attaches to chart without error in Experts log

### Panel
- [ ] Panel renders within chart bounds at default `PanelX=20, PanelY=50`
- [ ] All labels show correct initial values (not "---" after first tick)
- [ ] Panel updates every second (verified by watching Equity update)
- [ ] Status shows "● READY" in green on fresh attach
- [ ] Panel removed cleanly on EA removal (no orphan objects in Ctrl+B list)

### Lot Calculator
- [ ] `Rec. Lots` matches manual formula for EURUSD at configured `RiskPercent` and `ManualStopLossPips`
- [ ] `Risk $` matches `Balance × RiskPercent%`
- [ ] Lot is clamped to `[MinLotSize, MaxLotSize]`
- [ ] Lot rounds DOWN to lot step (never up)

### Break-Even (Manual)
- [ ] Button click modifies SL on all buy positions correctly (+buffer)
- [ ] Button click modifies SL on all sell positions correctly (−buffer)
- [ ] Position already at BE is skipped (no modification request sent)
- [ ] Mixed buy/sell positions: both handled correctly in one click

### Break-Even (Auto)
- [ ] Auto BE applies when buy position profit >= trigger pips
- [ ] Auto BE applies when sell position profit >= trigger pips
- [ ] Auto BE never moves SL backwards (regression test)
- [ ] Auto BE does not act when `g_TradingHalted = true`

### Partial Close
- [ ] 50% close executes on 0.18 lot position → 0.09 lots closed
- [ ] Volume rounds to lot step
- [ ] Volume respects `SYMBOL_VOLUME_MIN`
- [ ] Position with insufficient volume to partial close is skipped gracefully
- [ ] Experts log shows confirmation message per ticket

### Trailing Stop — Fixed
- [ ] SL trails bid on buy positions
- [ ] SL trails ask on sell positions
- [ ] SL only moves when improvement > step distance
- [ ] SL never placed below open price (in-profit guard) on buy
- [ ] SL never placed above open price (in-profit guard) on sell
- [ ] Toggle button turns trailing off and on
- [ ] Panel status shows "TRAIL: ON" / "TRAIL: OFF"
- [ ] Trailing pauses when `g_TradingHalted = true`

### Trailing Stop — ATR
- [ ] ATR handle created successfully when `TRAIL_ATR` selected
- [ ] ATR trail distance responds to volatility changes
- [ ] ATR handle released in `OnDeinit()` (check Experts log)
- [ ] Lazy handle creation on Trail button toggle works

### Daily Max Loss
- [ ] Halt triggers at correct equity level (% mode)
- [ ] Halt triggers at correct equity level ($ mode)
- [ ] `DailyMaxLossDollars > 0` overrides percentage mode
- [ ] Alert fires on breach
- [ ] Positions close on breach (when `StopTradingOnMaxLoss = true`)
- [ ] Positions NOT closed when `StopTradingOnMaxLoss = false`
- [ ] Halt/Resume button toggles state
- [ ] Day reset clears halt at midnight (test by temporarily setting `g_LastDayBar` or advancing demo clock)

### Deinit
- [ ] All panel objects removed (search for "TM_" in Ctrl+B → empty)
- [ ] ATR indicator handle released
- [ ] Timer stopped

---

## Regression Bugs (Fixed in 2.01)

These bugs existed in v2.00 and are verified fixed in v2.01:

| Bug ID | Description | Verify Fix |
|--------|-------------|------------|
| BUG-001 | `ENUM_TRAIL_MODE` declared after input using it — compile error | Compile: 0 errors |
| BUG-002 | `#property strict` invalid in MQL5 | Compile: 0 warnings |
| BUG-003 | `#property indicator_chart_window` invalid in EA | Compile: 0 warnings |
| BUG-004 | `g_TrailingActive` not set from `UseTrailingStop` input | Set input=true, verify TRAIL:ON on attach |
| BUG-005 | ATR handle always created, even in FIXED mode | Attach with TRAIL_FIXED: no ATR in Indicators list |
| BUG-006 | Trailing stop could place SL below open price | Enter buy, enable trail before in profit: SL stays at 0 until profitable |
| BUG-007 | Partial close rejected: missing SYMBOL_VOLUME_MIN check | Close 50% of 0.01 lot: gracefully skipped |
| BUG-008 | Inconsistent pipFactor between functions | Verify BE and trailing use same pip distance on EURUSD |
| BUG-009 | PANEL_H=480 too small: status bar outside background | Status bar visible inside panel at all window sizes |
| BUG-010 | Unused variables and dead code | No compiler warnings about unused vars |

---

## Platform Compatibility

| MT5 Build | Compile | Attach | Functions | Status |
|-----------|---------|--------|-----------|--------|
| 4755 | ✅ | ✅ | ✅ | Fully tested |
| 3900+ | ✅ | ✅ | ✅ | Expected compatible |
| < 2755 | ❓ | ❓ | ❓ | Not tested; may lack `PositionClosePartial` |

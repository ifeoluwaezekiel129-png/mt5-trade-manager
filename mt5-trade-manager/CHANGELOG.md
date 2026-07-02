# Changelog

All notable changes to MT5 Trade Manager are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).  
Versioning follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [2.01] – 2026-01-05

### Fixed
- **Critical:** `ENUM_TRAIL_MODE` was declared *after* the `input` block that references it — caused a compile error on strict MQL5 compilers. Moved enum before all input declarations.
- **Critical:** `#property strict` is MQL4-only and caused warnings/errors in MQL5. Removed.
- **Critical:** `#property indicator_chart_window` is invalid in an Expert Advisor context (only valid in Indicators). Removed.
- `g_TrailingActive` was never initialised from the `UseTrailingStop` input — trailing state was always `false` on load regardless of the input value.
- ATR indicator handle was created unconditionally in `OnInit()` even when `TrailingMode = TRAIL_FIXED`, wasting resources and potentially returning `INVALID_HANDLE` and blocking init. Handle now created on demand only when `TRAIL_ATR` mode is active.
- Trailing stop had no in-profit guard — it could trail the SL into a loss zone on initial placement. Added `newSL > PriceOpen()` (buy) and `newSL < PriceOpen()` (sell) checks.
- `RunPartialClose()` validated volume against `SYMBOL_VOLUME_STEP` but not `SYMBOL_VOLUME_MIN` — broker requests could be rejected. Now reads and respects `SYMBOL_VOLUME_MIN`.
- Pip value formula had an inconsistent second branch that applied an incorrect factor for 3/5-digit pairs. Unified to a single `pipFactor` variable used consistently across lot calc, break-even, and trailing functions.
- Unused global variables `g_ClickTrailToggle`, `g_ClickHaltToggle`, `g_PartialDone[]`, and local `MqlDateTime dt` removed to eliminate dead code.
- `PANEL_H` was `480` — not tall enough for all drawn content; the status bar rendered outside the background rectangle. Increased to `510`.

### Changed
- ATR handle is now lazily re-created when the Trail toggle button is pressed at runtime (in case the user switches trailing mode after load).
- Trailing step comparison for sell positions corrected: `newSL < curSL - stepDist` (was incorrectly using `>`).
- All division-by-zero guards tightened from `== 0` to `<= 0.0`.
- Panel version label updated to `v2.01`.

---

## [2.00] – 2025-12-20

### Added
- Initial public release.
- Interactive panel with account info, lot calculator, daily loss monitor, and four action buttons.
- Auto lot size calculator with pip-value-aware formula supporting all instrument types.
- Manual and automatic break-even with configurable trigger and buffer.
- Partial close button (configurable percentage).
- Fixed-pip and ATR-based trailing stop with toggle button.
- Daily max loss protection (percentage or fixed dollar) with auto-halt and alert.
- `EventSetTimer(1)` for 1-second panel refresh.
- Full `OnDeinit()` cleanup (panel objects and ATR handle).
- Magic number `202400` on all trade requests.

---

## [Unreleased]

### Planned
- Multiple magic number filtering (manage positions from a specific EA only)
- Symbol filter — apply actions to all open symbols, not just the chart symbol
- Keyboard shortcut support (hotkeys for BE and Partial Close)
- Risk-reward ratio display on panel
- Session time filter (London / New York / Asian)
- Configurable panel colour themes
- Export daily stats to CSV

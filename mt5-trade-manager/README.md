<div align="center">

# ⚡ MT5 Trade Manager

**A professional-grade Expert Advisor for MetaTrader 5 that puts complete risk management at your fingertips.**

[![MQL5](https://img.shields.io/badge/MQL5-Expert%20Advisor-blue?style=for-the-badge&logo=data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI+PHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0xMiAyTDIgN2wxMCA1IDEwLTV6TTIgMTdsOSA1IDktNXYtNWwtOSA1LTktNXoiLz48L3N2Zz4=)](https://www.mql5.com)
[![MetaTrader 5](https://img.shields.io/badge/MetaTrader-5-green?style=for-the-badge)](https://www.metatrader5.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)
[![Version](https://img.shields.io/badge/Version-2.01-purple?style=for-the-badge)](CHANGELOG.md)
[![PRs Welcome](https://img.shields.io/badge/PRs-Welcome-brightgreen?style=for-the-badge)](CONTRIBUTING.md)

*Auto lot sizing · Break-even automation · Partial close · ATR trailing stop · Daily loss protection*

---

![Trade Manager Panel](media/screenshots/panel-closeup.png)

*The Trade Manager panel on a live EURUSD M15 chart — balance, equity, P&L, lot calculator, and one-click controls all in one place.*

</div>

---

## 📑 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Quick Start](#-quick-start)
- [Panel Walkthrough](#-panel-walkthrough)
- [Input Parameters](#️-input-parameters)
- [How It Works](#️-how-it-works)
- [Screenshots](#-screenshots)
- [Documentation](#-documentation)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🔍 Overview

MT5 Trade Manager is a **non-trading utility EA** — it does not open positions automatically. Instead it sits on your chart and gives you a professional risk-management cockpit: real-time account stats, an instant lot-size recommendation, four one-click action buttons, and an always-on daily loss circuit breaker.

It is designed for active discretionary traders who already know *when* to trade but want to stop doing manual maths and manual stop-loss adjustments mid-session.

**Who it is for:**
- Forex, metals, and index day-traders using MT5
- Traders running fixed-percentage risk per trade
- Anyone who has ever blown a daily loss limit by accident
- Prop-firm traders needing strict drawdown control

---

## ✨ Features

### 🧮 Auto Lot Size Calculator
Calculates the correct position size in real time from your account balance, chosen risk percentage, and stop-loss distance. No spreadsheet needed. The recommended lot size and exact dollar risk update every second on the panel.

### ⟳ Break-Even Button (+ Auto Mode)
One click moves the stop-loss of **every open position** on the chart symbol to entry plus your configured buffer. An optional automatic mode monitors each trade tick-by-tick and applies break-even the moment price reaches your trigger distance.

### ½ Partial Close
Closes a configurable percentage (default 50 %) of every open position with a single button press. Volume is automatically rounded to the broker's minimum lot step and validated against `SYMBOL_VOLUME_MIN` before the request is sent.

### ↕ Trailing Stop Manager
Two trailing modes selectable from the panel:
- **Fixed Pips** — trails the stop-loss by a fixed pip distance with a configurable step size to avoid over-modification.
- **ATR-Based** — uses a live ATR reading × your multiplier so the trail widens naturally in volatile sessions and tightens in quiet ones.

Toggle trailing on/off at any time from the panel button.

### ⛔ Daily Max Loss Protection
Compares current equity against the day-open equity every tick. The moment the configured threshold is breached (expressed as a percentage of the day-open balance *or* a fixed dollar amount — your choice), the EA:
1. Halts all automated actions
2. Optionally closes every open position on the symbol
3. Displays a prominent red warning on the panel
4. Fires an MT5 `Alert()` pop-up

The halt resets automatically at the start of the next trading day.

---

## ⚡ Quick Start

### Requirements
| Item | Minimum |
|------|---------|
| MetaTrader 5 | Build 2755 or later |
| Account type | Any (demo or live) |
| Instruments | All — FX, metals, indices, crypto |

### Installation

1. **Download** `MT5_Trade_Manager.mq5` from [`src/`](src/).
2. In MetaTrader 5 open **File → Open Data Folder**.
3. Navigate to `MQL5/Experts/` and paste the file there.
4. Press **F5** in the MetaEditor (or click *Compile*) — you should see 0 errors, 0 warnings.
5. In MT5 drag **MT5 Trade Manager** from the *Navigator → Expert Advisors* panel onto any chart.
6. Enable **"Allow Algo Trading"** in the EA properties dialog.
7. Click **OK** — the panel appears immediately.

Full step-by-step guide with screenshots: [docs/installation.md](docs/installation.md)

---

## 🖥 Panel Walkthrough

```
┌─────────────────────────────────┐
│ ⚡ TRADE MANAGER          v2.01 │  ← header
├─────────────────────────────────┤
│ ACCOUNT                         │
│ Balance:          $3,679.89     │
│ Equity:           $3,811.17     │
│ Open P&L:          +131.28      │
│ Positions:              4       │
├─────────────────────────────────┤
│ LOT CALCULATOR                  │
│ Risk %:               1.0 %     │
│ SL Pips:             20 pips    │
│ Rec. Lots:          0.18 lots   │
│ Risk $:              $36.80     │
├─────────────────────────────────┤
│ DAILY LOSS MONITOR              │
│ Today's Loss:         $0.00     │
│ Max Loss:           $110.40     │
│ Remaining:          $110.40     │
├──────────────┬──────────────────┤
│ ⟳ Break-Even │  ½ Partial Close │
├──────────────┼──────────────────┤
│  ↕ Trail Stop │  ⛔ Halt/Resume  │
├──────────────┴──────────────────┤
│ ● READY              TRAIL: OFF │
└─────────────────────────────────┘
```

All values refresh every second via `OnTimer()`. Button presses are processed on the very next tick so there is no UI lag.

---

## ⚙️ Input Parameters

| Group | Parameter | Default | Description |
|-------|-----------|---------|-------------|
| Risk Management | `RiskPercent` | `1.0` | % of balance risked per trade |
| Risk Management | `DailyMaxLossPercent` | `3.0` | Daily loss limit as % of day-open balance |
| Risk Management | `DailyMaxLossDollars` | `0.0` | Hard dollar loss limit (overrides % when > 0) |
| Risk Management | `StopTradingOnMaxLoss` | `true` | Close all + halt when limit hit |
| Lot Calculator | `ManualStopLossPips` | `20` | SL distance used for lot calculation |
| Lot Calculator | `MinLotSize` | `0.01` | Floor for calculated lot size |
| Lot Calculator | `MaxLotSize` | `100` | Ceiling for calculated lot size |
| Break-Even | `BreakEvenTriggerPips` | `15` | Pips in profit before auto-BE activates |
| Break-Even | `BreakEvenBufferPips` | `2` | Extra pips beyond entry for the new SL |
| Break-Even | `AutoBreakEven` | `false` | Apply BE automatically (no button press needed) |
| Partial Close | `PartialClosePercent` | `50` | % of each position to close on button press |
| Trailing Stop | `UseTrailingStop` | `false` | Start trailing on EA load |
| Trailing Stop | `TrailingMode` | `TRAIL_FIXED` | `TRAIL_FIXED` or `TRAIL_ATR` |
| Trailing Stop | `TrailingStopPips` | `20` | Distance in fixed-pip mode |
| Trailing Stop | `TrailingStepPips` | `5` | Minimum improvement before SL moves |
| Trailing Stop | `ATR_Period` | `14` | Period for ATR calculation |
| Trailing Stop | `ATR_Multiplier` | `1.5` | Multiplier applied to ATR value |
| Panel | `PanelX / PanelY` | `20 / 50` | Panel screen position |

Full parameter reference: [docs/parameters.md](docs/parameters.md)

---

## 🛠️ How It Works

```
OnTick()
  │
  ├─ CheckDayReset()       → resets day-open balance/equity at midnight
  ├─ CheckDailyMaxLoss()   → compares equity drop vs limit; halts if breached
  ├─ RunAutoBreakEven()    → (if enabled) moves SL to entry when trigger hit
  ├─ RunTrailingStop()     → (if active) trails SL on every tick
  └─ button flags          → executes BE / partial close from panel clicks

OnTimer() [1 s]
  └─ UpdatePanel()         → refreshes all displayed values

OnChartEvent()
  └─ CHARTEVENT_OBJECT_CLICK → sets flags or toggles state
```

Architecture deep-dive: [docs/architecture.md](docs/architecture.md)

---

## 📸 Screenshots

| Panel close-up | Live chart view |
|:--------------:|:---------------:|
| ![Panel](media/screenshots/panel-closeup.png) | ![Chart](media/screenshots/chart-view.png) |

---

## 📚 Documentation

| Document | Contents |
|----------|----------|
| [Overview](docs/overview.md) | What the EA does and why |
| [Installation](docs/installation.md) | Step-by-step setup guide |
| [Features](docs/features.md) | Detailed feature explanations |
| [Parameters](docs/parameters.md) | Every input parameter explained |
| [Architecture](docs/architecture.md) | Code structure and event flow |
| [Risk Management](docs/risk-management.md) | Lot calc formula and daily loss logic |
| [Troubleshooting](docs/troubleshooting.md) | Common problems and solutions |
| [FAQ](docs/faq.md) | Frequently asked questions |
| [Recommended Settings](examples/RecommendedSettings.md) | Profiles for different trading styles |
| [Workflow](examples/Workflow.md) | How to use the EA in a live session |
| [Backtest Report](reports/backtest.md) | Performance data |
| [Testing Notes](reports/testing.md) | QA and validation log |
| [Changelog](CHANGELOG.md) | Version history |
| [Contributing](CONTRIBUTING.md) | How to contribute |

---

## 🤝 Contributing

Pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) before submitting.

For bugs use the [Bug Report](.github/ISSUE_TEMPLATE/bug_report.md) template.  
For feature ideas use the [Feature Request](.github/ISSUE_TEMPLATE/feature_request.md) template.

---

## ⚠️ Disclaimer

This software is provided for educational and informational purposes only. Trading foreign exchange and CFDs carries significant risk of loss. Past performance is not indicative of future results. Always test on a **demo account** before deploying on live capital. The author accepts no liability for any financial losses incurred through the use of this software.

---

## 📄 License

Distributed under the MIT License. See [LICENSE](LICENSE) for full terms.

---

<div align="center">

Made with ☕ for traders who value precision over guesswork.

⭐ **Star this repo if it saves you from a bad trade.**

</div>

# Installation Guide

## Prerequisites

- MetaTrader 5 (Build 2755 or later — check Help → About)
- A broker demo or live account connected to MT5
- MetaEditor (included with MT5 — press F4)

---

## Step 1 — Get the Source File

Download `MT5_Trade_Manager.mq5` from the [`src/`](../src/) directory.

**Option A — Direct download:**
Click the file → Raw → Ctrl+S (Save page as).

**Option B — Clone the repo:**
```bash
git clone https://github.com/YOUR_USERNAME/mt5-trade-manager.git
```

---

## Step 2 — Place the File in MetaTrader

1. In MetaTrader 5 press **Ctrl+Shift+D** (or File → Open Data Folder).
2. Navigate to: `MQL5` → `Experts`
3. Paste `MT5_Trade_Manager.mq5` into that folder.

> **Tip:** You can create a sub-folder, e.g. `Experts/TradeTools/`, to keep things organised.

---

## Step 3 — Compile

1. Open MetaEditor (F4 in MT5, or find it in the Start menu).
2. In the Navigator on the left, expand **Expert Advisors** and double-click `MT5_Trade_Manager`.
3. Press **F7** (Compile) or click the green Play button.
4. The Errors tab at the bottom should show: `0 error(s), 0 warning(s)`.

If you see errors, ensure you are using an up-to-date MT5 build (2755+) and that you downloaded the file from `src/` not from a cached copy.

---

## Step 4 — Attach to a Chart

1. In MT5, open the **Navigator** panel (Ctrl+N).
2. Expand **Expert Advisors**.
3. Drag **MT5 Trade Manager** onto any chart. A parameters dialog opens.
4. On the **Common** tab, tick **"Allow Algo Trading"** (the EA needs this to modify and close positions).
5. Adjust any inputs on the **Inputs** tab (see [Parameters](parameters.md)).
6. Click **OK**.

The panel appears in the top-left of the chart immediately.

---

## Step 5 — Verify

On the panel you should see:
- Your account **Balance** and **Equity**
- Calculated **Rec. Lots** based on your risk % and SL pips
- **Daily Loss Monitor** showing today's figures
- Four buttons: Break-Even, Partial Close, Trail Stop, Halt/Resume
- Status bar showing **● READY** in green

---

## Updating to a New Version

1. Replace `MT5_Trade_Manager.mq5` in your `MQL5/Experts/` folder.
2. Recompile in MetaEditor (F7).
3. Remove the old EA from the chart (right-click → Remove EA) and re-attach.

> Your input settings are not saved between versions; note them down or export via right-click → Save before removing.

---

## Troubleshooting Installation

| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| Compile errors | Old MT5 build | Update MetaTrader 5 |
| Panel does not appear | Algo trading not enabled | Enable on Common tab |
| EA disappears after restart | Settings not saved | Re-attach and configure |
| "EURUSD: Expert Advisor rejected" | Broker restrictions | Use a different broker account or check EA permissions |

More: [Troubleshooting](troubleshooting.md)

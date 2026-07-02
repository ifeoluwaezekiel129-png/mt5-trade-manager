# Input Parameters Reference

All parameters are set in the EA's **Inputs** tab when attaching to a chart or via right-click → Properties.

---

## Risk Management

| Parameter | Type | Default | Range | Description |
|-----------|------|---------|-------|-------------|
| `RiskPercent` | double | `1.0` | 0.1 – 10.0 | Percentage of account balance risked per trade. Used in the lot size formula. |
| `DailyMaxLossPercent` | double | `3.0` | 0.5 – 20.0 | Daily loss limit as a percentage of the day-open balance. Ignored when `DailyMaxLossDollars > 0`. |
| `DailyMaxLossDollars` | double | `0.0` | 0.0+ | Hard daily loss limit in account currency. Set to `0` to use the percentage method instead. |
| `StopTradingOnMaxLoss` | bool | `true` | true/false | When `true`, all symbol positions are closed immediately when the daily loss limit is breached. When `false`, the EA halts but does not close positions. |

---

## Lot Calculator

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `ManualStopLossPips` | double | `20.0` | The stop-loss distance in pips used to calculate the recommended lot size. Change this to match your intended SL on the next trade. |
| `MinLotSize` | double | `0.01` | Floor for the calculated lot size. The EA will never recommend below this value. |
| `MaxLotSize` | double | `100.0` | Ceiling for the calculated lot size. A safety cap for large accounts. |

---

## Break-Even

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `BreakEvenTriggerPips` | double | `15.0` | Minimum pip profit required before auto break-even (`AutoBreakEven = true`) moves the SL. Has no effect when using the button manually. |
| `BreakEvenBufferPips` | double | `2.0` | Extra pips added beyond entry when placing the break-even SL. A buffer of `2` means the SL lands 2 pips beyond entry, giving the position a small profit cushion. |
| `AutoBreakEven` | bool | `false` | When `true`, the EA monitors every tick and automatically applies break-even on qualifying positions. When `false`, break-even only fires on button press. |

---

## Partial Close

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `PartialClosePercent` | double | `50.0` | Percentage of each open position to close when the **Partial Close** button is pressed. E.g. `50` closes half; `25` closes a quarter. |

---

## Trailing Stop

| Parameter | Type | Default | Options | Description |
|-----------|------|---------|---------|-------------|
| `UseTrailingStop` | bool | `false` | true/false | When `true`, trailing is active when the EA loads. Can also be toggled at runtime via the **Trail Stop** button. |
| `TrailingMode` | ENUM | `TRAIL_FIXED` | `TRAIL_FIXED`, `TRAIL_ATR` | Fixed pip trail or ATR-adaptive trail. |
| `TrailingStopPips` | double | `20.0` | — | Distance in pips to trail the SL behind current price (Fixed mode only). |
| `TrailingStepPips` | double | `5.0` | — | Minimum price improvement in pips before the SL is moved. Prevents excessive modification requests (Fixed mode only). |
| `ATR_Period` | int | `14` | 2+ | Lookback period for the ATR indicator (ATR mode only). |
| `ATR_Multiplier` | double | `1.5` | 0.5 – 5.0 | ATR multiplier for trail distance. Higher = wider trail = fewer stop-outs (ATR mode only). |

---

## Panel

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `PanelX` | int | `20` | Horizontal distance in pixels from the left edge of the chart. |
| `PanelY` | int | `50` | Vertical distance in pixels from the top of the chart. |
| `PanelBG` | color | `C'18,22,34'` | Panel background colour. |
| `PanelBorder` | color | `C'42,54,82'` | Panel border colour. |
| `TextColor` | color | `C'200,210,230'` | Standard label text colour. |
| `GreenColor` | color | `C'0,200,130'` | Colour used for positive values and OK status. |
| `RedColor` | color | `C'220,60,80'` | Colour used for losses and warnings. |
| `AccentColor` | color | `C'80,140,255'` | Highlight colour for key values and button labels. |
| `WarnColor` | color | `C'255,180,0'` | Colour used for caution values (e.g. Risk $). |

---

## Recommended Starting Values

### Conservative (beginner / prop-firm)
```
RiskPercent          = 0.5
DailyMaxLossPercent  = 2.0
BreakEvenTriggerPips = 10.0
BreakEvenBufferPips  = 1.0
AutoBreakEven        = true
TrailingMode         = TRAIL_FIXED
TrailingStopPips     = 15.0
TrailingStepPips     = 3.0
```

### Moderate (experienced trader)
```
RiskPercent          = 1.0
DailyMaxLossPercent  = 3.0
BreakEvenTriggerPips = 15.0
BreakEvenBufferPips  = 2.0
AutoBreakEven        = false
TrailingMode         = TRAIL_ATR
ATR_Period           = 14
ATR_Multiplier       = 1.5
```

See also: [Recommended Settings](../examples/RecommendedSettings.md)

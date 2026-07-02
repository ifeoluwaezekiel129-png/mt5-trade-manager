# FAQ

---

**Q: Will this EA open trades for me?**

No. MT5 Trade Manager is a utility EA — it never opens new positions. It only manages (modifies or closes) positions that you have opened manually or with another EA.

---

**Q: Can I run it alongside another EA?**

Yes. The Trade Manager uses magic number `202400` and only acts on positions for the chart symbol it is attached to. It does not filter by magic number when managing positions, so it will manage *all* positions on that symbol regardless of which EA opened them. If you want it to ignore positions opened by another EA, open a feature request — magic-number filtering is on the roadmap.

---

**Q: Does it work on all instruments?**

Yes — FX pairs (all digit-counts), metals (XAUUSD, XAGUSD), indices (US30, NAS100, DAX), and crypto pairs. The pip-factor logic correctly detects 3-digit and 5-digit pairs and treats all other instruments as point-priced.

---

**Q: Do I need to compile it myself, or can I use the `.ex5`?**

Pre-compiled `.ex5` files from unofficial sources are a security risk in trading — a compiled MQL5 file could contain anything. Always compile from the `.mq5` source yourself in MetaEditor (F7). It takes under 5 seconds.

---

**Q: Why does the lot calculator show a different size than my broker's lot calculator?**

Small differences (±1 lot step) are normal due to rounding. The EA always rounds **down** (conservative). If the difference is large, check:
- `ManualStopLossPips` is set to the correct SL distance for your intended trade
- The pip value formula is correct for your instrument (see [Risk Management](risk-management.md))

---

**Q: Can I set different risk levels for different pairs?**

Not currently from a single EA instance. Attach the EA to multiple charts with different `RiskPercent` settings per chart, and change your parameters before each trade.

---

**Q: The break-even button moved the SL on some positions but not others. Why?**

Break-even is skipped for positions whose SL is already at or beyond the break-even level. It never moves a SL backwards. Check the Experts log for per-ticket messages.

---

**Q: My broker keeps rejecting the trailing stop modification. What do I do?**

Increase `TrailingStepPips`. Some brokers enforce a minimum time or price increment between modifications. If modifications are happening every tick, error `10025` (too many requests) can occur. A step of 5–10 pips usually resolves this.

---

**Q: Does the daily loss protection count swaps and commissions?**

Yes. The protection is based on equity (`accInfo.Equity()`), which includes unrealised P&L, swaps, and commissions already applied to the account. This is the most conservative (safest) measurement.

---

**Q: Can I use a fixed dollar risk instead of a percentage?**

The lot calculator uses `RiskPercent`. For a fixed dollar amount, divide by your balance:  
`RiskPercent = (FixedDollarRisk / Balance) × 100`

E.g. to risk $50 on a $5000 account: `RiskPercent = 1.0`  
A dedicated fixed-dollar risk parameter is on the roadmap.

---

**Q: The panel is covering my price action. Can I move it?**

Yes — adjust `PanelX` and `PanelY` in the EA inputs. Right-click chart → Properties → Expert Advisors → Inputs. The panel does not support drag-and-drop at this time (roadmap item).

---

**Q: Is this free to use on a funded prop account?**

The software is free (MIT License). Check your prop firm's rules on third-party EAs — most firms allow utility tools that do not automate trade entries. The EA never opens trades, so it typically falls outside restrictions. Verify with your specific firm.

---

**Q: How do I reset the daily loss monitor mid-session?**

You cannot manually reset the day-start equity without reloading the EA (which re-captures the snapshot). If you need to extend the limit mid-session, increase `DailyMaxLossPercent` or `DailyMaxLossDollars` in the inputs. The **Halt/Resume** button allows manual re-enabling after a halt.

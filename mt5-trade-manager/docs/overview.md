# Overview

## What Is MT5 Trade Manager?

MT5 Trade Manager is a **utility Expert Advisor** for MetaTrader 5. Unlike strategy EAs that open trades autonomously, this EA is a trade-management cockpit: it never enters a position on its own, but it takes over all the repetitive, error-prone work *after* you have entered one.

## The Problem It Solves

Active discretionary traders face three recurring pain points:

### 1. Mental maths under pressure
When price is moving fast, calculating the correct lot size from risk percentage and stop distance is slow and error-prone. Most traders either over-size (risking too much) or under-size (leaving money on the table) under real-time stress.

### 2. Manual stop-loss management
Moving a stop to break-even at the right moment, partial-closing a winner, or trailing a stop during a momentum move all require constant chart attention. Miss the moment and profit evaporates.

### 3. No circuit breaker on bad days
Without automation, a trader who has already hit their daily loss limit can still keep trading — because there is nothing to stop them. Prop firm traders in particular face hard daily drawdown limits.

## What the EA Does

| Problem | Solution |
|---------|----------|
| Manual lot sizing | Real-time lot calculator displayed on panel, updated every second |
| Break-even timing | One-click or fully automatic break-even based on pip trigger |
| Partial-close execution | One-click partial close to configured percentage |
| Trailing stop management | Fixed-pip or ATR-adaptive trailing, toggled from panel |
| Daily loss discipline | Automatic halt + optional position close when limit breached |

## What the EA Does NOT Do

- Open new positions
- Analyse the market
- Send signals
- Connect to external services
- Manage positions on other brokers or accounts simultaneously

## Design Philosophy

Every feature in this EA exists because a real trader needed it. The panel is sized to be readable without being intrusive. The buttons require a deliberate click — there are no "hover to activate" traps. The daily loss protection is the one feature that acts *without* a button press, because that is the point: it protects you from yourself.

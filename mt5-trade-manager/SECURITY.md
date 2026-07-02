# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 2.01    | ✅ Yes     |
| 2.00    | ❌ No (superseded by 2.01 bug fixes) |

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

If you discover a vulnerability — particularly one that could cause unintended trade execution or account exposure — please report it privately:

1. Open a [GitHub Security Advisory](https://docs.github.com/en/code-security/security-advisories) on this repository (Security → Advisories → New draft advisory).
2. Describe the vulnerability, the potential impact, and steps to reproduce it.
3. We will acknowledge the report within 48 hours and provide a timeline for a fix.

## Scope

Security concerns relevant to this project include:

- Logic errors that could cause unintended position closures or modifications
- Input parameter combinations that bypass the daily loss protection
- Race conditions between `OnTick()` and `OnChartEvent()` that could execute unintended actions
- Any issue that could expose the trader to greater financial risk than configured

## Not in Scope

- Vulnerabilities in MetaTrader 5 itself — report those to MetaQuotes
- Broker-side issues
- Losses resulting from normal market behaviour while using this EA

## General Security Notes

- This EA does **not** open positions — it only modifies and closes existing ones
- It does **not** connect to any external server or URL
- It does **not** read or write files on the user's system (beyond MT5's own logging)
- All inputs are validated before any trade request is sent
- Magic number `202400` is used on all requests; the EA only modifies positions on the current chart symbol

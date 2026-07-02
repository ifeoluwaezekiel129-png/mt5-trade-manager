# Contributing to MT5 Trade Manager

First off — thank you for taking the time to contribute. Every bug report, suggestion, and pull request makes this tool better for the entire trading community.

---

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [MQL5 Coding Standards](#mql5-coding-standards)
- [Commit Message Format](#commit-message-format)

---

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating you agree to uphold its standards.

---

## How Can I Contribute?

### Reporting Bugs

Use the [Bug Report](.github/ISSUE_TEMPLATE/bug_report.md) template. Include:

- MT5 build number (Help → About)
- Broker and account type (demo/live, hedging/netting)
- Instrument and timeframe
- EA input parameters (export with right-click → Save)
- The exact text of any error from the Experts log
- Steps to reproduce

### Suggesting Features

Use the [Feature Request](.github/ISSUE_TEMPLATE/feature_request.md) template. Describe the use case, not just the implementation.

### Improving Documentation

Documentation PRs are always welcome — typo fixes, clearer explanations, translation to other languages.

### Submitting Code

Before opening a PR for a non-trivial change, please open an issue first so the approach can be discussed.

---

## Development Setup

1. Install MetaTrader 5 (any demo account works).
2. Open MetaEditor (F4 in MT5).
3. Clone this repository into `<MT5 Data Folder>/MQL5/Experts/`:
   ```
   git clone https://github.com/YOUR_USERNAME/mt5-trade-manager.git
   ```
4. Open `src/MT5_Trade_Manager.mq5` in MetaEditor.
5. Press **F7** to compile. Target: 0 errors, 0 warnings.
6. Test on a demo account only — never on live funds during development.

---

## Pull Request Process

1. Fork the repository and create a branch from `main`:
   ```
   git checkout -b fix/break-even-sell-logic
   ```
2. Make your changes in `src/MT5_Trade_Manager.mq5`.
3. Compile and verify: **0 errors, 0 warnings** in MetaEditor.
4. Test on a demo account — document what you tested in the PR description.
5. Update [CHANGELOG.md](CHANGELOG.md) under `[Unreleased]`.
6. Update relevant documentation in `docs/` if behaviour changes.
7. Open a PR against `main` using the [pull request template](.github/pull_request_template.md).

PRs will not be merged without a passing compile and a description of manual testing performed.

---

## MQL5 Coding Standards

Follow the conventions already in the source file:

- **Indentation:** 3 spaces (MetaEditor default)
- **Braces:** always on their own line for function and control blocks
- **Naming:** `g_` prefix for globals, `PascalCase` for functions, `camelCase` for locals
- **Magic numbers in code:** define as `#define` or `const` — never inline
- **Error handling:** always check return values from `trade.*` calls and log with `Print()`
- **No MQL4 constructs:** `#property strict`, `MarketInfo()`, `OrderSelect()` etc. are forbidden
- **Enum before inputs:** any enum used in an `input` declaration must be declared above it

---

## Commit Message Format

```
type(scope): short description

Body (optional): what and why, not how.

Fixes #123
```

Types: `fix`, `feat`, `docs`, `refactor`, `test`, `chore`

Examples:
```
fix(trailing): add in-profit guard before moving SL
feat(panel): add risk-reward ratio display
docs(faq): add broker rejection troubleshooting entry
```

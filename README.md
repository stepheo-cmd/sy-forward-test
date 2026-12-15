# SY Session Breakouts forward test log

A static page (`index.html`) that reads `data/trades.csv` and shows the results of a forward test.
Personal research log. Not advice, not a signal service.

## One-time setup (about 15 minutes)

1. Install Git for Windows (https://git-scm.com) and make a GitHub account if you do not have one.
2. On GitHub: New repository, name it for example `sy-forward-test`, set it **Public**, leave it empty (no README).
3. Unzip this folder somewhere permanent, for example `C:\SY\sy-forward-test`.
4. In PowerShell:
   ```
   cd C:\SY\sy-forward-test
   git init -b main
   git add .
   git commit -m "Initial site"
   git remote add origin https://github.com/YOUR-NAME/sy-forward-test.git
   git push -u origin main
   ```
   Git will ask you to sign in to GitHub the first time.
5. On GitHub: Settings > Pages > Build and deployment > Source: **Deploy from a branch**, Branch: `main`, folder `/ (root)`. Save.
   The page appears at `https://YOUR-NAME.github.io/sy-forward-test/` after a minute or two.

## Publishing new results

Run, from the repo folder:

```
.\publish.ps1 -Source "C:\Users\YOU\AppData\Roaming\MetaQuotes\Terminal\<ID>\MQL5\Files\SYSA_trades.csv"
```

The script refuses to publish if the header is wrong, if there are fewer rows than before, or if any
already-published row has changed. That is what keeps the record honest. If PowerShell blocks the script, run it once with
`powershell -ExecutionPolicy Bypass -File .\publish.ps1 -Source "..."`.

## What must never be published

Publish **only** `SYSA_trades.csv`. Do not copy `SYSA_alerts.csv` (it contains Telegram chat ids),
`SYSA_state.txt`, screenshots with account numbers or balances, or anything with the bot token.
The repository is public and its history cannot be fully erased once pushed.

## Editing the rules or the stop condition

The `CONFIG` block at the top of the script in `index.html` holds the start date, the planned trade count and the planned months.
If you change the rules of the test, say so on the page and keep the old rules visible. A forward test whose rules change is a new test.

## Start date (2026-12-15)

The published record starts on 2026-12-15, the day the EA (v1.92) and indicator (v1.24) were frozen.
Earlier rows (2026-12-11 to 2026-12-14) came from earlier builds and are not published.
Keep the old PC's `SYSA_trades.csv` somewhere safe; do not delete it.
If you change the rules or the code, add a dated line to the start-date notice on the page.

## EA v1.93 (2026-12-16): logging only

Adds 11 columns at the end of each row: point size, net points at 1 ATR and 2 ATR, break close, break bar hour (UTC),
72h and 120h box high and low, daily ATR(14) and the EA version. The trade rules are unchanged.
When v1.93 starts on a trades file with the old 22-column header it upgrades the file by itself (new header, blank new
fields on old rows) and keeps a backup named `SYSA_trades_pre193.csv`. Never publish that backup.
The seed `data/trades.csv` in this folder is already in the upgraded format, so `publish.ps1` sees no changed rows.

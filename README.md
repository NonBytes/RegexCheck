# RegexCheck

A native macOS SwiftUI application for testing, analyzing, explaining, and batch-validating regular expressions.

![RegexCheck Screenshot](docs/screenshot.png)

## Features

- **Test & Match**: Live regex pattern editor with syntax highlighting, real-time match & capture group highlighting, flag toggles (`g`, `i`, `m`, `s`, `x`), execution timing, and coverage score ring.
- **Batch Test**: Run multiple test assertions (`Should Match` / `Should Not Match`) simultaneously, import lines from Test String, and view pass rate.
- **Find & Replace**: Live substitution preview using `$0`, `$1`, `$2` capture group templates.
- **Explain Pattern**: Token-by-token human-readable breakdown and backtracking warnings.
- **Examples**: 50 ready-to-run real-world regex examples across Web, Local (Thai), Development, DevOps, Date/Time, Security, and Text.
- **Pattern Library & Docs**: Built-in presets, cheat sheet, and searchable regex syntax documentation with one-click **Try It**.
- **History**: Persistent run history with version comparison and JSON / Markdown export.
- **Light & Dark Mode**: Toggleable theme (`⌘D`).

## Build & Run

```bash
./build_app.sh
open build/RegexCheck.app
```

Requires macOS 14+ and Swift 6+.

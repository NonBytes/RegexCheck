# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Privacy & Local Execution

RegexCheck runs **100% locally** on macOS using Apple's `NSRegularExpression` engine:
- No network requests, telemetry, or analytics are sent.
- Patterns, test strings, and run history are stored locally on your machine (`~/Library/Application Support/RegexCheck/history.json`).

## Reporting a Vulnerability

If you discover a security vulnerability (such as an app crash, unsafe file handling, or catastrophic backtracking / ReDoS bypass in the parser), please report it responsibly:

1. **Preferred**: Open a private [GitHub Security Advisory](https://github.com/NonBytes/RegexCheck/security/advisories/new) in this repository.
2. **Alternative**: Open a GitHub Issue without posting sensitive exploit payloads publicly, and maintainers will follow up.

Please include:
- Steps to reproduce the issue
- The regex pattern and sample input (if applicable)
- Your macOS version and RegexCheck version

We aim to acknowledge reports within 48 hours and release a fix as quickly as possible.

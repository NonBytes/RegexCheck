import Foundation

enum RegexPresets {
    static let all: [RegexPreset] = [
        RegexPreset(
            name: "Email Address",
            category: "Validation",
            pattern: #"(?<user>[a-zA-Z0-9._%+-]+)@(?<domain>[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Contact us at support@regexcheck.dev or admin@company.co.th
            Invalid: user@.com, @domain.org, plain-text
            Also try: dev.ops+alerts@sub.example.io
            """,
            description: "Matches standard email addresses and captures user and domain parts."
        ),
        RegexPreset(
            name: "HTTP / HTTPS URL",
            category: "Web & Network",
            pattern: #"(?<scheme>https?)://(?<host>[a-zA-Z0-9.-]+)(?::(?<port>\d+))?(?<path>/[^\s?#]*)?(?:\?(?<query>[^\s#]*))?"#,
            flags: RegexFlags(caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            https://api.example.com:8443/v2/users?active=true&limit=20
            http://localhost:3000/dashboard
            https://docs.swift.org/swift-book/
            """,
            description: "Parses HTTP/HTTPS URLs into scheme, host, optional port, path, and query string."
        ),
        RegexPreset(
            name: "IPv4 Address",
            category: "Web & Network",
            pattern: #"\b(?:(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)\.){3}(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)\b"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Gateway: 192.168.1.1
            DNS: 8.8.8.8, 1.1.1.1
            Invalid: 256.100.1.1, 192.168.1
            Broadcast: 255.255.255.0
            """,
            description: "Validates strict IPv4 octets (0–255) with word boundaries."
        ),
        RegexPreset(
            name: "Semantic Version (SemVer)",
            category: "Development",
            pattern: #"\bv?(?<major>0|[1-9]\d*)\.(?<minor>0|[1-9]\d*)\.(?<patch>0|[1-9]\d*)(?:-(?<prerelease>[0-9A-Za-z.-]+))?(?:\+(?<build>[0-9A-Za-z.-]+))?\b"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            v1.4.2
            2.0.0-alpha.1+build.42
            0.12.5-rc.2
            invalid: 01.2.3
            """,
            description: "Matches SemVer 2.0.0 versions with major, minor, patch, prerelease, and build metadata."
        ),
        RegexPreset(
            name: "ISO 8601 Timestamp",
            category: "Date & Time",
            pattern: #"(?<date>\d{4}-(?:0[1-9]|1[0-2])-(?:0[1-9]|[12]\d|3[01]))T(?<time>(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?)(?<tz>Z|[+-](?:[01]\d|2[0-3]):[0-5]\d)"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            2026-12-04T10:48:49+07:00
            2026-01-15T00:00:00Z
            2026-13-40T25:99:00Z (invalid)
            """,
            description: "Matches ISO 8601 date-time strings with timezone offset or UTC 'Z'."
        ),
        RegexPreset(
            name: "UUID v4",
            category: "Development",
            pattern: #"\b[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\b"#,
            flags: RegexFlags(caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            request_id=47d28c82-6bb4-409f-a1c6-f07b70696836
            session=9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d
            not_v4=47d28c82-6bb4-109f-a1c6-f07b70696836
            """,
            description: "Matches RFC 4122 version-4 UUIDs."
        ),
        RegexPreset(
            name: "JWT Token",
            category: "Security",
            pattern: #"(?<header>eyJ[A-Za-z0-9_-]+)\.(?<payload>eyJ[A-Za-z0-9_-]+)\.(?<signature>[A-Za-z0-9_-]+)"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6Ik5vbmJ5dGVzIn0.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
            """,
            description: "Extracts header, payload, and signature segments of a JSON Web Token."
        ),
        RegexPreset(
            name: "Hex Color Code",
            category: "Design",
            pattern: #"#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})\b"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            primary: #2563EB;
            border: #E2E8F0;
            shorthand: #FFF;
            with-alpha: #2563EB80;
            invalid: #12345;
            """,
            description: "Matches 3-, 6-, and 8-digit CSS hexadecimal color codes."
        ),
        RegexPreset(
            name: "HTTP Access Log Line",
            category: "Logs",
            pattern: #"^(?<method>GET|POST|PUT|DELETE|PATCH)\s+(?<path>/\S*)\s+HTTP/(?<http>\d\.\d)\s+(?<status>\d{3})"#,
            flags: RegexFlags(caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            GET /api/v1/health HTTP/2.0 200
            POST /auth/login HTTP/1.1 401
            DELETE /api/v1/items/42 HTTP/2.0 204
            """,
            description: "Parses HTTP method, path, protocol version, and status code from server logs."
        )
    ]

    struct CheatSheetItem: Identifiable {
        let id = UUID()
        let token: String
        let meaning: String
        let category: String
    }

    static let cheatSheet: [CheatSheetItem] = [
        CheatSheetItem(token: ".", meaning: "Any char (except newline)", category: "Classes"),
        CheatSheetItem(token: "\\d / \\D", meaning: "Digit / Non-digit", category: "Classes"),
        CheatSheetItem(token: "\\w / \\W", meaning: "Word [a-zA-Z0-9_] / Non-word", category: "Classes"),
        CheatSheetItem(token: "\\s / \\S", meaning: "Whitespace / Non-whitespace", category: "Classes"),
        CheatSheetItem(token: "[abc]", meaning: "Any of a, b, or c", category: "Classes"),
        CheatSheetItem(token: "[^abc]", meaning: "Not a, b, or c", category: "Classes"),
        CheatSheetItem(token: "^ / $", meaning: "Start / End of line", category: "Anchors"),
        CheatSheetItem(token: "\\b / \\B", meaning: "Word / Non-word boundary", category: "Anchors"),
        CheatSheetItem(token: "* / + / ?", meaning: "0+, 1+, or 0–1 times", category: "Quantifiers"),
        CheatSheetItem(token: "{n,m}", meaning: "Between n and m times", category: "Quantifiers"),
        CheatSheetItem(token: "*? / +?", meaning: "Lazy (non-greedy) repeat", category: "Quantifiers"),
        CheatSheetItem(token: "(...)", meaning: "Capturing group", category: "Groups"),
        CheatSheetItem(token: "(?:...)", meaning: "Non-capturing group", category: "Groups"),
        CheatSheetItem(token: "(?<name>...)", meaning: "Named capturing group", category: "Groups"),
        CheatSheetItem(token: "(?=...) / (?!...)", meaning: "Positive / Negative lookahead", category: "Lookaround"),
        CheatSheetItem(token: "(?<=...) / (?<!...)", meaning: "Positive / Negative lookbehind", category: "Lookaround")
    ]
}

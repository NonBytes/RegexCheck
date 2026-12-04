import Foundation

struct RegexExampleCase: Identifiable, Sendable {
    let id = UUID()
    let number: Int
    let title: String
    let category: String
    let description: String
    let pattern: String
    let flags: RegexFlags
    let sampleText: String
    let replaceTemplate: String
    let batchCases: [BatchTestCase]
}

enum RegexExamples {
    static let all: [RegexExampleCase] = [
        RegexExampleCase(
            number: 1,
            title: "Email Address",
            category: "Validation",
            description: "Matches standard email addresses and captures username and domain.",
            pattern: #"(?<user>[a-zA-Z0-9._%+-]+)@(?<domain>[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Contact support@regexcheck.dev or billing@company.co.th
            Invalid: user@.com, @missing.org, plain-text
            Alerts: dev.ops+ci@sub.example.io
            """,
            replaceTemplate: "$1 [at] $2",
            batchCases: [
                BatchTestCase(input: "alice@example.com", shouldMatch: true),
                BatchTestCase(input: "dev.ops+ci@sub.domain.co.th", shouldMatch: true),
                BatchTestCase(input: "invalid@.com", shouldMatch: false),
                BatchTestCase(input: "@no-user.org", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 2,
            title: "HTTP / HTTPS URL",
            category: "Web & Network",
            description: "Extracts scheme, host, optional port, path, and query string from URLs.",
            pattern: #"(?<scheme>https?)://(?<host>[a-zA-Z0-9.-]+)(?::(?<port>\d+))?(?<path>/[^\s?#]*)?(?:\?(?<query>[^\s#]*))?"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            https://api.example.com:8443/v2/users?active=true&limit=20
            http://localhost:3000/dashboard
            ftp://files.example.com/archive.zip
            """,
            replaceTemplate: "$1://$2",
            batchCases: [
                BatchTestCase(input: "https://regexcheck.dev/docs", shouldMatch: true),
                BatchTestCase(input: "http://localhost:8080/api", shouldMatch: true),
                BatchTestCase(input: "ftp://example.com", shouldMatch: false),
                BatchTestCase(input: "not-a-url", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 3,
            title: "IPv4 Address",
            category: "Web & Network",
            description: "Validates strict IPv4 octets (0–255) with word boundaries.",
            pattern: #"\b(?:(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)\.){3}(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)\b"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Gateway: 192.168.1.1
            DNS: 8.8.8.8, 1.1.1.1
            Invalid: 256.100.1.1, 999.0.0.1, 192.168.1
            """,
            replaceTemplate: "[IP]",
            batchCases: [
                BatchTestCase(input: "192.168.1.1", shouldMatch: true),
                BatchTestCase(input: "255.255.255.0", shouldMatch: true),
                BatchTestCase(input: "256.100.1.1", shouldMatch: false),
                BatchTestCase(input: "192.168.1", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 4,
            title: "Thai Mobile Phone",
            category: "Local",
            description: "Matches Thai mobile numbers starting with 06, 08, 09 or +66 with optional dashes.",
            pattern: #"\b(?:\+66|0)[689]\d{1}-?\d{3}-?\d{4}\b"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            081-234-5678
            0951234567
            062-999-0011
            Invalid: 02-123-4567, 051-234-5678, 08123
            """,
            replaceTemplate: "0XX-XXX-XXXX",
            batchCases: [
                BatchTestCase(input: "081-234-5678", shouldMatch: true),
                BatchTestCase(input: "0951234567", shouldMatch: true),
                BatchTestCase(input: "02-123-4567", shouldMatch: false),
                BatchTestCase(input: "08123", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 5,
            title: "Thai National ID (13 Digits)",
            category: "Local",
            description: "Matches 13-digit Thai National ID in plain or dashed X-XXXX-XXXXX-XX-X format.",
            pattern: #"\b[1-8](?:-\d{4}-\d{5}-\d{2}-\d|\d{12})\b"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            1-1004-00123-45-6
            3100500987654
            Invalid: 9-1004-00123-45-6, 123456789012
            """,
            replaceTemplate: "[REDACTED_ID]",
            batchCases: [
                BatchTestCase(input: "1-1004-00123-45-6", shouldMatch: true),
                BatchTestCase(input: "3100500987654", shouldMatch: true),
                BatchTestCase(input: "9-1004-00123-45-6", shouldMatch: false),
                BatchTestCase(input: "123456789012", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 6,
            title: "Semantic Version (SemVer)",
            category: "Development",
            description: "Matches SemVer 2.0.0 versions with major, minor, patch, prerelease, and build metadata.",
            pattern: #"\bv?(?<major>0|[1-9]\d*)\.(?<minor>0|[1-9]\d*)\.(?<patch>0|[1-9]\d*)(?:-(?<pre>[0-9A-Za-z.-]+))?(?:\+(?<build>[0-9A-Za-z.-]+))?\b"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            v1.4.2
            2.0.0-alpha.1+build.42
            0.12.5-rc.2
            invalid: 01.2.3, 1.2
            """,
            replaceTemplate: "v$1.$2.$3",
            batchCases: [
                BatchTestCase(input: "v1.4.2", shouldMatch: true),
                BatchTestCase(input: "2.0.0-alpha.1+build.42", shouldMatch: true),
                BatchTestCase(input: "01.2.3", shouldMatch: false),
                BatchTestCase(input: "1.2", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 7,
            title: "ISO 8601 Timestamp",
            category: "Date & Time",
            description: "Captures date, time, and timezone offset (Z or ±HH:MM) in ISO 8601 format.",
            pattern: #"(?<date>\d{4}-(?:0[1-9]|1[0-2])-(?:0[1-9]|[12]\d|3[01]))T(?<time>(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?)(?<tz>Z|[+-](?:[01]\d|2[0-3]):[0-5]\d)"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            2026-12-04T11:23:55+07:00
            2026-01-15T00:00:00Z
            2026-13-40T25:99:00Z
            """,
            replaceTemplate: "$1 $2 ($3)",
            batchCases: [
                BatchTestCase(input: "2026-12-04T11:23:55+07:00", shouldMatch: true),
                BatchTestCase(input: "2026-01-15T00:00:00Z", shouldMatch: true),
                BatchTestCase(input: "2026-13-40T25:99:00Z", shouldMatch: false),
                BatchTestCase(input: "2026-12-04", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 8,
            title: "JWT Token",
            category: "Security",
            description: "Extracts header, payload, and signature segments of a JSON Web Token.",
            pattern: #"(?<header>eyJ[A-Za-z0-9_-]+)\.(?<payload>eyJ[A-Za-z0-9_-]+)\.(?<signature>[A-Za-z0-9_-]+)"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6Ik5vbmJ5dGVzIn0.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
            Invalid: abc.def.ghi
            """,
            replaceTemplate: "[JWT_REDACTED]",
            batchCases: [
                BatchTestCase(input: "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c", shouldMatch: true),
                BatchTestCase(input: "abc.def.ghi", shouldMatch: false),
                BatchTestCase(input: "eyJabc.notpayload", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 9,
            title: "Hex Color Code",
            category: "Design",
            description: "Matches 3-, 6-, and 8-digit CSS hexadecimal color codes.",
            pattern: #"#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})\b"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            primary: #2563EB;
            border: #E2E8F0;
            shorthand: #FFF;
            alpha: #2563EB80;
            invalid: #12345, #GGGGGG
            """,
            replaceTemplate: "var(--color)",
            batchCases: [
                BatchTestCase(input: "#2563EB", shouldMatch: true),
                BatchTestCase(input: "#FFF", shouldMatch: true),
                BatchTestCase(input: "#2563EB80", shouldMatch: true),
                BatchTestCase(input: "#12345", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 10,
            title: "Strong Password Policy",
            category: "Security",
            description: "Uses lookaheads to require 8+ chars, uppercase, lowercase, digit, and special symbol.",
            pattern: #"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*]).{8,}$"#,
            flags: RegexFlags(global: true, caseInsensitive: false, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: """
            Str0ng!Pass
            Regex#2026
            weakpass
            NoSpecial123
            Short1!
            """,
            replaceTemplate: "********",
            batchCases: [
                BatchTestCase(input: "Str0ng!Pass", shouldMatch: true),
                BatchTestCase(input: "Regex#2026", shouldMatch: true),
                BatchTestCase(input: "weakpass", shouldMatch: false),
                BatchTestCase(input: "NoSpecial123", shouldMatch: false),
                BatchTestCase(input: "Short1!", shouldMatch: false)
            ]
        )
    ]
}

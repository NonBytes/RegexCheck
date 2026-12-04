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
    private static let defaultFlags = RegexFlags(
        global: true,
        caseInsensitive: false,
        anchorsMatchLines: true,
        dotMatchesLineSeparators: false,
        allowCommentsAndWhitespace: false
    )

    static let all: [RegexExampleCase] = [
        // 1 - 10
        RegexExampleCase(
            number: 1,
            title: "Email Address",
            category: "Validation",
            description: "Matches standard email addresses and captures username and domain.",
            pattern: #"(?<user>[a-zA-Z0-9._%+-]+)@(?<domain>[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})"#,
            flags: defaultFlags,
            sampleText: "Contact support@regexcheck.dev or billing@company.co.th\nInvalid: user@.com, @missing.org",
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
            sampleText: "https://api.example.com:8443/v2/users?active=true\nhttp://localhost:3000/dashboard\nftp://files.example.com/a.zip",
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
            flags: defaultFlags,
            sampleText: "Gateway: 192.168.1.1\nDNS: 8.8.8.8, 1.1.1.1\nInvalid: 256.100.1.1, 192.168.1",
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
            flags: defaultFlags,
            sampleText: "081-234-5678\n0951234567\n062-999-0011\nInvalid: 02-123-4567, 051-234-5678",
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
            flags: defaultFlags,
            sampleText: "1-1004-00123-45-6\n3100500987654\nInvalid: 9-1004-00123-45-6, 123456789012",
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
            flags: defaultFlags,
            sampleText: "v1.4.2\n2.0.0-alpha.1+build.42\n0.12.5-rc.2\ninvalid: 01.2.3, 1.2",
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
            flags: defaultFlags,
            sampleText: "2026-12-04T11:23:55+07:00\n2026-01-15T00:00:00Z\n2026-13-40T25:99:00Z",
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
            flags: defaultFlags,
            sampleText: "Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c\nInvalid: abc.def.ghi",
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
            flags: defaultFlags,
            sampleText: "primary: #2563EB;\nborder: #E2E8F0;\nshorthand: #FFF;\nalpha: #2563EB80;\ninvalid: #12345, #GGGGGG",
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
            flags: defaultFlags,
            sampleText: "Str0ng!Pass\nRegex#2026\nweakpass\nNoSpecial123\nShort1!",
            replaceTemplate: "********",
            batchCases: [
                BatchTestCase(input: "Str0ng!Pass", shouldMatch: true),
                BatchTestCase(input: "Regex#2026", shouldMatch: true),
                BatchTestCase(input: "weakpass", shouldMatch: false),
                BatchTestCase(input: "Short1!", shouldMatch: false)
            ]
        ),

        // 11 - 20
        RegexExampleCase(
            number: 11,
            title: "IPv6 Full Address",
            category: "Web & Network",
            description: "Matches uncompressed 8-group IPv6 hexadecimal addresses.",
            pattern: #"\b(?:[0-9a-fA-F]{1,4}:){7}[0-9a-fA-F]{1,4}\b"#,
            flags: defaultFlags,
            sampleText: "2001:0db8:85a3:0000:0000:8a2e:0370:7334\nfe80:0000:0000:0000:0202:b3ff:fe1e:8329\ninvalid: 2001:0db8:85a3",
            replaceTemplate: "[IPv6]",
            batchCases: [
                BatchTestCase(input: "2001:0db8:85a3:0000:0000:8a2e:0370:7334", shouldMatch: true),
                BatchTestCase(input: "2001:db8:85a3:0:0:8a2e:370:7334", shouldMatch: true),
                BatchTestCase(input: "2001:0db8:85a3", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 12,
            title: "MAC Address",
            category: "Web & Network",
            description: "Matches IEEE 802 MAC addresses separated by colons or hyphens.",
            pattern: #"\b(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b"#,
            flags: defaultFlags,
            sampleText: "eth0: 00:1A:2B:3C:4D:5E\nwlan0: a4-5e-60-c1-22-9f\ninvalid: 00:1A:2B:3C:4D",
            replaceTemplate: "XX:XX:XX:XX:XX:XX",
            batchCases: [
                BatchTestCase(input: "00:1A:2B:3C:4D:5E", shouldMatch: true),
                BatchTestCase(input: "a4-5e-60-c1-22-9f", shouldMatch: true),
                BatchTestCase(input: "00:1A:2B:3C:4D", shouldMatch: false),
                BatchTestCase(input: "GG:1A:2B:3C:4D:5E", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 13,
            title: "Domain Name (FQDN)",
            category: "Web & Network",
            description: "Matches valid domain and subdomain names with TLD.",
            pattern: #"\b(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,}\b"#,
            flags: defaultFlags,
            sampleText: "api.github.com\nsub.domain.co.th\nlocalhost\n-invalid-.com",
            replaceTemplate: "https://$0",
            batchCases: [
                BatchTestCase(input: "api.github.com", shouldMatch: true),
                BatchTestCase(input: "sub.domain.co.th", shouldMatch: true),
                BatchTestCase(input: "localhost", shouldMatch: false),
                BatchTestCase(input: "-bad.com", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 14,
            title: "TCP / UDP Port Number",
            category: "Web & Network",
            description: "Validates port numbers in the range 1 to 65535.",
            pattern: #"^(?:6553[0-5]|655[0-2]\d|65[0-4]\d{2}|6[0-4]\d{3}|[1-5]\d{4}|[1-9]\d{0,3})$"#,
            flags: defaultFlags,
            sampleText: "80\n443\n8080\n65535\n0\n65536\n70000",
            replaceTemplate: "port:$0",
            batchCases: [
                BatchTestCase(input: "443", shouldMatch: true),
                BatchTestCase(input: "65535", shouldMatch: true),
                BatchTestCase(input: "0", shouldMatch: false),
                BatchTestCase(input: "65536", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 15,
            title: "URL Query Parameter",
            category: "Web & Network",
            description: "Extracts key and value pairs from URL query strings.",
            pattern: #"[?&](?<key>[a-zA-Z0-9_]+)=(?<value>[^&#\s]*)"#,
            flags: defaultFlags,
            sampleText: "https://shop.dev/items?page=2&sort=price_asc&tag=swift",
            replaceTemplate: "$1: $2",
            batchCases: [
                BatchTestCase(input: "?page=2", shouldMatch: true),
                BatchTestCase(input: "&sort=price_asc", shouldMatch: true),
                BatchTestCase(input: "page=2", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 16,
            title: "HTTP Status Code",
            category: "Web & Network",
            description: "Matches standard 3-digit HTTP status codes (100–599).",
            pattern: #"\b[1-5]\d{2}\b"#,
            flags: defaultFlags,
            sampleText: "200 OK\n301 Moved\n404 Not Found\n503 Unavailable\n999 Unknown",
            replaceTemplate: "HTTP $0",
            batchCases: [
                BatchTestCase(input: "200", shouldMatch: true),
                BatchTestCase(input: "404", shouldMatch: true),
                BatchTestCase(input: "503", shouldMatch: true),
                BatchTestCase(input: "999", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 17,
            title: "CIDR IPv4 Subnet",
            category: "Web & Network",
            description: "Matches IPv4 CIDR notation like 10.0.0.0/8 or 192.168.1.0/24.",
            pattern: #"\b(?:\d{1,3}\.){3}\d{1,3}/(?:3[0-2]|[12]?\d)\b"#,
            flags: defaultFlags,
            sampleText: "10.0.0.0/8\n192.168.1.0/24\n172.16.0.0/33",
            replaceTemplate: "subnet($0)",
            batchCases: [
                BatchTestCase(input: "10.0.0.0/8", shouldMatch: true),
                BatchTestCase(input: "192.168.1.0/24", shouldMatch: true),
                BatchTestCase(input: "172.16.0.0/33", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 18,
            title: "Thai Bank Account (10 Digits)",
            category: "Local",
            description: "Matches 10-digit Thai bank account numbers with optional hyphens (XXX-X-XXXXX-X).",
            pattern: #"\b\d{3}-?\d-?\d{5}-?\d\b"#,
            flags: defaultFlags,
            sampleText: "123-4-56789-0\n0123456789\nInvalid: 12345",
            replaceTemplate: "XXX-X-XXXXX-$0",
            batchCases: [
                BatchTestCase(input: "123-4-56789-0", shouldMatch: true),
                BatchTestCase(input: "0123456789", shouldMatch: true),
                BatchTestCase(input: "12345", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 19,
            title: "Thai Postal Code",
            category: "Local",
            description: "Matches 5-digit Thai postal codes (10000–96999).",
            pattern: #"\b[1-9]\d{4}\b"#,
            flags: defaultFlags,
            sampleText: "Bangkok 10110\nChiang Mai 50200\nPhuket 83000\nInvalid: 01234, 1234",
            replaceTemplate: "POST-$0",
            batchCases: [
                BatchTestCase(input: "10110", shouldMatch: true),
                BatchTestCase(input: "50200", shouldMatch: true),
                BatchTestCase(input: "01234", shouldMatch: false),
                BatchTestCase(input: "1234", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 20,
            title: "Thai Landline Phone",
            category: "Local",
            description: "Matches Bangkok (02) and provincial (03x–07x) Thai landline numbers.",
            pattern: #"\b0(?:2-?\d{3}-?\d{4}|[3-7]\d-?\d{3}-?\d{3})\b"#,
            flags: defaultFlags,
            sampleText: "02-123-4567\n053-221-889\n021234567\nInvalid: 081-234-5678",
            replaceTemplate: "Tel: $0",
            batchCases: [
                BatchTestCase(input: "02-123-4567", shouldMatch: true),
                BatchTestCase(input: "053-221-889", shouldMatch: true),
                BatchTestCase(input: "081-234-5678", shouldMatch: false)
            ]
        ),

        // 21 - 30
        RegexExampleCase(
            number: 21,
            title: "Thai Baht Currency",
            category: "Local",
            description: "Matches Thai Baht amounts with ฿ prefix, THB suffix, or บาท.",
            pattern: #"(?:฿\s?|THB\s?)\d{1,3}(?:,\d{3})*(?:\.\d{2})?|\b\d{1,3}(?:,\d{3})*(?:\.\d{2})?\s?(?:บาท|THB)\b"#,
            flags: defaultFlags,
            sampleText: "ราคา ฿1,250.00\nTHB 490\n2,500 บาท\n99.50 THB",
            replaceTemplate: "[PRICE]",
            batchCases: [
                BatchTestCase(input: "฿1,250.00", shouldMatch: true),
                BatchTestCase(input: "2,500 บาท", shouldMatch: true),
                BatchTestCase(input: "THB 490", shouldMatch: true),
                BatchTestCase(input: "free", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 22,
            title: "UUID v4",
            category: "Development",
            description: "Matches RFC 4122 version-4 UUIDs.",
            pattern: #"\b[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\b"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: "id=47d28c82-6bb4-409f-a1c6-f07b70696836\nnot_v4=47d28c82-6bb4-109f-a1c6-f07b70696836",
            replaceTemplate: "<UUID>",
            batchCases: [
                BatchTestCase(input: "47d28c82-6bb4-409f-a1c6-f07b70696836", shouldMatch: true),
                BatchTestCase(input: "47d28c82-6bb4-109f-a1c6-f07b70696836", shouldMatch: false),
                BatchTestCase(input: "not-a-uuid", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 23,
            title: "Git Commit SHA-1",
            category: "Development",
            description: "Matches 7-character short or 40-character full Git commit hashes.",
            pattern: #"\b(?:[0-9a-f]{40}|[0-9a-f]{7})\b"#,
            flags: defaultFlags,
            sampleText: "commit 9908b1e\nfull 77a2526a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e\ninvalid: 12345",
            replaceTemplate: "`$0`",
            batchCases: [
                BatchTestCase(input: "9908b1e", shouldMatch: true),
                BatchTestCase(input: "77a2526a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e", shouldMatch: true),
                BatchTestCase(input: "12345", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 24,
            title: "Docker Image & Tag",
            category: "Development",
            description: "Captures registry/namespace, image name, and optional tag.",
            pattern: #"^(?:(?<registry>[a-z0-9.-]+(?::\d+)?)/)?(?<image>[a-z0-9._/-]+?)(?::(?<tag>[a-zA-Z0-9._-]+))?$"#,
            flags: defaultFlags,
            sampleText: "nginx:1.25-alpine\nghcr.io/nonbytes/regexcheck:v1.0.0\npostgres:16",
            replaceTemplate: "$2 ($3)",
            batchCases: [
                BatchTestCase(input: "nginx:1.25-alpine", shouldMatch: true),
                BatchTestCase(input: "ghcr.io/nonbytes/regexcheck:v1.0.0", shouldMatch: true),
                BatchTestCase(input: "INVALID_UPPER", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 25,
            title: "Environment Variable (.env)",
            category: "Development",
            description: "Parses KEY=VALUE lines from .env files while ignoring comments.",
            pattern: #"^(?<key>[A-Z_][A-Z0-9_]*)=(?<value>.*)$"#,
            flags: defaultFlags,
            sampleText: "# Database config\nDB_HOST=localhost\nDB_PORT=5432\nAPI_KEY=\"secret_123\"",
            replaceTemplate: "$1 -> $2",
            batchCases: [
                BatchTestCase(input: "DB_HOST=localhost", shouldMatch: true),
                BatchTestCase(input: "API_KEY=12345", shouldMatch: true),
                BatchTestCase(input: "# COMMENT=ignored", shouldMatch: false),
                BatchTestCase(input: "lowercase=bad", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 26,
            title: "JSON String Key-Value",
            category: "Development",
            description: "Extracts simple string key and value pairs from JSON text.",
            pattern: #""(?<key>[^"]+)"\s*:\s*"(?<value>[^"]*)""#,
            flags: defaultFlags,
            sampleText: #"{"name": "RegexCheck", "platform": "macOS", "count": 50}"#,
            replaceTemplate: "$1 = $2",
            batchCases: [
                BatchTestCase(input: #""name": "RegexCheck""#, shouldMatch: true),
                BatchTestCase(input: #""count": 50"#, shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 27,
            title: "Markdown Heading",
            category: "Development",
            description: "Matches Markdown headings H1–H6 and captures level and title.",
            pattern: #"^(?<hashes>#{1,6})\s+(?<title>.+)$"#,
            flags: defaultFlags,
            sampleText: "# Main Title\n## Features\n### Sub-section\n#NoSpace",
            replaceTemplate: "<h2>$2</h2>",
            batchCases: [
                BatchTestCase(input: "# Main Title", shouldMatch: true),
                BatchTestCase(input: "### Sub-section", shouldMatch: true),
                BatchTestCase(input: "#NoSpace", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 28,
            title: "Markdown Link",
            category: "Development",
            description: "Captures link text and URL from Markdown [text](url) syntax.",
            pattern: #"\[(?<text>[^\]]+)\]\((?<url>https?://[^)]+)\)"#,
            flags: defaultFlags,
            sampleText: "Visit [GitHub](https://github.com/NonBytes/RegexCheck) or [Docs](https://swift.org).",
            replaceTemplate: "<a href=\"$2\">$1</a>",
            batchCases: [
                BatchTestCase(input: "[GitHub](https://github.com)", shouldMatch: true),
                BatchTestCase(input: "[Local](/path)", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 29,
            title: "HTML Tag",
            category: "Development",
            description: "Matches opening and closing HTML/XML tags and captures tag name.",
            pattern: #"</?(?<tag>[a-zA-Z][a-zA-Z0-9]*)\b[^>]*>"#,
            flags: defaultFlags,
            sampleText: "<div class=\"card\"><span>Hello</span></div>",
            replaceTemplate: "",
            batchCases: [
                BatchTestCase(input: "<div class=\"card\">", shouldMatch: true),
                BatchTestCase(input: "</span>", shouldMatch: true),
                BatchTestCase(input: "plain text", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 30,
            title: "camelCase Identifier",
            category: "Development",
            description: "Matches standard lowerCamelCase variable and function names.",
            pattern: #"\b[a-z][a-z0-9]*(?:[A-Z][a-z0-9]*)+\b"#,
            flags: defaultFlags,
            sampleText: "userName, fetchUserData, RegexStore, snake_case, simple",
            replaceTemplate: "`$0`",
            batchCases: [
                BatchTestCase(input: "userName", shouldMatch: true),
                BatchTestCase(input: "fetchUserData", shouldMatch: true),
                BatchTestCase(input: "PascalCase", shouldMatch: false),
                BatchTestCase(input: "snake_case", shouldMatch: false)
            ]
        ),

        // 31 - 40
        RegexExampleCase(
            number: 31,
            title: "snake_case Identifier",
            category: "Development",
            description: "Matches lowercase snake_case identifiers with at least one underscore.",
            pattern: #"\b[a-z][a-z0-9]*(?:_[a-z0-9]+)+\b"#,
            flags: defaultFlags,
            sampleText: "user_id, created_at_utc, camelCase, UPPER_CASE",
            replaceTemplate: "$0",
            batchCases: [
                BatchTestCase(input: "user_id", shouldMatch: true),
                BatchTestCase(input: "created_at_utc", shouldMatch: true),
                BatchTestCase(input: "camelCase", shouldMatch: false),
                BatchTestCase(input: "UPPER_CASE", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 32,
            title: "SQL SELECT Table",
            category: "Development",
            description: "Extracts the table name following FROM or JOIN in SQL queries.",
            pattern: #"\b(?:FROM|JOIN)\s+(?<table>[a-zA-Z_][a-zA-Z0-9_.]*)"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: "SELECT u.id FROM users u JOIN user_roles r ON u.id = r.user_id;",
            replaceTemplate: "FROM `$1`",
            batchCases: [
                BatchTestCase(input: "FROM users", shouldMatch: true),
                BatchTestCase(input: "join audit_logs", shouldMatch: true),
                BatchTestCase(input: "SELECT id", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 33,
            title: "HTTP Access Log Line",
            category: "Logs & DevOps",
            description: "Parses HTTP method, path, protocol version, and status code from server logs.",
            pattern: #"^(?<method>GET|POST|PUT|DELETE|PATCH)\s+(?<path>/\S*)\s+HTTP/(?<http>\d\.\d)\s+(?<status>\d{3})"#,
            flags: defaultFlags,
            sampleText: "GET /api/v1/health HTTP/2.0 200\nPOST /auth/login HTTP/1.1 401\nDELETE /items/42 HTTP/2.0 204",
            replaceTemplate: "[$4] $1 $2",
            batchCases: [
                BatchTestCase(input: "GET /api/v1/health HTTP/2.0 200", shouldMatch: true),
                BatchTestCase(input: "POST /auth/login HTTP/1.1 401", shouldMatch: true),
                BatchTestCase(input: "INVALID LOG LINE", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 34,
            title: "Log Severity Level",
            category: "Logs & DevOps",
            description: "Matches common log severity tags like [INFO], [WARN], [ERROR], [DEBUG].",
            pattern: #"\[(?<level>DEBUG|INFO|WARN|WARNING|ERROR|FATAL)\]"#,
            flags: defaultFlags,
            sampleText: "[INFO] Server started on :8080\n[WARN] High memory usage\n[ERROR] Connection refused",
            replaceTemplate: "($1)",
            batchCases: [
                BatchTestCase(input: "[INFO]", shouldMatch: true),
                BatchTestCase(input: "[ERROR]", shouldMatch: true),
                BatchTestCase(input: "[TRACE]", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 35,
            title: "Syslog Timestamp",
            category: "Logs & DevOps",
            description: "Matches BSD syslog date-time prefixes like 'Dec  4 11:26:10'.",
            pattern: #"\b(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+\d{1,2}\s+\d{2}:\d{2}:\d{2}\b"#,
            flags: defaultFlags,
            sampleText: "Dec  4 11:26:10 macbook kernel: Wake reason\nNov 29 08:05:01 server sshd: Accepted",
            replaceTemplate: "[SYSLOG_TIME]",
            batchCases: [
                BatchTestCase(input: "Dec  4 11:26:10", shouldMatch: true),
                BatchTestCase(input: "Nov 29 08:05:01", shouldMatch: true),
                BatchTestCase(input: "2026-12-04", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 36,
            title: "AWS ARN",
            category: "Logs & DevOps",
            description: "Parses Amazon Resource Names (partition, service, region, account, resource).",
            pattern: #"^arn:(?<partition>aws[a-z-]*):(?<service>[a-z0-9-]+):(?<region>[a-z0-9-]*):(?<account>\d{12}|):(?<resource>.+)$"#,
            flags: defaultFlags,
            sampleText: "arn:aws:s3:::my-bucket/data.json\narn:aws:lambda:ap-southeast-1:123456789012:function:hello",
            replaceTemplate: "$2 -> $5",
            batchCases: [
                BatchTestCase(input: "arn:aws:s3:::my-bucket", shouldMatch: true),
                BatchTestCase(input: "arn:aws:lambda:ap-southeast-1:123456789012:function:fn", shouldMatch: true),
                BatchTestCase(input: "not-an-arn", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 37,
            title: "Kubernetes Pod Name",
            category: "Logs & DevOps",
            description: "Matches standard Deployment-generated Kubernetes pod names.",
            pattern: #"^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?-[a-f0-9]{8,10}-[a-z0-9]{5}$"#,
            flags: defaultFlags,
            sampleText: "api-gateway-7d9c6b4f8-x9k2p\nworker-5f8b9c7d6-ab12c\ninvalid_pod",
            replaceTemplate: "pod/$0",
            batchCases: [
                BatchTestCase(input: "api-gateway-7d9c6b4f8-x9k2p", shouldMatch: true),
                BatchTestCase(input: "worker-5f8b9c7d6-ab12c", shouldMatch: true),
                BatchTestCase(input: "invalid_pod", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 38,
            title: "Cron Expression (5-Field)",
            category: "Logs & DevOps",
            description: "Matches standard 5-field Unix cron schedules (min hour dom mon dow).",
            pattern: #"^(?:[0-9*,/-]+\s+){4}[0-9*,/-]+$"#,
            flags: defaultFlags,
            sampleText: "*/5 * * * *\n0 9 * * 1-5\n30 2 1 * *\ninvalid cron",
            replaceTemplate: "cron($0)",
            batchCases: [
                BatchTestCase(input: "*/5 * * * *", shouldMatch: true),
                BatchTestCase(input: "0 9 * * 1-5", shouldMatch: true),
                BatchTestCase(input: "invalid cron", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 39,
            title: "24-Hour Time (HH:MM:SS)",
            category: "Date & Time",
            description: "Validates 24-hour clock times with optional seconds.",
            pattern: #"\b(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?\b"#,
            flags: defaultFlags,
            sampleText: "09:30\n23:59:59\n00:00\nInvalid: 24:00, 12:65",
            replaceTemplate: "[$0]",
            batchCases: [
                BatchTestCase(input: "09:30", shouldMatch: true),
                BatchTestCase(input: "23:59:59", shouldMatch: true),
                BatchTestCase(input: "24:00", shouldMatch: false),
                BatchTestCase(input: "12:65", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 40,
            title: "12-Hour Time (AM/PM)",
            category: "Date & Time",
            description: "Matches 12-hour clock times with AM or PM suffix.",
            pattern: #"\b(?:1[0-2]|0?[1-9]):[0-5]\d\s?(?:AM|PM)\b"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: "9:30 AM\n12:45 pm\n01:05 AM\nInvalid: 13:00 PM, 00:15 AM",
            replaceTemplate: "$0",
            batchCases: [
                BatchTestCase(input: "9:30 AM", shouldMatch: true),
                BatchTestCase(input: "12:45 pm", shouldMatch: true),
                BatchTestCase(input: "13:00 PM", shouldMatch: false)
            ]
        ),

        // 41 - 50
        RegexExampleCase(
            number: 41,
            title: "US Date (MM/DD/YYYY)",
            category: "Date & Time",
            description: "Matches US-formatted calendar dates with month 01–12 and day 01–31.",
            pattern: #"\b(?:0[1-9]|1[0-2])/(?:0[1-9]|[12]\d|3[01])/(?:19|20)\d{2}\b"#,
            flags: defaultFlags,
            sampleText: "12/04/2026\n01/15/1999\nInvalid: 13/01/2026, 02/35/2026",
            replaceTemplate: "$0",
            batchCases: [
                BatchTestCase(input: "12/04/2026", shouldMatch: true),
                BatchTestCase(input: "01/15/1999", shouldMatch: true),
                BatchTestCase(input: "13/01/2026", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 42,
            title: "Credit Card (16-Digit Groups)",
            category: "Security",
            description: "Matches 16-digit card numbers grouped by 4 digits with optional spaces or dashes.",
            pattern: #"\b(?:\d{4}[ -]?){3}\d{4}\b"#,
            flags: defaultFlags,
            sampleText: "4111-2222-3333-4444\n5500 1111 2222 3333\nInvalid: 4111-2222-3333",
            replaceTemplate: "****-****-****-XXXX",
            batchCases: [
                BatchTestCase(input: "4111-2222-3333-4444", shouldMatch: true),
                BatchTestCase(input: "5500 1111 2222 3333", shouldMatch: true),
                BatchTestCase(input: "4111-2222-3333", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 43,
            title: "Signed Floating-Point Number",
            category: "Validation",
            description: "Matches positive or negative integers and decimal numbers.",
            pattern: #"(?<![\w.])[+-]?\d+(?:\.\d+)?(?![\w.])"#,
            flags: defaultFlags,
            sampleText: "42, -3.14, +0.005, 100.0, abc123",
            replaceTemplate: "[$0]",
            batchCases: [
                BatchTestCase(input: "-3.14", shouldMatch: true),
                BatchTestCase(input: "+0.005", shouldMatch: true),
                BatchTestCase(input: "42", shouldMatch: true),
                BatchTestCase(input: "abc", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 44,
            title: "Hashtag (#tag)",
            category: "Text",
            description: "Extracts social media hashtags starting with '#' followed by word characters.",
            pattern: #"(?<!\w)#(?<tag>[a-zA-Z][a-zA-Z0-9_]*)"#,
            flags: defaultFlags,
            sampleText: "Building #RegexCheck with #SwiftUI on #macOS! Not #123.",
            replaceTemplate: "tag:$1",
            batchCases: [
                BatchTestCase(input: "#SwiftUI", shouldMatch: true),
                BatchTestCase(input: "#macOS_app", shouldMatch: true),
                BatchTestCase(input: "#123", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 45,
            title: "Social Mention (@username)",
            category: "Text",
            description: "Extracts @mentions while avoiding email addresses using negative lookbehind.",
            pattern: #"(?<![a-zA-Z0-9.])@(?<handle>[a-zA-Z0-9_]{2,30})"#,
            flags: defaultFlags,
            sampleText: "cc @nonbytes and @swift_dev (not user@example.com)",
            replaceTemplate: "user:$1",
            batchCases: [
                BatchTestCase(input: "@nonbytes", shouldMatch: true),
                BatchTestCase(input: "@swift_dev", shouldMatch: true),
                BatchTestCase(input: "user@example.com", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 46,
            title: "Duplicate Consecutive Words",
            category: "Text",
            description: "Uses backreference \\1 to catch accidentally repeated words like 'the the'.",
            pattern: #"\b([a-zA-Z]+)\s+\1\b"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: "This is the the repeated word in a a sentence.",
            replaceTemplate: "$1",
            batchCases: [
                BatchTestCase(input: "the the", shouldMatch: true),
                BatchTestCase(input: "is is", shouldMatch: true),
                BatchTestCase(input: "the cat", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 47,
            title: "Bearer Authorization Header",
            category: "Security",
            description: "Captures the token from an HTTP 'Authorization: Bearer <token>' header.",
            pattern: #"^Authorization:\s*Bearer\s+(?<token>[A-Za-z0-9._~+/=-]+)$"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: "Authorization: Bearer tok_live_9876543210abcdef\nAuthorization: Basic dXNlcjpwYXNz",
            replaceTemplate: "Authorization: Bearer [REDACTED]",
            batchCases: [
                BatchTestCase(input: "Authorization: Bearer tok_12345", shouldMatch: true),
                BatchTestCase(input: "Authorization: Basic abc", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 48,
            title: "PEM Private Key Header",
            category: "Security",
            description: "Detects PEM-encoded private key headers (RSA, EC, OPENSSH) to prevent secret leaks.",
            pattern: #"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"#,
            flags: defaultFlags,
            sampleText: "-----BEGIN OPENSSH PRIVATE KEY-----\n-----BEGIN RSA PRIVATE KEY-----\n-----BEGIN PUBLIC KEY-----",
            replaceTemplate: "[PRIVATE_KEY_HEADER]",
            batchCases: [
                BatchTestCase(input: "-----BEGIN RSA PRIVATE KEY-----", shouldMatch: true),
                BatchTestCase(input: "-----BEGIN OPENSSH PRIVATE KEY-----", shouldMatch: true),
                BatchTestCase(input: "-----BEGIN PUBLIC KEY-----", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 49,
            title: "Source & Config File Extensions",
            category: "Development",
            description: "Matches filenames ending in common code/config extensions (.swift, .json, .yaml, .md).",
            pattern: #"\b[\w.-]+\.(?<ext>swift|json|ya?ml|md|ts|py)\b"#,
            flags: RegexFlags(global: true, caseInsensitive: true, anchorsMatchLines: true, dotMatchesLineSeparators: false, allowCommentsAndWhitespace: false),
            sampleText: "Package.swift, config.yaml, README.md, image.png, archive.zip",
            replaceTemplate: "$0 [.$1]",
            batchCases: [
                BatchTestCase(input: "Package.swift", shouldMatch: true),
                BatchTestCase(input: "README.md", shouldMatch: true),
                BatchTestCase(input: "image.png", shouldMatch: false)
            ]
        ),
        RegexExampleCase(
            number: 50,
            title: "URL Slug",
            category: "Web & Network",
            description: "Validates clean lowercase hyphenated URL slugs like 'my-blog-post-2026'.",
            pattern: #"^[a-z0-9]+(?:-[a-z0-9]+)*$"#,
            flags: defaultFlags,
            sampleText: "my-blog-post-2026\nregex-check-v1\nInvalid_Slug\n--leading-dash",
            replaceTemplate: "/posts/$0",
            batchCases: [
                BatchTestCase(input: "my-blog-post-2026", shouldMatch: true),
                BatchTestCase(input: "regex-check-v1", shouldMatch: true),
                BatchTestCase(input: "Invalid_Slug", shouldMatch: false),
                BatchTestCase(input: "--leading-dash", shouldMatch: false)
            ]
        )
    ]
}

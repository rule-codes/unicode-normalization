import Foundation

enum NormalizationTest {
    static let url = "https://www.unicode.org/Public/17.0.0/ucd/NormalizationTest.txt"
    static let mirror = "https://github.com/unicode-org/unicodetools at 243a758f24ad7d9a900235c580d3ac97de8668e8, unicodetools/data/ucd/17.0.0"
    static let version = "17.0.0"
    static let sha256 = "5019ffd530751a741900c849c0e010332f142a3612234639bd200b82138a87db"
    static let licence = "Unicode License V3, a copy in Fixtures/Unicode LICENSE"
}

extension NormalizationTest {
    struct Line {
        let number: Int
        let part: Substring
        let columns: [[Unicode.Scalar]]
    }

    static func lines() throws -> [Line] {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/NormalizationTest.txt")
        let text = try String(contentsOf: file, encoding: .utf8)
        var part: Substring = ""
        var lines: [Line] = []
        for (offset, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let body = line.prefix { $0 != "#" }
            if body.hasPrefix("@") {
                part = body.prefix { $0 != " " }
                continue
            }
            let columns = body.split(separator: ";").prefix(5).map { column in
                column.split(separator: " ").compactMap { UInt32($0, radix: 16).flatMap { Unicode.Scalar($0) } }
            }
            guard columns.count == 5 else { continue }
            lines.append(Line(number: offset + 1, part: part, columns: columns))
        }
        return lines
    }
}

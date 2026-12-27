import Testing
import Unicode_Normalization

@Suite struct `NormalizationTest Tests` {
    static func holds(_ columns: [[Unicode.Scalar]]) -> Bool {
        let (source, nfc, nfd, nfkc, nfkd) = (columns[0], columns[1], columns[2], columns[3], columns[4])
        return [source, nfc, nfd].allSatisfy { Unicode.Normalization.Form.c.normalize($0) == nfc }
            && [nfkc, nfkd].allSatisfy { Unicode.Normalization.Form.c.normalize($0) == nfkc }
            && [source, nfc, nfd].allSatisfy { Unicode.Normalization.Form.d.normalize($0) == nfd }
            && [nfkc, nfkd].allSatisfy { Unicode.Normalization.Form.d.normalize($0) == nfkd }
            && columns.allSatisfy { Unicode.Normalization.Form.kc.normalize($0) == nfkc }
            && columns.allSatisfy { Unicode.Normalization.Form.kd.normalize($0) == nfkd }
    }

    @Test
    func `every line of NormalizationTest holds for all four forms`() throws {
        let lines = try NormalizationTest.lines()
        let differences = lines.filter { !Self.holds($0.columns) }.map(\.number)
        #expect(differences == [])
        #expect(lines.count == 20034)
    }

    @Test
    func `every code point that part 1 does not list normalizes to itself in all four forms`() throws {
        let listed = Set(try NormalizationTest.lines().filter { $0.part == "@Part1" }.map { $0.columns[0] })
        var cases = 0
        var differences: [UInt32] = []
        for value in UInt32(0)...0x10FFFF {
            guard let scalar = Unicode.Scalar(value), !listed.contains([scalar]) else { continue }
            cases += 1
            if !Unicode.Normalization.Form.allCases.allSatisfy({ $0.normalize(CollectionOfOne(scalar)) == [scalar] }) {
                differences.append(value)
            }
        }
        #expect(differences == [])
        #expect(cases == 1_094_978)
    }
}

import Testing
import Unicode_Normalization

enum `Unicode.Normalization.Form Tests` {}

extension `Unicode.Normalization.Form Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Unicode.Normalization.Form Tests`.Test {

    static func scalars(_ form: Unicode.Normalization.Form, _ string: String) -> [UInt32] {
        form.normalize(Self.scalars(string)).map(\.value)
    }

    static func scalars(_ string: String) -> [Unicode.Scalar] {
        Array(string.unicodeScalars)
    }
}

extension `Unicode.Normalization.Form Tests`.Test.Unit {

    typealias Test = `Unicode.Normalization.Form Tests`.Test

    @Test
    func `the four forms of the examples of UAX 15 figure 6`() {
        let string = "\u{1E9B}\u{0323}"
        #expect(Test.scalars(.d, string) == [0x017F, 0x0323, 0x0307])
        #expect(Test.scalars(.c, string) == [0x1E9B, 0x0323])
        #expect(Test.scalars(.kd, string) == [0x0073, 0x0323, 0x0307])
        #expect(Test.scalars(.kc, string) == [0x1E69])
    }

    @Test
    func `compatibility forms fold what canonical forms keep`() {
        #expect(Test.scalars(.kc, "\u{2168}") == [0x49, 0x58])
        #expect(Test.scalars(.kc, "\u{00AA}") == [0x61])
        #expect(Test.scalars(.kc, "\u{FB01}") == [0x66, 0x69])
        #expect(Test.scalars(.kc, "\u{FF21}") == [0x41])
        #expect(Test.scalars(.c, "\u{2168}") == [0x2168])
    }

    @Test
    func `Hangul syllables decompose and compose`() {
        #expect(Test.scalars(.d, "\u{AC01}") == [0x1100, 0x1161, 0x11A8])
        #expect(Test.scalars(.kc, "\u{1100}\u{1161}\u{11A8}") == [0xAC01])
    }
}

extension `Unicode.Normalization.Form Tests`.Test.`Edge Case` {

    typealias Test = `Unicode.Normalization.Form Tests`.Test

    @Test
    func `combining marks are put in canonical order`() {
        #expect(Test.scalars(.d, "a\u{0307}\u{0323}") == [0x61, 0x0323, 0x0307])
        #expect(Test.scalars(.d, "") == [])
    }

    @Test
    func `marks of one combining class keep their order`() {
        #expect(Test.scalars(.d, "a\u{0301}\u{0300}") == [0x61, 0x0301, 0x0300])
        #expect(Test.scalars(.d, "a\u{0300}\u{0301}") == [0x61, 0x0300, 0x0301])
        #expect(Test.scalars(.d, "a\u{0301}\u{0323}\u{0300}") == [0x61, 0x0323, 0x0301, 0x0300])
    }

    @Test
    func `marks are ordered between two starters and never across one`() {
        #expect(
            Test.scalars(.d, "\u{0307}\u{0323}a\u{0307}b\u{0323}\u{0307}\u{0323}c")
                == [0x0323, 0x0307, 0x61, 0x0307, 0x62, 0x0323, 0x0323, 0x0307, 0x63]
        )
    }

    @Test
    func `marks of a decomposed scalar are ordered with the marks that follow it`() {
        #expect(Test.scalars(.d, "\u{1E0B}\u{0323}") == [0x64, 0x0323, 0x0307])
        #expect(Test.scalars(.d, "\u{1E69}") == [0x73, 0x0323, 0x0307])
    }
}

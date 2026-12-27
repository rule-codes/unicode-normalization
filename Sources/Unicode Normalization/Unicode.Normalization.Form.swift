internal import Unicode_UCD

extension Unicode.Normalization {

    @frozen public enum Form: Hashable, CaseIterable {
        case d
        case c
        case kd
        case kc
    }
}

extension Unicode.Normalization.Form {

    public func normalize(_ scalars: some Swift.Sequence<Unicode.Scalar>) -> [Unicode.Scalar] {
        let scalars = Array(scalars)

        switch self {
        case .d:
            return Self.decompose(scalars, compatibility: false)

        case .kd:
            return Self.decompose(scalars, compatibility: true)

        case .c:
            return Self.compose(Self.decompose(scalars, compatibility: false))

        case .kc:
            return Self.compose(Self.decompose(scalars, compatibility: true))
        }
    }
}

extension Unicode.Normalization.Form {

    static func compose(_ scalars: [Unicode.Scalar]) -> [Unicode.Scalar] {
        var view = String.UnicodeScalarView()
        view.append(contentsOf: scalars)
        let composed = String(decoding: String(view)._nfcCodeUnits, as: UTF8.self)
        return Array(composed.unicodeScalars)
    }

    static func decompose(_ input: [Unicode.Scalar], compatibility: Bool) -> [Unicode.Scalar] {
        var scalars: [Unicode.Scalar] = []
        scalars.reserveCapacity(input.count)
        var marks: [Unicode.Scalar] = []
        for scalar in input {
            append(scalar, compatibility: compatibility, to: &scalars, marks: &marks)
        }
        order(&marks, into: &scalars)
        return scalars
    }

    static func append(
        _ scalar: Unicode.Scalar,
        compatibility: Bool,
        to scalars: inout [Unicode.Scalar],
        marks: inout [Unicode.Scalar]
    ) {
        guard let decomposition = Unicode.UCD.Decomposition(scalar),
            compatibility || decomposition.kind == .canonical
        else {
            guard scalar.properties.canonicalCombiningClass == .notReordered else {
                marks.append(scalar)
                return
            }
            order(&marks, into: &scalars)
            scalars.append(scalar)
            return
        }
        for part in decomposition.mapping {
            append(part, compatibility: compatibility, to: &scalars, marks: &marks)
        }
    }

    static func order(_ marks: inout [Unicode.Scalar], into scalars: inout [Unicode.Scalar]) {
        guard !marks.isEmpty else { return }
        marks.sort { $0.properties.canonicalCombiningClass < $1.properties.canonicalCombiningClass }
        scalars.append(contentsOf: marks)
        marks.removeAll(keepingCapacity: true)
    }
}

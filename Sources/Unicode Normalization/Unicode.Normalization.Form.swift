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
        for scalar in input {
            append(scalar, compatibility: compatibility, to: &scalars)
        }
        var start = scalars.startIndex
        while start < scalars.endIndex {
            guard scalars[start].properties.canonicalCombiningClass != .notReordered else {
                start += 1
                continue
            }
            var end = start
            while end < scalars.endIndex, scalars[end].properties.canonicalCombiningClass != .notReordered {
                end += 1
            }
            let ordered = scalars[start..<end].enumerated().sorted {
                let left = $0.element.properties.canonicalCombiningClass
                let right = $1.element.properties.canonicalCombiningClass
                return left != right ? left < right : $0.offset < $1.offset
            }
            scalars.replaceSubrange(start..<end, with: ordered.map(\.element))
            start = end
        }
        return scalars
    }

    static func append(_ scalar: Unicode.Scalar, compatibility: Bool, to scalars: inout [Unicode.Scalar]) {
        guard let decomposition = Unicode.UCD.Decomposition(scalar),
            compatibility || decomposition.kind == .canonical
        else {
            scalars.append(scalar)
            return
        }
        for part in decomposition.mapping {
            append(part, compatibility: compatibility, to: &scalars)
        }
    }
}

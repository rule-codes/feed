package import IETF_RFC_3986
package import Optic

extension IETF.RFC.`3986`.URI {
    package static var column: Optic<Swift.String?, Swift.String?, Self?, Self?>.Isomorphism.Partial<IETF.RFC.`3986`.Error, Never> {
        .init(
            forward: { text throws(IETF.RFC.`3986`.Error) in try text.map { text throws(IETF.RFC.`3986`.Error) in try Self(text) } },
            backward: { $0?.value }
        )
    }
}

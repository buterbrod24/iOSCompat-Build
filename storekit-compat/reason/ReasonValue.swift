import Foundation

// Distinct research type; matching layout does not establish nominal identity.
public struct ReasonValue: RawRepresentable, Equatable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let renewal = Self(rawValue: "RENEWAL")
    public static let purchase = Self(rawValue: "PURCHASE")
    private struct Payload: Decodable { let transactionReason: String? }
    public static func decode(_ data: Data) -> Self? {
        guard let payload = try? JSONDecoder().decode(Payload.self, from: data),
              let raw = payload.transactionReason, !raw.isEmpty else { return nil }
        return Self(rawValue: raw)
    }
}

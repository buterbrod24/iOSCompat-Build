import Foundation

// Decode a genuine StoreKit renewal payload; never invent a date when absent.
public enum RenewalPayload {
    private struct Fields: Decodable { let renewalDate: Int64? }
    public static func date(from data: Data) -> Date? {
        guard let fields = try? JSONDecoder().decode(Fields.self, from: data),
              let ms = fields.renewalDate else { return nil }
        return Date(timeIntervalSince1970: Double(ms) / 1000)
    }
}

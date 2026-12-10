import Foundation

/// Which way a roll goes: down when both texts hold a number and the new one is smaller, up
/// otherwise — the system's own default. A counter going from 3 to 2 rolls back.
package nonisolated enum BNRollDirection {
    package static func countsDown(from old: String?, to new: String?) -> Bool {
        guard let old = number(in: old), let new = number(in: new) else { return false }
        return new < old
    }

    /// The first number in a text, read as its digits alone: the separators between them —
    /// grouping or decimal — are skipped, which orders two numbers written the same way, as one
    /// counter's numbers are, by one formatter.
    static func number(in text: String?) -> Decimal? {
        guard let text else { return nil }
        var digits = ""
        var pendingSeparator = false
        for character in text {
            if character.isASCII, character.isNumber {
                digits.append(character)
                pendingSeparator = false
            } else if !digits.isEmpty, !pendingSeparator, Self.separators.contains(character) {
                // A separator counts only between two digits: "1,5" goes on, "1, 5" ends at 1.
                pendingSeparator = true
            } else if !digits.isEmpty {
                break
            }
        }
        return digits.isEmpty ? nil : Decimal(string: digits)
    }

    private static let separators: Set<Character> = [",", ".", "\u{2009}", "\u{202F}", "\u{00A0}"]
}

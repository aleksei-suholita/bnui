import Foundation

/// How a badge's text is cut for a roll: the pieces that change roll, the others stay.
nonisolated enum BNBadgeRollSlots {
    /// The characters of `text`, counted from the capsule's leading edge — the one that keeps its
    /// place as the capsule changes width, so a character that stays does not move either: the first
    /// character first, or the last one in a right-to-left layout.
    ///
    /// A text whose characters may not stand in the order they are written rolls whole: a script of
    /// its own, or a sign beside a number, which a right-to-left line puts on the other side.
    static func split(_ text: String, rightToLeft: Bool) -> [String] {
        let standsAsWritten = text.allSatisfy { $0.isNumber || ($0.isASCII && !rightToLeft) }
        guard standsAsWritten else { return [text] }
        let characters = text.map { String($0) }
        return rightToLeft ? characters.reversed() : characters
    }
}

#if canImport(UIKit)
    import UIKit

    /// A badge's changed text as the roll style draws it: a character that changes leaves upwards
    /// as the new one comes in from below, the other way round for a number going down, and the ones
    /// that stay do not move.
    ///
    /// Drawn by the kit rather than by SwiftUI's numeric text transition, which a button's title
    /// rolls on. At a badge's size that one sways: its characters swing past their place, take most
    /// of a second to sink back and drop the last third of a point in one frame, whatever animation
    /// they are given, and in a run of quick changes the number never stood still.
    ///
    /// Its characters are cut from the label's own picture of the text, so at rest they are the
    /// label's pixels, and the label takes its text back unseen. It has no size: it is the point on
    /// the capsule's leading edge the characters are placed from.
    final class BNBadgeRoll: UIView {
        /// The characters and the capsule move on it together. No bounce: text that overshoots
        /// reads as a wobble.
        static let spring = BNSpring(duration: 0.35, bounce: 0)
        /// How far a character comes from and goes to, in its own heights.
        private static let travel: CGFloat = 0.5

        /// A character as the label draws it.
        struct Piece {
            let text: String
            let picture: CGImage?
            /// Where the picture stands, from the leading edge of the capsule.
            let frame: CGRect
            /// Where the character itself starts in it, from the same edge.
            let start: CGFloat
        }

        /// The character in each slot, and those on their way out.
        private var standing: [Glyph] = []
        private var leaving: [Glyph] = []
        /// Counts the changes, so that each clears away only what it sent off.
        private(set) var change = 0

        init(showing pieces: [Piece]) {
            super.init(frame: .zero)
            isUserInteractionEnabled = false
            for (slot, piece) in pieces.enumerated() {
                standing.append(add(piece, slot: slot))
            }
        }

        nonisolated deinit {}

        @available(*, unavailable)
        required init?(coder _: NSCoder) {
            fatalError("init(coder:) is not supported")
        }

        /// Puts the new characters where they start from and hands back what carries every one to
        /// its place, to be run on ``spring``. A character still on its way out turns back from
        /// where it is when the new text has it in its slot again.
        func turn(to pieces: [Piece], countsDown: Bool) -> () -> Void {
            change += 1
            var changes: [() -> Void] = []
            var next: [Glyph] = []
            for (slot, piece) in pieces.enumerated() {
                if slot < standing.count, standing[slot].text == piece.text {
                    next.append(standing[slot])
                } else if let index = leaving.firstIndex(where: { $0.slot == slot && $0.text == piece.text }) {
                    next.append(leaving.remove(at: index))
                } else {
                    let glyph = add(piece, slot: slot)
                    glyph.alpha = 0
                    glyph.center.y += piece.frame.height * Self.travel * (countsDown ? -1 : 1)
                    next.append(glyph)
                }
                let glyph = next[slot]
                glyph.show(piece)
                changes.append {
                    glyph.alpha = 1
                    glyph.center = CGPoint(x: piece.frame.midX, y: piece.frame.midY)
                }
            }
            for glyph in standing where !next.contains(glyph) {
                glyph.leftIn = change
                leaving.append(glyph)
                let away = glyph.bounds.height * (0.5 + Self.travel * (countsDown ? 1 : -1))
                changes.append {
                    glyph.alpha = 0
                    glyph.center.y = away
                }
            }
            standing = next
            return { changes.forEach { $0() } }
        }

        /// Takes away the characters the change sent off, unless a later one brought them back.
        func clear(after change: Int) {
            leaving.removeAll { glyph in
                guard glyph.leftIn <= change else { return false }
                glyph.removeFromSuperview()
                return true
            }
        }

        private func add(_ piece: Piece, slot: Int) -> Glyph {
            let glyph = Glyph(piece, slot: slot)
            addSubview(glyph)
            return glyph
        }

        /// One character on screen.
        private final class Glyph: UIView {
            let text: String
            let slot: Int
            /// The change that sent it off.
            var leftIn = 0
            private var start: CGFloat

            init(_ piece: Piece, slot: Int) {
                text = piece.text
                start = piece.start
                self.slot = slot
                super.init(frame: piece.frame)
                layer.contents = piece.picture
            }

            nonisolated deinit {}

            @available(*, unavailable)
            required init?(coder _: NSCoder) {
                fatalError("init(coder:) is not supported")
            }

            /// Takes the picture of the same character in another text, and leaves the character
            /// where it stands: its neighbours may have moved it, and its piece may be wider.
            func show(_ piece: Piece) {
                layer.contents = piece.picture
                bounds.size = piece.frame.size
                center.x = piece.frame.midX + start - piece.start
                start = piece.start
            }
        }
    }
#endif

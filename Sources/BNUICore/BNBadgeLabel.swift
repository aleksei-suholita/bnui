#if canImport(UIKit)
    import UIKit

    /// A label with horizontal breathing room, so a two-digit badge does not touch the capsule.
    ///
    /// UILabel has no text insets, so the intrinsic size is widened by hand; a `width >= height`
    /// constraint on the badge then keeps a single digit circular rather than an oval.
    final class BNBadgeLabel: UILabel {
        nonisolated deinit {}

        var horizontalInset: CGFloat = 5 {
            didSet { invalidateIntrinsicContentSize() }
        }

        override var intrinsicContentSize: CGSize {
            let base = super.intrinsicContentSize
            return CGSize(width: base.width + 2 * horizontalInset, height: base.height)
        }

        /// The text starts this far from the capsule's leading edge, which is what puts it in the
        /// middle: the capsule is as wide as the text and two insets, or a circle about a narrower
        /// one. Counted from the edge rather than centred, because the roll cuts the text into
        /// characters and has to know where each of them starts.
        private var leadingInset: CGFloat {
            let base = super.intrinsicContentSize
            let scale = max(traitCollection.displayScale, 1)
            return max(horizontalInset, ((base.height - base.width) / 2 * scale).rounded(.down) / scale)
        }

        override func drawText(in rect: CGRect) {
            // The roll draws the text meanwhile.
            guard rolling == nil else { return }
            drawOwnText(in: rect)
        }

        private func drawOwnText(in rect: CGRect) {
            let inset = leadingInset
            let width = min(super.intrinsicContentSize.width, rect.width - inset)
            let x = isRightToLeft ? rect.maxX - inset - width : rect.minX + inset
            super.drawText(in: CGRect(x: x, y: rect.minY, width: width, height: rect.height))
        }

        private var isRightToLeft: Bool {
            effectiveUserInterfaceLayoutDirection == .rightToLeft
        }

        // MARK: - Roll

        /// The roll drawn in place of the label's own text while a change is under way.
        private var rolling: BNBadgeRoll?

        /// Rolls the characters that change into the ones of `newText`, and runs `layout` on the
        /// same spring. The label takes the text at once, so that layout measures the capsule by it.
        /// A change that lands meanwhile turns the roll towards it from wherever it has got to.
        func roll(to newText: String, countsDown: Bool, alongside layout: @escaping () -> Void) {
            var changes: () -> Void = {}
            UIView.performWithoutAnimation {
                let roll = rolling ?? startRoll()
                text = newText
                changes = roll.turn(to: pieces(), countsDown: countsDown)
            }
            guard let roll = rolling else { return }
            let change = roll.change
            BNTransition.spring(BNBadgeRoll.spring).run {
                changes()
                layout()
            } completion: { [weak self, weak roll] _ in
                guard let self, let roll, roll === rolling else { return }
                if roll.change == change {
                    endRoll()
                } else {
                    roll.clear(after: change)
                }
            }
        }

        /// Shows the label's own text again, whatever the roll has got to.
        func endRoll() {
            guard let rolling else { return }
            rolling.removeFromSuperview()
            self.rolling = nil
            setNeedsDisplay()
        }

        private func startRoll() -> BNBadgeRoll {
            let roll = BNBadgeRoll(showing: pieces())
            addSubview(roll)
            rolling = roll
            place(roll)
            return roll
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            if let rolling {
                place(rolling)
            }
        }

        private func place(_ roll: BNBadgeRoll) {
            roll.center = CGPoint(x: isRightToLeft ? bounds.width : 0, y: 0)
        }

        /// The text as the label draws it, cut into its characters. The cuts go between them, and
        /// the outer pieces reach the capsule's edges, so together the pieces are the whole picture.
        private func pieces() -> [BNBadgeRoll.Piece] {
            let text = text ?? ""
            let measured = intrinsicContentSize
            let size = CGSize(width: max(measured.width, measured.height), height: measured.height)
            let scale = max(traitCollection.displayScale, 1)
            let format = UIGraphicsImageRendererFormat(for: traitCollection)
            format.scale = scale
            var picture: CGImage?
            traitCollection.performAsCurrent {
                picture = UIGraphicsImageRenderer(size: size, format: format).image { _ in
                    drawOwnText(in: CGRect(origin: .zero, size: size))
                }.cgImage
            }
            let slots = BNBadgeRollSlots.split(text, rightToLeft: isRightToLeft)
            let edge = isRightToLeft ? size.width : 0
            var pieces: [BNBadgeRoll.Piece] = []
            var passed = ""
            for (index, slot) in slots.enumerated() {
                let near = leadingInset + width(of: passed)
                passed = isRightToLeft ? slot + passed : passed + slot
                let far = leadingInset + width(of: passed)
                let from = index == 0 ? 0 : (near * scale).rounded() / scale
                let to = index == slots.count - 1 ? size.width : (far * scale).rounded() / scale
                let frame = CGRect(x: isRightToLeft ? size.width - to : from, y: 0, width: to - from, height: size.height)
                pieces.append(BNBadgeRoll.Piece(
                    text: slot,
                    picture: picture?.cropping(to: frame.applying(CGAffineTransform(scaleX: scale, y: scale))),
                    frame: frame.offsetBy(dx: -edge, dy: 0),
                    start: isRightToLeft ? -far : near,
                ))
            }
            return pieces
        }

        private func width(of text: String) -> CGFloat {
            (text as NSString).size(withAttributes: [.font: font as Any]).width
        }
    }
#endif

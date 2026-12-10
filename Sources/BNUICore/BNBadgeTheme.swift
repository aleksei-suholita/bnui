#if canImport(UIKit)
    import UIKit

    /// How a ``BNBadge`` looks — the same on a tab bar's section and on a button. Each control's
    /// theme carries one: `BNTabBarTheme.badge`, `BNButtonTheme.badge`.
    public struct BNBadgeTheme: Equatable {
        /// The corner of what the badge marks that it hangs from — a section's icon, a button's
        /// outline — on the trailing side, which a right-to-left layout mirrors.
        public enum Position: Equatable, Sendable {
            case topTrailing
            /// Under a section's icon the badge lies over its title, when the title is shown.
            case bottomTrailing
        }

        /// How a changed count or text gives way to the new one. Under Reduce Motion the controls
        /// change it at once, whichever it is.
        public enum ContentTransition: Equatable, Sendable {
            /// The characters that change roll into their new ones while the rest stay where they
            /// are. A number that goes down rolls down. The default.
            case roll
            /// The old text fades into the new one, over the control's own cross-fade.
            case crossFade
        }

        public var position: Position
        public var background: UIColor
        public var text: UIColor
        /// Semibold `caption2` with digits of one width unless set, following Dynamic Type.
        ///
        /// Digits of one width hold a counter still: every two-digit number is as wide as any
        /// other, and the digit that stays does not move as the next one changes. A font of the
        /// host's own does the same with such digits — `monospacedDigitSystemFont(ofSize:weight:)`.
        public var font: UIFont
        /// The largest text size the badge follows Dynamic Type to. What it marks keeps one size,
        /// and a badge that went on growing would cover it.
        public var maximumContentSizeCategory: UIContentSizeCategory
        /// The largest count shown as is; past it, the limit and a plus — "99+". A cap on the
        /// badge's width as much as on its number.
        public var countLimit: Int
        /// How far a text badge reaches back over the point it hangs from. Pinned there, it grows
        /// away from what it marks, so a long one never covers it.
        public var overlap: CGFloat
        /// The side of a dot, which sits centred on the point it hangs from.
        public var dotSide: CGFloat
        /// The scale a badge pops in from and shrinks back to; 1 makes it only fade.
        public var appearScale: CGFloat
        /// How a changed count or text gives way to the new one: a roll unless set. A badge that
        /// comes, goes or changes into a dot pops either way.
        public var contentTransition: ContentTransition

        public init(
            position: Position = .topTrailing,
            background: UIColor = .systemRed,
            text: UIColor = .white,
            font: UIFont? = nil,
            maximumContentSizeCategory: UIContentSizeCategory = .accessibilityMedium,
            countLimit: Int = 99,
            overlap: CGFloat = 9,
            dotSide: CGFloat = 8,
            appearScale: CGFloat = 0.5,
            contentTransition: ContentTransition = .roll,
        ) {
            self.position = position
            self.background = background
            self.text = text
            self.font = font ?? Self.standardFont
            self.maximumContentSizeCategory = maximumContentSizeCategory
            self.countLimit = countLimit
            self.overlap = overlap
            self.dotSide = dotSide
            self.appearScale = appearScale
            self.contentTransition = contentTransition
        }

        public static let standard = BNBadgeTheme()

        /// A count reads at a glance in a heavier weight than the text around it. Scaled through
        /// the text style's metrics, so it follows Dynamic Type as the system's own `caption2` does.
        private static var standardFont: UIFont {
            let base = UIFont.preferredFont(
                forTextStyle: .caption2,
                compatibleWith: UITraitCollection(preferredContentSizeCategory: .large),
            )
            let font = UIFont.monospacedDigitSystemFont(ofSize: base.pointSize, weight: .semibold)
            return UIFontMetrics(forTextStyle: .caption2).scaledFont(for: font)
        }
    }
#endif

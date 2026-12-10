@testable import BNUICore
import Foundation
import Testing

@Suite("BNBadge")
struct BNBadgeTests {
    private let english = Locale(identifier: "en_US")

    @Test
    func `a count of zero or less draws nothing`() {
        #expect(BNBadge.count(0).appearance(countLimit: 99, locale: english) == nil)
        #expect(BNBadge.count(-3).appearance(countLimit: 99, locale: english) == nil)
    }

    @Test
    func `a count up to the limit reads as is`() {
        #expect(BNBadge.count(7).appearance(countLimit: 99, locale: english) == .text("7"))
        #expect(BNBadge.count(99).appearance(countLimit: 99, locale: english) == .text("99"))
    }

    @Test
    func `a count past the limit reads as the limit and a plus`() {
        #expect(BNBadge.count(100).appearance(countLimit: 99, locale: english) == .text("99+"))
        #expect(BNBadge.count(12).appearance(countLimit: 9, locale: english) == .text("9+"))
    }

    @Test
    func `a count is written in the user's digits`() {
        #expect(BNBadge.count(5).appearance(countLimit: 99, locale: Locale(identifier: "fa_IR")) == .text("۵"))
    }

    @Test
    func `an empty text draws nothing`() {
        #expect(BNBadge.text("").appearance(countLimit: 99) == nil)
        #expect(BNBadge.text("New").appearance(countLimit: 99) == .text("New"))
    }

    @Test
    func `a dot draws a dot`() {
        #expect(BNBadge.dot(accessibilityLabel: "New posts").appearance(countLimit: 99) == .dot)
    }

    @Test
    func `the host's words are spoken over what is shown`() {
        let labelled = BNBadge.count(3, accessibilityLabel: "3 unread")
        #expect(labelled.spokenText(countLimit: 99, locale: english) == "3 unread")
        #expect(BNBadge.count(3).spokenText(countLimit: 99, locale: english) == "3")
        #expect(BNBadge.text("New").spokenText(countLimit: 99) == "New")
        #expect(BNBadge.dot(accessibilityLabel: "New posts").spokenText(countLimit: 99) == "New posts")
    }

    @Test
    func `a badge that draws nothing says nothing`() {
        // A label must not speak for a badge that is not on screen.
        #expect(BNBadge.count(0, accessibilityLabel: "none unread").spokenText(countLimit: 99) == nil)
    }

    @Test
    func `a smaller count rolls down and a larger one up`() {
        #expect(BNBadge.count(9).countsDown(from: .count(10)))
        #expect(!BNBadge.count(10).countsDown(from: .count(9)))
        // Drawn as "99+" and "99": the same number to read, but fewer than before.
        #expect(BNBadge.count(99).countsDown(from: .count(120)))
    }

    @Test
    func `a text rolls by the number in it, and up without one`() {
        #expect(BNBadge.text("2 left").countsDown(from: .text("3 left")))
        #expect(BNBadge.text("2 left").countsDown(from: .count(3)))
        #expect(!BNBadge.text("New").countsDown(from: .count(3)))
        #expect(!BNBadge.count(3).countsDown(from: .dot(accessibilityLabel: "New posts")))
    }

    @Test
    func `a roll counts characters from the edge that keeps its place`() {
        #expect(BNBadgeRollSlots.split("99+", rightToLeft: false) == ["9", "9", "+"])
        // The capsule grows to the left there, so the last digit is the one that stays.
        #expect(BNBadgeRollSlots.split("10", rightToLeft: true) == ["0", "1"])
        #expect(BNBadgeRollSlots.split("", rightToLeft: false).isEmpty)
    }

    @Test
    func `a text whose characters may stand in another order rolls whole`() {
        // A right-to-left line puts the plus on the left.
        #expect(BNBadgeRollSlots.split("99+", rightToLeft: true) == ["99+"])
        #expect(BNBadgeRollSlots.split("חדש", rightToLeft: true) == ["חדש"])
        #expect(BNBadgeRollSlots.split("٣٤", rightToLeft: false) == ["٣", "٤"])
    }

    @Test
    func `a menu shows what the badge shows, and a dot by its words`() {
        #expect(BNBadge.count(120).menuText(countLimit: 99, locale: english) == "99+")
        #expect(BNBadge.count(3, accessibilityLabel: "3 unread").menuText(countLimit: 99, locale: english) == "3")
        #expect(BNBadge.dot(accessibilityLabel: "New posts").menuText(countLimit: 99) == "New posts")
        #expect(BNBadge.count(0).menuText(countLimit: 99) == nil)
    }
}

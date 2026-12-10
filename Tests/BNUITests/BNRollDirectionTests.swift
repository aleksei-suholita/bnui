@testable import BNUICore
import Foundation
import Testing

@Suite("BNRollDirection")
struct BNRollDirectionTests {
    @Test
    func `a smaller number rolls down and a larger one up`() {
        #expect(BNRollDirection.countsDown(from: "12 items", to: "9 items"))
        #expect(!BNRollDirection.countsDown(from: "1 item", to: "2 items"))
        #expect(BNRollDirection.countsDown(from: "$19.99", to: "$9.99"))
    }

    @Test
    func `a text without a number rolls up, as the system does`() {
        #expect(!BNRollDirection.countsDown(from: "Save", to: "Saved"))
        #expect(!BNRollDirection.countsDown(from: "3 items", to: "Checkout"))
        #expect(!BNRollDirection.countsDown(from: nil, to: "1"))
    }

    @Test
    func `separators between digits are skipped and a separator elsewhere ends the number`() {
        #expect(BNRollDirection.number(in: "Pay 1,500.00") == Decimal(150_000))
        #expect(BNRollDirection.number(in: "1, 5") == Decimal(1))
        #expect(BNRollDirection.number(in: "Buy 3.") == Decimal(3))
        #expect(BNRollDirection.number(in: "Buy") == nil)
    }
}

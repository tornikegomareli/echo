import CoreGraphics
import Testing

@testable import EchoMobile

struct PointerPushTests {
  // What shows on an upright phone.
  private let shown = CGRect(x: 8, y: 116, width: 386, height: 600)

  @Test("a pointer the view left behind comes back to the nearest margin's line, and one that shows stays")
  func keptInSight() throws {
    let margin = PointerPush.margin(shown.width)
    let down = PointerPush.margin(shown.height)
    #expect(PointerPush.kept(CGPoint(x: 200, y: 400), in: shown) == nil)
    let kept = try #require(PointerPush.kept(CGPoint(x: 900, y: 50), in: shown))
    #expect(abs(kept.x - (shown.maxX - margin)) < 0.001)
    #expect(abs(kept.y - (shown.minY + down)) < 0.001)
  }

  @Test("inside the margins nothing moves")
  func inside() {
    var push = PointerPush()
    #expect(push.push(CGPoint(x: 200, y: 400), in: shown) == .zero)
  }

  @Test("past a margin the view moves exactly as far as the pointer went past it, either way")
  func past() {
    var push = PointerPush()
    let margin = PointerPush.margin(shown.width)
    let right = push.push(CGPoint(x: shown.maxX - margin + 5, y: 400), in: shown)
    #expect(abs(right.dx - 5) < 0.000_001)
    let top = push.push(CGPoint(x: 200, y: shown.minY + 2), in: shown)
    #expect(abs(top.dy - (2 - PointerPush.margin(shown.height))) < 0.000_001)
  }

  @Test("the margin grows with what shows, within its bounds")
  func margin() {
    let lengths: [CGFloat] = [100, 300, 450, 2000]
    let margins = lengths.map(PointerPush.margin)
    #expect(margins == margins.sorted())
    #expect(margins[1] < margins[2])
    #expect(margins.first == margins.first.map { _ in PointerPush.margin(50) })
    #expect(margins.last == PointerPush.margin(5000))
  }

  @Test("a pointer out of view brings the view to it on the next move")
  func outOfView() {
    var push = PointerPush()
    #expect(push.push(CGPoint(x: 900, y: 400), in: shown).dx > 900 - shown.maxX)
  }

  @Test("a pointer put past the lines may stand there, pushes only as it goes further, and once back in not again")
  func placedPast() {
    var push = PointerPush()
    let put = CGPoint(x: shown.maxX - 10, y: shown.minY + 10)
    push.placed(put, in: shown)
    for wobble in [put, CGPoint(x: put.x - 4, y: put.y + 4), put] {
      #expect(push.push(wobble, in: shown) == .zero)
    }
    let further = push.push(CGPoint(x: put.x + 3, y: put.y - 2), in: shown)
    #expect(abs(further.dx - 3) < 0.001 && abs(further.dy + 2) < 0.001)
    #expect(push.push(CGPoint(x: 200, y: 400), in: shown) == .zero)
    let again = push.push(put, in: shown)
    #expect(abs(again.dx - (PointerPush.margin(shown.width) - 10)) < 0.001)
  }

  @Test("a pointer put past a line stays in view once less of the picture shows")
  func placedThenLess() {
    var push = PointerPush()
    push.placed(CGPoint(x: 200, y: shown.maxY - 5), in: shown)
    let less = CGRect(x: shown.minX, y: shown.minY, width: shown.width, height: 250)
    let at = CGPoint(x: 200, y: less.maxY + 20)
    #expect(at.y - push.push(at, in: less).dy <= less.maxY)
  }
}

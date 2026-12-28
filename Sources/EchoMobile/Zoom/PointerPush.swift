import CoreGraphics

/// How Trackpad mode's pointer moves the view of a zoomed picture: inside a margin along each edge of what shows,
/// nothing moves; once it goes past a margin's line, the view moves by exactly as far as it went past, in the same
/// frame, so the pointer stays on the line and the finger seems to drag the view, and it stops the moment the finger
/// does. A pointer two fingers' scroll left past a line, as near an edge, may stand as far past it until it comes back
/// in, so its next move never makes the view jump. A pointer out of view brings the view to it as it next moves, and
/// one the view left behind as it moved without it, as a drag in the map moves it, comes back to the margin's line
/// nearest it, so a click never lands on what doesn't show. Pure.
nonisolated struct PointerPush {
  // The margin: a sixth of what shows, never less than 32 points nor more than 96.
  private static let share: CGFloat = 6
  private static let least: CGFloat = 32
  private static let most: CGFloat = 96

  // How far past the margins' lines the pointer may stand, across and down.
  private var allowed = CGVector.zero

  /// The margin along an edge of what shows.
  ///
  /// - Parameter length: What shows across, for the sides, or down, for the top and bottom, in points.
  /// - Returns: The margin, in points.
  static func margin(_ length: CGFloat) -> CGFloat {
    min(max(length / share, least), most)
  }

  /// The pointer was put somewhere with no push, as two fingers' scroll puts it under them: it may stand there.
  ///
  /// - Parameters:
  ///   - pointer: Where the pointer is, on the stage.
  ///   - shown: What shows of the picture, on the stage.
  mutating func placed(_ pointer: CGPoint, in shown: CGRect) {
    allowed = Self.past(pointer, in: shown)
  }

  /// How far the view moves for the pointer where it is now.
  ///
  /// - Parameters:
  ///   - pointer: Where the pointer is, on the stage.
  ///   - shown: What shows of the picture, on the stage.
  /// - Returns: How far, across and down, in points; none inside the margins.
  mutating func push(_ pointer: CGPoint, in shown: CGRect) -> CGVector {
    let past = Self.past(pointer, in: shown)
    allowed = CGVector(
      dx: Self.still(allowed.dx, at: past.dx, margin: Self.margin(shown.width)),
      dy: Self.still(allowed.dy, at: past.dy, margin: Self.margin(shown.height))
    )
    return CGVector(dx: Self.beyond(allowed.dx, past.dx), dy: Self.beyond(allowed.dy, past.dy))
  }

  /// Where the pointer comes back to once the view moved without it: the nearest point inside the margins of what
  /// shows, or where it is while it shows.
  ///
  /// - Parameters:
  ///   - pointer: Where the pointer is, on the stage.
  ///   - shown: What shows of the picture, on the stage.
  /// - Returns: Where it comes back to; nil while it shows.
  static func kept(_ pointer: CGPoint, in shown: CGRect) -> CGPoint? {
    guard !shown.contains(pointer) else {
      return nil
    }
    let past = past(pointer, in: shown)
    return CGPoint(x: pointer.x - past.dx, y: pointer.y - past.dy)
  }

  // How far past a line the pointer may still stand along one way, now that it is `past` it: as far as before until it
  // is back in, and never out of view, as when a keyboard since took some of the room.
  private static func still(_ allowed: CGFloat, at past: CGFloat, margin: CGFloat) -> CGFloat {
    allowed * past > .zero ? min(max(allowed, -margin), margin) : .zero
  }

  // How much further past a line the pointer is than it may stand, along one way.
  private static func beyond(_ allowed: CGFloat, _ past: CGFloat) -> CGFloat {
    past < .zero ? min(past - allowed, .zero) : max(past - allowed, .zero)
  }

  // How far a pointer is past the margins' lines, across and down.
  private static func past(_ pointer: CGPoint, in shown: CGRect) -> CGVector {
    CGVector(
      dx: past(pointer.x, from: shown.minX, to: shown.maxX, margin: margin(shown.width)),
      dy: past(pointer.y, from: shown.minY, to: shown.maxY, margin: margin(shown.height))
    )
  }

  // How far a place along one way is past either margin's line.
  private static func past(_ place: CGFloat, from low: CGFloat, to high: CGFloat, margin: CGFloat) -> CGFloat {
    if place < low + margin {
      return place - (low + margin)
    }
    return place > high - margin ? place - (high - margin) : .zero
  }
}

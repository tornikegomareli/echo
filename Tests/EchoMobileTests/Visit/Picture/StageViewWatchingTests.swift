#if os(iOS)
  import CoreGraphics
  import EchoFront
  import EchoTestClock
  import EchoTestSupport
  import EchoUI
  import Testing
  import UIKit

  @testable import EchoMobile

  /// What a finger's slide over the picture does while the person only watches, on a real stage in a window.
  @MainActor
  struct StageViewWatchingTests {
    private let room = CGSize(width: 402, height: 700)
    // A finger that rolled this far slid, and UIKit still reads it as a tap.
    private let rolled = StageGesture.tapSlack + 2

    @Test("a slide on the picture at Fit bounces Control, and UIKit reading it as a tap too bounces it no second time")
    func slideBounces() throws {
      try watching { stage, _, told in
        try slide(on: stage, from: middle(of: stage), by: CGPoint(x: 0, y: -rolled))
        #expect(told.all == ["bounce"])
        stage.fingersTapped(EndedTap())
        #expect(told.all == ["bounce"])
        try slide(on: stage, from: middle(of: stage), by: .zero)
        stage.fingersTapped(EndedTap())
        #expect(told.all == ["bounce", "bounce"])
      }
    }

    @Test("a tap that rolled on a covered picture still puts away what covers it, and its slide bounces nothing")
    func rolledTapUncovers() throws {
      try watching { stage, pane, told in
        pane.input.cover(true)
        try slide(on: stage, from: middle(of: stage), by: CGPoint(x: 0, y: -rolled))
        #expect(told.all.isEmpty)
        stage.fingersTapped(EndedTap())
        #expect(told.all == ["uncover"])
      }
    }

    @Test("a finger in from the edge or taken by iOS, one beside the picture, and one that pans it bounce nothing")
    func otherSlides() throws {
      try watching { stage, pane, told in
        let frame = stage.card.frame
        let up = CGPoint(x: 0, y: -60)
        try slide(on: stage, from: middle(of: stage), by: up, cancelled: true)
        let edge = CGPoint(x: 1, y: frame.midY)
        try #require(stage.onPicture(edge))
        slide(on: stage, from: edge, by: CGPoint(x: 60, y: 0))
        let beside = CGPoint(x: frame.midX, y: frame.maxY + 40)
        try #require(!stage.onPicture(beside))
        slide(on: stage, from: beside, by: up)
        pane.zoomed(to: .zoomed(1), middle: CGPoint(x: 0.5, y: 0.5))
        stage.update()
        stage.layoutIfNeeded()
        try #require(stage.scroller.isScrollEnabled)
        try slide(on: stage, from: middle(of: stage), by: up)
        #expect(told.all.isEmpty)
      }
    }

    private func middle(of stage: StageView) throws -> CGPoint {
      let middle = CGPoint(x: stage.card.frame.midX, y: stage.card.frame.midY)
      try #require(stage.onPicture(middle))
      return middle
    }

    // One finger that lands at `point` of the stage, slides by `way`, and lifts or is taken.
    private func slide(on stage: StageView, from point: CGPoint, by way: CGPoint, cancelled: Bool = false) {
      let end = FingerSample(point: CGPoint(x: point.x + way.x, y: point.y + way.y), time: .milliseconds(200))
      stage.fingerWatch?.landed(.zero)
      stage.fingerWatch?.travelled(way, .milliseconds(150))
      stage.fingerWatch?.ended(ObjectIdentifier(stage), end, cancelled)
      stage.fingerWatch?.lifted(end.time)
    }

    // Studio watched at Fit, and each time Control was asked to bounce or what covers the picture to go.
    private func watching(_ body: (StageView, StagePane, Recorder<String>) throws -> Void) throws {
      try UIWindow.test { window in
        let pane = StageSample.pane(
          pointing: .touch,
          shape: nil,
          device: .iPhone,
          watching: true,
          clock: ManualClock()
        )
        let told = Recorder<String>()
        pane.events.watchingInput = { told.record("bounce") }
        pane.events.uncover = { told.record("uncover") }
        pane.room(PictureRoom(whole: room))
        try window.withStage(pane, size: room) { stage in
          stage.update()
          stage.layoutIfNeeded()
          try body(stage, pane, told)
        }
      }
    }
  }
#endif

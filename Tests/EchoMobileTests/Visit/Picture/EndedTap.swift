#if os(iOS)
  import UIKit

  // A tap UIKit has just read, in the middle of the view it is read in.
  final class EndedTap: UITapGestureRecognizer {
    override var state: UIGestureRecognizer.State {
      get { .ended }
      set {}
    }

    override func location(in view: UIView?) -> CGPoint {
      CGPoint(x: view?.bounds.midX ?? 0, y: view?.bounds.midY ?? 0)
    }
  }
#endif

#if os(iOS)
    import CoreGraphics

    /// How the Times tab lays out its two panels (prayer list · Now/Direction), resolved from the
    /// window size in points — never from device idiom or size class (spec §6.7). The phone-idiom
    /// iPhone Duo reports a compact width in portrait, so size class alone cannot pick two panels.
    enum PanelArrangement: String, Sendable {
        /// Today's one-column layout (phones, Slide Over, narrow Split View, Duo outer screen).
        case single
        /// Two panels left/right (mirrors under RTL).
        case sideBySide
        /// Two panels top/bottom.
        case stacked

        /// Accessibility identifier for the layout container (read by the adaptive-layout UI tests).
        var accessibilityID: String { "panelArrangement-\(rawValue)" }

        /// Rules (points):
        /// - width < 600 → `.single`
        /// - width ≥ 640, width ≥ 1.1 × height and height ≥ 560 → `.sideBySide`
        /// - otherwise height ≥ 560 → `.stacked`, else `.single`
        ///
        /// The `height ≥ 560` floor on side-by-side reconciles the spec table's 900×450 row (a short
        /// Stage Manager window) which must stay `.single`.
        ///
        /// Hysteresis: when `previous` differs from the strict result, `previous` is kept if it still
        /// holds once every threshold is moved 5% in its favour, so a resize hovering near a boundary
        /// (or a square-ish window) does not flip back and forth.
        static func resolve(size: CGSize, previous: PanelArrangement?) -> PanelArrangement {
            let strict = classify(size, Thresholds.standard)
            guard let previous, previous != strict else { return strict }
            return classify(size, Thresholds.standard.biased(toward: previous)) == previous ? previous : strict
        }

        // MARK: - Internals

        struct Thresholds {
            var minWidth: CGFloat // below → single
            var sideMinWidth: CGFloat
            var sideAspect: CGFloat // width / height
            var sideMinHeight: CGFloat
            var stackMinHeight: CGFloat

            static let standard = Thresholds(minWidth: 600, sideMinWidth: 640, sideAspect: 1.1,
                                             sideMinHeight: 560, stackMinHeight: 560)
            static let slack: CGFloat = 0.05

            /// Each threshold moved 5% in the direction that makes `target` easier to reach.
            func biased(toward target: PanelArrangement) -> Thresholds {
                let easier = 1 - Self.slack, harder = 1 + Self.slack
                var t = self
                switch target {
                case .single:
                    t.minWidth *= harder
                    t.sideMinWidth *= harder; t.sideAspect *= harder; t.sideMinHeight *= harder
                    t.stackMinHeight *= harder
                case .sideBySide:
                    t.minWidth *= easier
                    t.sideMinWidth *= easier; t.sideAspect *= easier; t.sideMinHeight *= easier
                case .stacked:
                    t.minWidth *= easier
                    t.sideMinWidth *= harder; t.sideAspect *= harder; t.sideMinHeight *= harder
                    t.stackMinHeight *= easier
                }
                return t
            }
        }

        static func classify(_ size: CGSize, _ t: Thresholds) -> PanelArrangement {
            let w = size.width, h = size.height
            guard w >= t.minWidth else { return .single }
            if w >= t.sideMinWidth, w >= t.sideAspect * h, h >= t.sideMinHeight {
                return .sideBySide
            }
            return h >= t.stackMinHeight ? .stacked : .single
        }
    }
#endif

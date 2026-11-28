import CoreLocation
import Testing
import UIKit
@testable import iqamah_iOS

/// BUG-0084: the Qibla heading observer (Qiblah tab and the two-panel `NowAndDirectionPanel`)
/// tells Core Location the interface orientation, so landscape headings are not 90° off.
/// The mapping is pure; the on-device result still needs a device pass.
@Suite("Qibla heading orientation mapping (BUG-0084)")
struct HeadingOrientationTests {
    @Test("every interface orientation maps to the matching device orientation", arguments: [
        (UIInterfaceOrientation.portrait, CLDeviceOrientation.portrait),
        (.portraitUpsideDown, .portraitUpsideDown),
        (.landscapeLeft, .landscapeRight),
        (.landscapeRight, .landscapeLeft),
        (.unknown, .portrait),
    ])
    func mapping(interface: UIInterfaceOrientation, device: CLDeviceOrientation) {
        #expect(QiblahHeadingObserver.deviceOrientation(for: interface) == device)
    }

    @Test("portrait keeps Core Location's default, so portrait behaviour is unchanged")
    func portraitIsDefault() {
        #expect(QiblahHeadingObserver.deviceOrientation(for: .portrait) == CLLocationManager().headingOrientation)
    }
}

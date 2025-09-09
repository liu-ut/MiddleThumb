import CoreGraphics
import Foundation

class EventTap {
    let eventsOfInterest: CGEventMask
    let callback: CGEventTapCallBack
    var tap: CFMachPort?
    init(types: [CGEventType], callback: @escaping CGEventTapCallBack) {
        self.eventsOfInterest = CGEventMask(types.reduce(0) { $0 | (1 << $1.rawValue) })
        self.callback = callback
    }
    func start() {
        self.tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: self.eventsOfInterest,
            callback: self.callback, userInfo: nil)
        guard let tap = self.tap else {
            print("Unable to create eventtap. Is Accessibility enabled?")
            return
        }
        CGEvent.tapEnable(tap: tap, enable: true)
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
    }
}

infix operator ~~ : ComparisonPrecedence
extension CGEventFlags {
    static func ~~ (a: CGEventFlags, b: CGEventFlags) -> Bool {
        let mask = CGEventFlags.init([
            .maskShift,
            .maskControl,
            .maskAlternate,
            .maskCommand,
            .maskSecondaryFn,
        ]).rawValue
        return a.rawValue & mask == b.rawValue & mask
    }
}
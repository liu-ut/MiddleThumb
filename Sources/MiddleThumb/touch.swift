import CoreGraphics
import Foundation
import MultitouchSupportObjC

nonisolated(unsafe) private var nFingers = 0
nonisolated(unsafe) private var thumb = false
nonisolated(unsafe) private var middleDown = false

let touchCallback: MTFrameCallbackFunction = {
  _, touches, numTouches, _, _ in
  let touches = UnsafeBufferPointer(start: touches, count: Int(numTouches))
  thumb = touches.contains { $0.fingerID == 1 && $0.pressure > 80 }
  nFingers = touches.count { $0.stage == .touching }
}

func registerCallback() {
  let devices = MTDeviceCreateList() as? [MTDevice] ?? []
  for device in devices {
    device.unregister(contactFrameCallback: touchCallback)
    device.register(contactFrameCallback: touchCallback)
    device.start(runMode: .LESS_VERBOSE)
  }
}

let deviceAddedCallback: IOServiceMatchingCallback = {
  _, iterator in
  while case let device = IOIteratorNext(iterator), device != 0 {
    // We don't actually need to do anything with the device, just iterating
    // through it is enough to clear the notification.
    IOObjectRelease(device)
  }

  print("Multitouch device added, re-registering multitouch callback")
  registerCallback()
}

func watchDevices() {
  let notificationPort = IONotificationPortCreate(kIOMainPortDefault)
  let runLoopSource = IONotificationPortGetRunLoopSource(notificationPort).takeUnretainedValue()
  CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .defaultMode)
  var iterator: io_iterator_t = 0
  let err = IOServiceAddMatchingNotification(
    notificationPort,
    kIOMatchedNotification,
    IOServiceMatching("AppleMultitouchDevice"),
    deviceAddedCallback,
    nil,
    &iterator,
  )
  deviceAddedCallback(nil, iterator)
  if err != KERN_SUCCESS {
    print("Error registering for device notifications: \(err)")
  }
}

func watchDidWake() {
  NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didWakeNotification,
    object: nil,
    queue: .main
  ) { _ in
    print("System woke up, re-registering multitouch callback")
    registerCallback()
  }
}

func touch() {
  registerCallback()
  watchDevices()
  watchDidWake()

  EventTap(types: [.leftMouseDown, .leftMouseUp]) { _, type, event, _ in
    if event.type == .leftMouseDown && nFingers == 2 && thumb {
      event.type = .otherMouseDown
      event.setIntegerValueField(.mouseEventButtonNumber, value: 2)
      middleDown = true
    } else if event.type == .leftMouseUp && middleDown {
      event.type = .otherMouseUp
      event.setIntegerValueField(.mouseEventButtonNumber, value: 2)
      middleDown = false
    }
    return Unmanaged.passUnretained(event)
  }.start()
}


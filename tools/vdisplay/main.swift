// build: swiftc -import-objc-header tools/vdisplay/vd.h tools/vdisplay/main.swift -o /tmp/vd
// run:   ZV_DEBUG=1 Badgertop > log & ; /tmp/vd 60 main   (virtuální 2560x1440 monitor jako hlavní, po 60 s se „odpojí“)
import Foundation
import CoreGraphics
// usage: vd <seconds> [main]
let secs = Double(CommandLine.arguments.dropFirst().first ?? "40")!
let makeMain = CommandLine.arguments.contains("main")
let desc = CGVirtualDisplayDescriptor()
desc.queue = DispatchQueue.main
desc.name = "Test Monitor"
desc.maxPixelsWide = 2560; desc.maxPixelsHigh = 1440
desc.sizeInMillimeters = CGSize(width: 600, height: 340)
desc.productID = 0x1234; desc.vendorID = 0x3456; desc.serialNum = 1
guard let disp = CGVirtualDisplay(descriptor: desc) else { print("create failed"); exit(1) }
let s = CGVirtualDisplaySettings()
s.hiDPI = 0
s.modes = [CGVirtualDisplayMode(width: 2560, height: 1440, refreshRate: 60)]
print("apply", disp.apply(s), "id", disp.displayID)
DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
    let v = disp.displayID, b = CGMainDisplayID()
    var cfg: CGDisplayConfigRef?
    CGBeginDisplayConfiguration(&cfg)
    if makeMain {
        // virtuální vlevo jako hlavní, vestavěný vpravo (jako u uživatele)
        CGConfigureDisplayOrigin(cfg, v, 0, 0)
        CGConfigureDisplayOrigin(cfg, b, 2560, 0)
    } else {
        CGConfigureDisplayOrigin(cfg, v, -2560, 0)
    }
    print("config", CGCompleteDisplayConfiguration(cfg, .forSession).rawValue)
}
DispatchQueue.main.asyncAfter(deadline: .now() + secs) { print("disconnect"); exit(0) }
dispatchMain()

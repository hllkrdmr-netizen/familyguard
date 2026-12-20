import Foundation
import Darwin
import UIKit

/// Sürecin işletim sistemi tarafından başlatıldığı an (soğuk açılış ölçümü).
enum ProcessClock {
    static let startDate: Date = {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        let result = sysctl(&mib, u_int(mib.count), &info, &size, nil, 0)
        guard result == 0 else { return Date() }
        let tv = info.kp_proc.p_un.__p_starttime
        return Date(timeIntervalSince1970: TimeInterval(tv.tv_sec) + TimeInterval(tv.tv_usec) / 1_000_000)
    }()

    static func sinceStart() -> TimeInterval {
        Date().timeIntervalSince(startDate)
    }
}

/// Kanıt için cihaz modeli ve iOS sürümü.
enum DeviceInfo {
    static var modelIdentifier: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        let identifier = mirror.children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(Character(UnicodeScalar(UInt8(value))))
        }
        return identifier.isEmpty ? "bilinmiyor" : identifier
    }

    static var summary: String {
        "\(modelIdentifier) · iOS \(UIDevice.current.systemVersion)"
    }
}

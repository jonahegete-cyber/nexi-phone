import Foundation

enum WindowsVersion: String, CaseIterable, Identifiable, Codable {
    case windows11 = "Windows 11"
    case windows10 = "Windows 10"

    var id: String { rawValue }
}

struct VMConfiguration: Codable {
    var windowsVersion: WindowsVersion
    var memoryMiB: Int
    var diskSizeGiB: Int

    static func recommended(for version: WindowsVersion) -> VMConfiguration {
        switch version {
        case .windows11:
            return VMConfiguration(windowsVersion: version, memoryMiB: 4096, diskSizeGiB: 64)
        case .windows10:
            return VMConfiguration(windowsVersion: version, memoryMiB: 3072, diskSizeGiB: 48)
        }
    }
}

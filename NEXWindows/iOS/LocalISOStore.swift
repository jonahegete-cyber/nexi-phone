import Foundation

enum LocalISOStoreError: LocalizedError {
    case unsupportedFile
    case fileNotFound
    case copyFailed(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedFile:
            return "Bitte wähle eine Datei mit der Endung .iso aus."
        case .fileNotFound:
            return "Die ausgewählte ISO-Datei wurde nicht gefunden."
        case .copyFailed(let reason):
            return "Die ISO konnte nicht gespeichert werden: \(reason)"
        }
    }
}

/// Keeps the user-selected Windows installer inside the app container.
/// The ISO remains on-device and can be used without a network connection.
enum LocalISOStore {
    static func importISO(from sourceURL: URL) async throws -> URL {
        try await Task.detached(priority: .userInitiated) {
            guard sourceURL.pathExtension.lowercased() == "iso" else {
                throw LocalISOStoreError.unsupportedFile
            }

            let hasAccess = sourceURL.startAccessingSecurityScopedResource()
            defer {
                if hasAccess {
                    sourceURL.stopAccessingSecurityScopedResource()
                }
            }

            guard FileManager.default.fileExists(atPath: sourceURL.path) else {
                throw LocalISOStoreError.fileNotFound
            }

            let manager = FileManager.default
            let appSupport = try manager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let folder = appSupport.appendingPathComponent("NEXWindows/InstallMedia", isDirectory: true)
            try manager.createDirectory(at: folder, withIntermediateDirectories: true)

            let destination = folder.appendingPathComponent("Windows-install.iso")
            do {
                if manager.fileExists(atPath: destination.path) {
                    try manager.removeItem(at: destination)
                }
                try manager.copyItem(at: sourceURL, to: destination)
            } catch {
                throw LocalISOStoreError.copyFailed(error.localizedDescription)
            }

            return destination
        }.value
    }

    static func localISOURL() -> URL? {
        guard let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            return nil
        }

        let url = appSupport
            .appendingPathComponent("NEXWindows/InstallMedia", isDirectory: true)
            .appendingPathComponent("Windows-install.iso")

        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
}

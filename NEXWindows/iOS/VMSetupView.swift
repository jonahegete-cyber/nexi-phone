import SwiftUI
import UniformTypeIdentifiers

struct VMSetupView: View {
    @State private var selectedVersion: WindowsVersion = .windows11
    @State private var selectedISO: URL? = LocalISOStore.localISOURL()
    @State private var showingISOImporter = false
    @State private var isImportingISO = false
    @State private var importError: String?
    @StateObject private var engine = VMEngine()

    private var configuration: VMConfiguration {
        .recommended(for: selectedVersion)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    versionPicker
                    installerPicker
                    configurationCard
                    engineStatus
                }
                .padding()
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.10))
            .navigationBarHidden(true)
            .fileImporter(
                isPresented: $showingISOImporter,
                allowedContentTypes: [.isoImage],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    Task { await importISO(from: url) }
                case .failure(let error):
                    importError = error.localizedDescription
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.cyan)
                Text("NEXWindows")
                    .font(.largeTitle.bold())
            }
            Text("Echtes Windows. Lokal auf deinem iPhone.")
                .foregroundStyle(.secondary)
            Text("Deine Installationsdatei wird in den App-Speicher kopiert.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var versionPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Windows-Version")
                .font(.headline)
            ForEach(WindowsVersion.allCases) { version in
                Button {
                    selectedVersion = version
                } label: {
                    HStack {
                        Image(systemName: selectedVersion == version ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(selectedVersion == version ? .cyan : .secondary)
                        Text(version.rawValue)
                        Spacer()
                        if selectedVersion == version {
                            Text("Ausgewählt")
                                .font(.caption)
                                .foregroundStyle(.cyan)
                        }
                    }
                    .padding()
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selectedVersion == version ? .isSelected : [])
            }
        }
    }

    private var installerPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Windows-Installationsdatei")
                .font(.headline)

            HStack(alignment: .top, spacing: 10) {
                Image(systemName: selectedISO == nil ? "doc" : "checkmark.seal.fill")
                    .foregroundStyle(selectedISO == nil ? .secondary : .green)
                VStack(alignment: .leading, spacing: 4) {
                    Text(selectedISO?.lastPathComponent ?? "Noch keine ISO gespeichert")
                        .font(.subheadline.weight(.medium))
                        .lineLimit(2)
                    if let selectedISO {
                        Text(fileSizeDescription(for: selectedISO))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Wähle deine eigene Windows-ISO aus.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))

            Button {
                showingISOImporter = true
            } label: {
                HStack {
                    if isImportingISO {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "folder")
                    }
                    Text(isImportingISO ? "ISO wird lokal kopiert …" : "Windows-ISO auswählen")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue, in: RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .disabled(isImportingISO)

            if let importError {
                Text(importError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    private var configurationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("VM-Konfiguration (vorläufig)")
                .font(.headline)
            infoRow("Arbeitsspeicher", "\(configuration.memoryMiB / 1024) GB")
            infoRow("Virtuelle Festplatte", "\(configuration.diskSizeGiB) GB")
            infoRow("Betriebsart", "Lokal / offline")
            Text("Diese Werte sind noch nicht mit QEMU verbunden und müssen auf dem iPhone getestet werden.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
        }
        .padding()
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }

    private var engineStatus: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Emulationskern noch nicht eingebunden", systemImage: "hammer")
                .font(.headline)
                .foregroundStyle(.orange)
            Text("Die ISO kann bereits lokal gespeichert werden. Der eigentliche QEMU/UTM-Kern, die virtuelle Festplatte sowie Bildschirm- und Tastatursteuerung fehlen noch. Deshalb ist der Windows-Start noch deaktiviert.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button {} label: {
                Text("Windows starten")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(true)
        }
        .padding()
        .background(.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
    }

    @MainActor
    private func importISO(from url: URL) async {
        isImportingISO = true
        importError = nil
        defer { isImportingISO = false }

        do {
            selectedISO = try await LocalISOStore.importISO(from: url)
        } catch {
            importError = error.localizedDescription
        }
    }

    private func fileSizeDescription(for url: URL) -> String {
        guard let values = try? url.resourceValues(forKeys: [.fileSizeKey]),
              let size = values.fileSize else {
            return "Lokal auf diesem iPhone gespeichert"
        }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return "Lokal gespeichert · \(formatter.string(fromByteCount: Int64(size)))"
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
        .font(.subheadline)
    }
}

private extension UTType {
    static let isoImage = UTType(filenameExtension: "iso") ?? .data
}

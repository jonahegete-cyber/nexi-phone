import SwiftUI
import UniformTypeIdentifiers

struct VMSetupView: View {
    @State private var selectedVersion: WindowsVersion = .windows11
    @State private var selectedISO: URL?
    @State private var showingISOImporter = false
    @StateObject private var engine = VMEngine()

    private var configuration: VMConfiguration {
        .recommended(for: selectedVersion)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("NEXWindows")
                            .font(.largeTitle.bold())
                        Text("Echtes Windows. Lokal auf deinem iPhone.")
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Windows-Version")
                            .font(.headline)
                        ForEach(WindowsVersion.allCases) { version in
                            Button {
                                selectedVersion = version
                            } label: {
                                HStack {
                                    Image(systemName: selectedVersion == version ? "largecircle.fill.circle" : "circle")
                                    Text(version.rawValue)
                                    Spacer()
                                    if selectedVersion == version {
                                        Text("Ausgewählt")
                                            .font(.caption)
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .padding()
                                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(selectedVersion == version ? .isSelected : [])
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Installationsdatei")
                            .font(.headline)
                        Text(selectedISO?.lastPathComponent ?? "Noch keine Windows-ISO ausgewählt")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        Button {
                            showingISOImporter = true
                        } label: {
                            Label("Eigene ISO auswählen", systemImage: "doc.badge.plus")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Geplante VM-Einstellungen")
                            .font(.headline)
                        infoRow("Arbeitsspeicher", "\(configuration.memoryMiB / 1024) GB")
                        infoRow("Virtuelle Festplatte", "\(configuration.diskSizeGiB) GB")
                        infoRow("Ausführung", "Lokal / offline")
                    }
                    .padding()
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))

                    Label("Die Emulations-Engine ist noch nicht integriert. Windows kann in diesem Entwicklungsstand noch nicht gestartet werden.", systemImage: "hammer")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))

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
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.10))
            .navigationBarHidden(true)
            .fileImporter(
                isPresented: $showingISOImporter,
                allowedContentTypes: [.isoImage, .data],
                allowsMultipleSelection: false
            ) { result in
                guard case let .success(urls) = result else { return }
                selectedISO = urls.first
            }
        }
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

import SwiftUI

struct SettingsView: View {
    @AppStorage("tripadvisor_api_key") private var apiKey = ""
    @AppStorage("search_radius") private var searchRadius = 5
    @Environment(\.dismiss) private var dismiss
    @State private var apiKeyInput = ""
    @State private var isKeyVisible = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("API Key")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            Group {
                                if isKeyVisible {
                                    TextField("Enter API key", text: $apiKeyInput)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.never)
                                } else {
                                    SecureField("Enter API key", text: $apiKeyInput)
                                }
                            }
                            .textContentType(.password)

                            Button {
                                isKeyVisible.toggle()
                            } label: {
                                Image(systemName: isKeyVisible ? "eye.slash" : "eye")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    if !apiKey.isEmpty {
                        Label("API key saved", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                    }
                } header: {
                    Text("TripAdvisor API")
                } footer: {
                    Text("Get your free API key from the TripAdvisor Developer Portal at tripadvisor.com/developers")
                }

                Section("Search Settings") {
                    Stepper("Radius: \(searchRadius) km", value: $searchRadius, in: 1...50)
                }

                Section("About") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    LabeledContent("Data Source", value: "TripAdvisor Content API")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        apiKey = apiKeyInput
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                apiKeyInput = apiKey
            }
        }
    }
}

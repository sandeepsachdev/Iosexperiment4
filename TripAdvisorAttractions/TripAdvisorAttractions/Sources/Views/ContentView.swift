import SwiftUI

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var viewModel = AttractionsViewModel()
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if !hasAPIKey {
                    APIKeyPromptView(showingSettings: $showingSettings)
                } else if locationManager.authorizationStatus == .denied ||
                          locationManager.authorizationStatus == .restricted {
                    LocationDeniedView()
                } else {
                    AttractionsListView(viewModel: viewModel, locationManager: locationManager)
                }
            }
            .navigationTitle("Nearby Attractions")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
        .onAppear {
            locationManager.requestLocation()
        }
    }

    private var hasAPIKey: Bool {
        !(UserDefaults.standard.string(forKey: "tripadvisor_api_key") ?? "").isEmpty
    }
}

struct APIKeyPromptView: View {
    @Binding var showingSettings: Bool

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "key.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            Text("TripAdvisor API Key Required")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            Text("To show nearby attractions, please add your TripAdvisor Content API key in Settings.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Open Settings") {
                showingSettings = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding()
    }
}

struct LocationDeniedView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "location.slash.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            Text("Location Access Required")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Please enable location access in Settings to find nearby attractions.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding()
    }
}

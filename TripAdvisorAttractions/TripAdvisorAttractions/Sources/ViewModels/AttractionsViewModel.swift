import Foundation
import CoreLocation
import Combine

@MainActor
class AttractionsViewModel: ObservableObject {
    @Published var attractions: [Attraction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedCategory: AttractionCategory = .attractions
    @Published var searchRadius: Int = 5

    enum AttractionCategory: String, CaseIterable {
        case attractions
        case restaurants
        case hotels
        case geos

        var displayName: String {
            switch self {
            case .attractions: return "Attractions"
            case .restaurants: return "Restaurants"
            case .hotels: return "Hotels"
            case .geos: return "Locations"
            }
        }

        var systemImage: String {
            switch self {
            case .attractions: return "star.fill"
            case .restaurants: return "fork.knife"
            case .hotels: return "bed.double.fill"
            case .geos: return "map.fill"
            }
        }
    }

    func loadAttractions(location: CLLocation) async {
        isLoading = true
        errorMessage = nil
        do {
            attractions = try await TripAdvisorService.shared.fetchNearbyAttractions(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                radius: searchRadius,
                category: selectedCategory.rawValue
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

@MainActor
class AttractionDetailViewModel: ObservableObject {
    @Published var detail: AttractionDetail?
    @Published var photos: [PhotoDetail] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadDetails(locationId: String) async {
        isLoading = true
        errorMessage = nil
        async let detailTask = TripAdvisorService.shared.fetchAttractionDetails(locationId: locationId)
        async let photosTask = TripAdvisorService.shared.fetchLocationPhotos(locationId: locationId)
        do {
            let (d, p) = try await (detailTask, photosTask)
            detail = d
            photos = p
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

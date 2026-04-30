import Foundation

enum TripAdvisorError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "TripAdvisor API key is missing. Please add your key in Settings."
        case .invalidURL:
            return "Invalid URL constructed."
        case .networkError(let e):
            return "Network error: \(e.localizedDescription)"
        case .decodingError(let e):
            return "Failed to decode response: \(e.localizedDescription)"
        case .apiError(let msg):
            return "API error: \(msg)"
        }
    }
}

actor TripAdvisorService {
    static let shared = TripAdvisorService()

    private let baseURL = "https://api.content.tripadvisor.com/api/v1"
    private var apiKey: String {
        UserDefaults.standard.string(forKey: "tripadvisor_api_key") ?? ""
    }

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        return URLSession(configuration: config)
    }()

    func fetchNearbyAttractions(
        latitude: Double,
        longitude: Double,
        radius: Int = 5,
        radiusUnit: String = "km",
        category: String = "attractions"
    ) async throws -> [Attraction] {
        guard !apiKey.isEmpty else { throw TripAdvisorError.missingAPIKey }

        var components = URLComponents(string: "\(baseURL)/location/nearby_search")!
        components.queryItems = [
            URLQueryItem(name: "latLong", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "radius", value: "\(radius)"),
            URLQueryItem(name: "radiusUnit", value: radiusUnit),
            URLQueryItem(name: "category", value: category),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "key", value: apiKey)
        ]

        guard let url = components.url else { throw TripAdvisorError.invalidURL }

        let (data, response) = try await session.data(from: url)
        try validateResponse(response)

        do {
            let decoded = try JSONDecoder().decode(AttractionResponse.self, from: data)
            return decoded.data
        } catch {
            throw TripAdvisorError.decodingError(error)
        }
    }

    func fetchAttractionDetails(locationId: String) async throws -> AttractionDetail {
        guard !apiKey.isEmpty else { throw TripAdvisorError.missingAPIKey }

        var components = URLComponents(string: "\(baseURL)/location/\(locationId)/details")!
        components.queryItems = [
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "currency", value: "USD"),
            URLQueryItem(name: "key", value: apiKey)
        ]

        guard let url = components.url else { throw TripAdvisorError.invalidURL }

        let (data, response) = try await session.data(from: url)
        try validateResponse(response)

        do {
            return try JSONDecoder().decode(AttractionDetail.self, from: data)
        } catch {
            throw TripAdvisorError.decodingError(error)
        }
    }

    func fetchLocationPhotos(locationId: String, limit: Int = 5) async throws -> [PhotoDetail] {
        guard !apiKey.isEmpty else { throw TripAdvisorError.missingAPIKey }

        var components = URLComponents(string: "\(baseURL)/location/\(locationId)/photos")!
        components.queryItems = [
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "key", value: apiKey)
        ]

        guard let url = components.url else { throw TripAdvisorError.invalidURL }

        let (data, response) = try await session.data(from: url)
        try validateResponse(response)

        do {
            let decoded = try JSONDecoder().decode(PhotoResponse.self, from: data)
            return decoded.data
        } catch {
            throw TripAdvisorError.decodingError(error)
        }
    }

    private func validateResponse(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        if !(200..<300).contains(http.statusCode) {
            throw TripAdvisorError.apiError("HTTP \(http.statusCode)")
        }
    }
}

struct PhotoResponse: Codable {
    let data: [PhotoDetail]
}

struct PhotoDetail: Codable, Identifiable {
    let id: Int
    let caption: String?
    let publishedDate: String?
    let images: PhotoImages?
    let album: String?
    let source: PhotoSource?
    let user: PhotoUser?

    enum CodingKeys: String, CodingKey {
        case id
        case caption
        case publishedDate = "published_date"
        case images
        case album
        case source
        case user
    }
}

struct PhotoSource: Codable {
    let name: String?
    let localized_name: String?
}

struct PhotoUser: Codable {
    let username: String?
}

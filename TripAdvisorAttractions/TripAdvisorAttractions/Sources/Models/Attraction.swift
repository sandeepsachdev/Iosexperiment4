import Foundation
import CoreLocation

struct AttractionResponse: Codable {
    let data: [Attraction]
}

struct Attraction: Codable, Identifiable {
    let locationId: String
    let name: String
    let distance: String?
    let rating: String?
    let numReviews: String?
    let locationString: String?
    let photo: AttractionPhoto?
    let category: AttractionCategory?
    let subcategory: [AttractionCategory]?
    let addressObj: AddressObject?

    var id: String { locationId }

    var ratingDouble: Double? {
        guard let r = rating else { return nil }
        return Double(r)
    }

    var reviewCount: Int? {
        guard let n = numReviews else { return nil }
        return Int(n)
    }

    enum CodingKeys: String, CodingKey {
        case locationId = "location_id"
        case name
        case distance
        case rating
        case numReviews = "num_reviews"
        case locationString = "location_string"
        case photo
        case category
        case subcategory
        case addressObj = "address_obj"
    }
}

struct AttractionPhoto: Codable {
    let images: PhotoImages?
}

struct PhotoImages: Codable {
    let thumbnail: PhotoSize?
    let small: PhotoSize?
    let medium: PhotoSize?
    let large: PhotoSize?
    let original: PhotoSize?
}

struct PhotoSize: Codable {
    let url: String?
    let width: String?
    let height: String?
}

struct AttractionCategory: Codable {
    let key: String?
    let name: String?
}

struct AddressObject: Codable {
    let street1: String?
    let street2: String?
    let city: String?
    let state: String?
    let country: String?
    let postalcode: String?

    enum CodingKeys: String, CodingKey {
        case street1 = "street1"
        case street2 = "street2"
        case city
        case state
        case country
        case postalcode
    }

    var formattedAddress: String {
        [street1, city, state, country]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
}

struct AttractionDetail: Codable {
    let locationId: String
    let name: String
    let description: String?
    let webUrl: String?
    let addressObj: AddressObject?
    let latitude: String?
    let longitude: String?
    let timezone: String?
    let phone: String?
    let website: String?
    let email: String?
    let rating: String?
    let numReviews: String?
    let rankingData: RankingData?
    let photo: AttractionPhoto?
    let category: AttractionCategory?
    let subcategory: [AttractionCategory]?
    let tripTypes: [TripType]?
    let hours: AttractionHours?

    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude.flatMap(Double.init),
              let lng = longitude.flatMap(Double.init) else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }

    var ratingDouble: Double? {
        guard let r = rating else { return nil }
        return Double(r)
    }

    enum CodingKeys: String, CodingKey {
        case locationId = "location_id"
        case name
        case description
        case webUrl = "web_url"
        case addressObj = "address_obj"
        case latitude
        case longitude
        case timezone
        case phone
        case website
        case email
        case rating
        case numReviews = "num_reviews"
        case rankingData = "ranking_data"
        case photo
        case category
        case subcategory
        case tripTypes = "trip_types"
        case hours
    }
}

struct RankingData: Codable {
    let geoLocationId: String?
    let rankingString: String?
    let geoLocationName: String?
    let rankingOutOf: String?
    let ranking: String?

    enum CodingKeys: String, CodingKey {
        case geoLocationId = "geo_location_id"
        case rankingString = "ranking_string"
        case geoLocationName = "geo_location_name"
        case rankingOutOf = "ranking_out_of"
        case ranking
    }
}

struct TripType: Codable {
    let name: String?
    let value: String?
}

struct AttractionHours: Codable {
    let weekRanges: [[HourRange]]?
    let timezone: String?

    enum CodingKeys: String, CodingKey {
        case weekRanges = "week_ranges"
        case timezone
    }
}

struct HourRange: Codable {
    let open: String?
    let close: String?
}

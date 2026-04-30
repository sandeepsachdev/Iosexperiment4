# TripAdvisor Attractions

An iOS app that uses the TripAdvisor Content API to discover and explore nearby attractions, restaurants, hotels, and points of interest.

## Features

- **Nearby Search** — Finds attractions within a configurable radius of your current location
- **Categories** — Switch between Attractions, Restaurants, Hotels, and Locations
- **Detail View** — Full details including description, photos, map, contact info, hours, and ranking
- **Photo Carousel** — Browse multiple photos from TripAdvisor
- **Maps Integration** — View location on map and get directions via Apple Maps
- **Contact Links** — Tap to call, visit website, open TripAdvisor page, or send email
- **Settings** — Securely store your API key and configure search radius

## Requirements

- iOS 17.0+
- Xcode 15.0+
- TripAdvisor Content API key (free tier available)

## Setup

1. Open `TripAdvisorAttractions/TripAdvisorAttractions.xcodeproj` in Xcode
2. Build and run on a device or simulator
3. On first launch, tap the gear icon and enter your TripAdvisor Content API key
4. Allow location access when prompted

### Getting an API Key

Sign up at the [TripAdvisor Developer Portal](https://tripadvisor.com/developers) and create a new application to get your Content API key.

## Architecture

```
TripAdvisorAttractions/
├── Sources/
│   ├── Models/
│   │   └── Attraction.swift          # Codable models for API responses
│   ├── Services/
│   │   ├── TripAdvisorService.swift  # API client (async/await)
│   │   └── LocationManager.swift    # CoreLocation wrapper
│   ├── ViewModels/
│   │   └── AttractionsViewModel.swift
│   └── Views/
│       ├── ContentView.swift         # Root navigation + auth state
│       ├── AttractionsListView.swift # List with category filter chips
│       ├── AttractionDetailView.swift# Detail + photos + map + contact
│       └── SettingsView.swift        # API key + radius settings
```

Built with SwiftUI, CoreLocation, MapKit, and Swift Concurrency (async/await).

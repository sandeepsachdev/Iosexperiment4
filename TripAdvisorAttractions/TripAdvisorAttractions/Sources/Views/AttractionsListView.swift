import SwiftUI
import CoreLocation

struct AttractionsListView: View {
    @ObservedObject var viewModel: AttractionsViewModel
    @ObservedObject var locationManager: LocationManager
    @State private var hasLoaded = false

    var body: some View {
        VStack(spacing: 0) {
            categoryPicker

            if viewModel.isLoading {
                loadingView
            } else if let error = viewModel.errorMessage {
                ErrorView(message: error) {
                    reload()
                }
            } else if viewModel.attractions.isEmpty && hasLoaded {
                emptyView
            } else {
                attractionsList
            }
        }
        .onChange(of: locationManager.location) { _, location in
            guard let location, !hasLoaded else { return }
            hasLoaded = true
            Task { await viewModel.loadAttractions(location: location) }
        }
        .onChange(of: viewModel.selectedCategory) { _, _ in
            reload()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                if let loc = locationManager.location {
                    Button {
                        Task { await viewModel.loadAttractions(location: loc) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(AttractionsViewModel.AttractionCategory.allCases, id: \.self) { cat in
                    CategoryChip(
                        category: cat,
                        isSelected: viewModel.selectedCategory == cat
                    ) {
                        viewModel.selectedCategory = cat
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
    }

    private var attractionsList: some View {
        List {
            if let userLocation = locationManager.location {
                Section {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundStyle(.blue)
                        Text("Showing results within \(viewModel.searchRadius) km")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                ForEach(viewModel.attractions) { attraction in
                    NavigationLink(destination: AttractionDetailView(attraction: attraction)) {
                        AttractionRowView(attraction: attraction)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Finding nearby attractions...")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "mappin.slash")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            Text("No attractions found nearby")
                .font(.headline)
            Text("Try increasing the search radius in Settings.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func reload() {
        guard let location = locationManager.location else {
            locationManager.requestLocation()
            return
        }
        Task { await viewModel.loadAttractions(location: location) }
    }
}

struct CategoryChip: View {
    let category: AttractionsViewModel.AttractionCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(category.displayName, systemImage: category.systemImage)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.orange : Color(.systemBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(isSelected ? Color.clear : Color(.systemGray4))
                )
        }
    }
}

struct AttractionRowView: View {
    let attraction: Attraction

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: thumbnailURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().aspectRatio(contentMode: .fill)
                case .failure:
                    placeholderImage
                default:
                    ProgressView()
                }
            }
            .frame(width: 70, height: 70)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                Text(attraction.name)
                    .font(.headline)
                    .lineLimit(2)

                if let category = attraction.category?.name {
                    Text(category)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }

                if let rating = attraction.ratingDouble {
                    StarRatingView(rating: rating, reviewCount: attraction.reviewCount)
                }

                if let locationString = attraction.locationString {
                    Text(locationString)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                if let distance = attraction.distance {
                    Text("\(distance) away")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private var thumbnailURL: URL? {
        guard let urlString = attraction.photo?.images?.thumbnail?.url else { return nil }
        return URL(string: urlString)
    }

    private var placeholderImage: some View {
        Image(systemName: "photo")
            .foregroundStyle(.secondary)
            .frame(width: 70, height: 70)
            .background(Color(.systemGray6))
    }
}

struct StarRatingView: View {
    let rating: Double
    let reviewCount: Int?

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: starImageName(for: i))
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            if let count = reviewCount {
                Text("(\(count))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func starImageName(for index: Int) -> String {
        let threshold = Double(index)
        if rating >= threshold { return "star.fill" }
        if rating >= threshold - 0.5 { return "star.leadinghalf.filled" }
        return "star"
    }
}

struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundStyle(.orange)
            Text("Something went wrong")
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Try Again", action: retry)
                .buttonStyle(.borderedProminent)
                .tint(.orange)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

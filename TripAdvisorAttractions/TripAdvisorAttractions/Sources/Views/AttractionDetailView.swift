import SwiftUI
import MapKit

struct AttractionDetailView: View {
    let attraction: Attraction
    @StateObject private var viewModel = AttractionDetailViewModel()
    @State private var selectedPhotoIndex = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photoCarousel

                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    Divider()

                    if viewModel.isLoading {
                        ProgressView("Loading details...")
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else if let detail = viewModel.detail {
                        detailContent(detail)
                    } else if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundStyle(.secondary)
                            .padding()
                    }
                }
                .padding()
            }
        }
        .navigationTitle(attraction.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDetails(locationId: attraction.locationId)
        }
    }

    private var photoCarousel: some View {
        Group {
            if viewModel.photos.isEmpty {
                placeholderHeader
            } else {
                TabView(selection: $selectedPhotoIndex) {
                    ForEach(Array(viewModel.photos.enumerated()), id: \.offset) { index, photo in
                        AsyncImage(url: URL(string: photo.images?.large?.url ?? "")) { phase in
                            switch phase {
                            case .success(let img):
                                img.resizable().aspectRatio(contentMode: .fill)
                            default:
                                Color(.systemGray5)
                            }
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page)
                .frame(height: 250)
                .clipped()
            }
        }
    }

    private var placeholderHeader: some View {
        AsyncImage(url: attraction.photo?.images?.large.flatMap { URL(string: $0.url ?? "") }) { phase in
            switch phase {
            case .success(let img):
                img.resizable().aspectRatio(contentMode: .fill)
            default:
                Color(.systemGray5)
                    .overlay(Image(systemName: "photo").font(.system(size: 40)).foregroundStyle(.secondary))
            }
        }
        .frame(height: 250)
        .clipped()
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(attraction.name)
                .font(.title2)
                .fontWeight(.bold)

            if let category = attraction.category?.name {
                Text(category.capitalized)
                    .font(.subheadline)
                    .foregroundStyle(.orange)
            }

            if let rating = attraction.ratingDouble {
                StarRatingView(rating: rating, reviewCount: attraction.reviewCount)
            }

            if let address = attraction.addressObj?.formattedAddress, !address.isEmpty {
                Label(address, systemImage: "mappin.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func detailContent(_ detail: AttractionDetail) -> some View {
        if let description = detail.description, !description.isEmpty {
            descriptionSection(description)
            Divider()
        }

        if let ranking = detail.rankingData?.rankingString {
            rankingSection(ranking)
            Divider()
        }

        if let coord = detail.coordinate {
            mapSection(coord, name: detail.name)
            Divider()
        }

        contactSection(detail)

        if let hours = detail.hours {
            Divider()
            hoursSection(hours)
        }
    }

    private func descriptionSection(_ description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("About")
                .font(.headline)
            Text(description)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private func rankingSection(_ ranking: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ranking")
                .font(.headline)
            Label(ranking, systemImage: "trophy.fill")
                .foregroundStyle(.orange)
        }
    }

    private func mapSection(_ coordinate: CLLocationCoordinate2D, name: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Location")
                .font(.headline)

            Map(position: .constant(.region(MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )))) {
                Marker(name, coordinate: coordinate)
                    .tint(.orange)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                openInMaps(coordinate: coordinate, name: name)
            } label: {
                Label("Open in Maps", systemImage: "map.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.blue)
        }
    }

    private func contactSection(_ detail: AttractionDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contact & Links")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                if let phone = detail.phone, !phone.isEmpty {
                    contactRow(icon: "phone.fill", text: phone, color: .green) {
                        if let url = URL(string: "tel:\(phone.filter { $0.isNumber || $0 == "+" })") {
                            UIApplication.shared.open(url)
                        }
                    }
                }

                if let website = detail.website, !website.isEmpty, let url = URL(string: website) {
                    contactRow(icon: "globe", text: "Visit Website", color: .blue) {
                        UIApplication.shared.open(url)
                    }
                }

                if let webUrl = detail.webUrl, !webUrl.isEmpty, let url = URL(string: webUrl) {
                    contactRow(icon: "t.circle.fill", text: "View on TripAdvisor", color: .orange) {
                        UIApplication.shared.open(url)
                    }
                }

                if let email = detail.email, !email.isEmpty {
                    contactRow(icon: "envelope.fill", text: email, color: .purple) {
                        if let url = URL(string: "mailto:\(email)") {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }
        }
    }

    private func contactRow(icon: String, text: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 24)
                Text(text)
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func hoursSection(_ hours: AttractionHours) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hours")
                .font(.headline)

            let days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

            if let weekRanges = hours.weekRanges {
                ForEach(Array(zip(days, weekRanges)), id: \.0) { day, ranges in
                    HStack {
                        Text(day)
                            .font(.subheadline)
                            .frame(width: 100, alignment: .leading)
                        if ranges.isEmpty {
                            Text("Closed")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            VStack(alignment: .leading) {
                                ForEach(ranges.indices, id: \.self) { i in
                                    Text("\(ranges[i].open ?? "") – \(ranges[i].close ?? "")")
                                        .font(.subheadline)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func openInMaps(coordinate: CLLocationCoordinate2D, name: String) {
        let placemark = MKPlacemark(coordinate: coordinate)
        let item = MKMapItem(placemark: placemark)
        item.name = name
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}

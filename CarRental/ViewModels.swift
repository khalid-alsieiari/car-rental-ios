import Foundation
import SwiftUI

@MainActor
final class RentalViewModel: ObservableObject {
    @Published var cars: [Car] = []
    @Published var bookings: [Booking] = []
    @Published var searchText = ""
    @Published var selectedCategory: Car.Category? = nil
    @Published var onlyAvailable = false
    @Published var errorMessage: String? = nil
    @Published var isLoading = false

    private let service: RentalServiceProtocol

    init(service: RentalServiceProtocol) {
        self.service = service
    }

    var filteredCars: [Car] {
        cars.filter { car in
            (searchText.isEmpty || car.name.localizedCaseInsensitiveContains(searchText)
                || car.brand.localizedCaseInsensitiveContains(searchText))
            && (selectedCategory == nil || car.category == selectedCategory)
            && (!onlyAvailable || car.isAvailable)
        }
        .sorted { $0.pricePerDay < $1.pricePerDay }
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            cars = try await service.fetchCars()
            bookings = try await service.fetchBookings()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func book(car: Car, customer: Customer, pickup: Date, returnDate: Date) async -> Bool {
        do {
            let booking = try BookingService.makeBooking(
                car: car, customer: customer, pickup: pickup,
                returnDate: returnDate, existingBookings: bookings)
            try await service.saveBooking(booking)
            await load()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func cancel(booking: Booking) async {
        do {
            try await service.cancelBooking(id: booking.id)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

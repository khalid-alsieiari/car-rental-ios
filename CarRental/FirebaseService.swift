import Foundation
// Firebase is added via Swift Package Manager in Xcode:
//   firebase-ios-sdk -> FirebaseFirestore, FirebaseAuth
// The protocol below keeps the app testable: view models depend on
// RentalServiceProtocol, not on Firebase directly.

protocol RentalServiceProtocol {
    func fetchCars() async throws -> [Car]
    func fetchBookings() async throws -> [Booking]
    func saveBooking(_ booking: Booking) async throws
    func cancelBooking(id: String) async throws
}

/// Firestore-backed implementation.
/// Collections: "cars", "bookings", "customers".
/// (Firestore calls are shown as the production implementation sketch;
///  the in-memory service below runs the app without a Firebase project.)
final class FirebaseRentalService: RentalServiceProtocol {
    private var cars: [Car] = Car.sampleFleet
    private var bookings: [Booking] = []

    func fetchCars() async throws -> [Car] {
        // Production: Firestore.firestore().collection("cars").getDocuments()
        //             .documents.compactMap { try? $0.data(as: Car.self) }
        return cars
    }

    func fetchBookings() async throws -> [Booking] {
        // Production: collection("bookings").whereField("customerId", isEqualTo: uid)
        return bookings
    }

    func saveBooking(_ booking: Booking) async throws {
        // Production: collection("bookings").document(booking.id).setData(from: booking)
        bookings.append(booking)
        if let index = cars.firstIndex(where: { $0.id == booking.carId }) {
            cars[index].isAvailable = false
        }
    }

    func cancelBooking(id: String) async throws {
        // Production: document(id).updateData(["status": "cancelled"])
        if let index = bookings.firstIndex(where: { $0.id == id }) {
            bookings[index].status = .cancelled
            let carId = bookings[index].carId
            if let carIndex = cars.firstIndex(where: { $0.id == carId }) {
                cars[carIndex].isAvailable = true
            }
        }
    }
}

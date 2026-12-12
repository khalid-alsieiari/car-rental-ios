import Foundation

/// A rental car. Prices are in AED per day.
struct Car: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var brand: String
    var category: Category
    var pricePerDay: Double
    var seats: Int
    var transmission: Transmission
    var fuel: Fuel
    var imageName: String
    var isAvailable: Bool

    enum Category: String, Codable, CaseIterable {
        case economy, sedan, suv, luxury, sports
    }
    enum Transmission: String, Codable { case automatic, manual }
    enum Fuel: String, Codable { case petrol, diesel, electric, hybrid }

    var formattedPrice: String { "AED \(Int(pricePerDay))/day" }
}

/// A booking made by a customer.
struct Booking: Identifiable, Codable, Equatable {
    var id: String
    var carId: String
    var carName: String
    var customerName: String
    var customerPhone: String
    var pickupDate: Date
    var returnDate: Date
    var status: Status
    var totalPrice: Double

    enum Status: String, Codable { case confirmed, active, completed, cancelled }

    var rentalDays: Int {
        max(1, Calendar.current.dateComponents([.day], from: pickupDate, to: returnDate).day ?? 1)
    }
}

/// Customer profile stored in Firebase.
struct Customer: Identifiable, Codable {
    var id: String
    var fullName: String
    var email: String
    var phone: String
    var drivingLicenceNumber: String
}

extension Car {
    static let sampleFleet: [Car] = [
        Car(id: "car1", name: "Toyota Corolla", brand: "Toyota", category: .sedan,
            pricePerDay: 120, seats: 5, transmission: .automatic, fuel: .petrol,
            imageName: "corolla", isAvailable: true),
        Car(id: "car2", name: "Nissan Patrol", brand: "Nissan", category: .suv,
            pricePerDay: 350, seats: 7, transmission: .automatic, fuel: .petrol,
            imageName: "patrol", isAvailable: true),
        Car(id: "car3", name: "Tesla Model 3", brand: "Tesla", category: .luxury,
            pricePerDay: 300, seats: 5, transmission: .automatic, fuel: .electric,
            imageName: "model3", isAvailable: false),
        Car(id: "car4", name: "Hyundai Accent", brand: "Hyundai", category: .economy,
            pricePerDay: 90, seats: 5, transmission: .automatic, fuel: .petrol,
            imageName: "accent", isAvailable: true),
        Car(id: "car5", name: "Range Rover Evoque", brand: "Land Rover", category: .luxury,
            pricePerDay: 550, seats: 5, transmission: .automatic, fuel: .petrol,
            imageName: "evoque", isAvailable: true),
        Car(id: "car6", name: "Toyota Land Cruiser", brand: "Toyota", category: .suv,
            pricePerDay: 450, seats: 7, transmission: .automatic, fuel: .diesel,
            imageName: "landcruiser", isAvailable: true),
    ]
}

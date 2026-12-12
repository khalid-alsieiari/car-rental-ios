import Foundation

/// Pure booking business logic (unit-testable, no Firebase dependency).
enum BookingError: Error, LocalizedError {
    case carUnavailable
    case invalidDates
    case licenceRequired

    var errorDescription: String? {
        switch self {
        case .carUnavailable: return "This car is not available for the selected dates."
        case .invalidDates: return "Return date must be after pickup date."
        case .licenceRequired: return "A valid UAE driving licence is required."
        }
    }
}

struct BookingService {
    static let vatRate = 0.05          // UAE VAT
    static let depositRate = 0.20      // refundable deposit

    static func rentalDays(pickup: Date, returnDate: Date) -> Int {
        max(1, Calendar.current.dateComponents([.day], from: pickup, to: returnDate).day ?? 1)
    }

    static func quote(car: Car, pickup: Date, returnDate: Date) -> (days: Int, subtotal: Double, vat: Double, deposit: Double, total: Double) {
        let days = rentalDays(pickup: pickup, returnDate: returnDate)
        let subtotal = car.pricePerDay * Double(days)
        let vat = subtotal * vatRate
        let deposit = subtotal * depositRate
        return (days, subtotal, vat, deposit, subtotal + vat)
    }

    static func validate(car: Car, pickup: Date, returnDate: Date,
                         existingBookings: [Booking], licenceNumber: String) throws {
        guard !licenceNumber.isEmpty else { throw BookingError.licenceRequired }
        guard returnDate > pickup else { throw BookingError.invalidDates }
        guard car.isAvailable else { throw BookingError.carUnavailable }
        let clash = existingBookings.contains { booking in
            booking.carId == car.id
                && booking.status != .cancelled
                && pickup < booking.returnDate
                && returnDate > booking.pickupDate
        }
        if clash { throw BookingError.carUnavailable }
    }

    static func makeBooking(car: Car, customer: Customer, pickup: Date,
                            returnDate: Date, existingBookings: [Booking]) throws -> Booking {
        try validate(car: car, pickup: pickup, returnDate: returnDate,
                     existingBookings: existingBookings,
                     licenceNumber: customer.drivingLicenceNumber)
        let quote = quote(car: car, pickup: pickup, returnDate: returnDate)
        return Booking(id: UUID().uuidString, carId: car.id, carName: car.name,
                       customerName: customer.fullName, customerPhone: customer.phone,
                       pickupDate: pickup, returnDate: returnDate,
                       status: .confirmed, totalPrice: quote.total)
    }
}

# Car Rental iOS Application

Native iOS app to browse and reserve vehicles, built with **Swift, Xcode and SwiftUI** with a **Firebase** backend, by Khalid Faraj Alsieiari (Application Development, Higher Colleges of Technology, Abu Dhabi).

## Features
- Fleet browsing with search, category filter and availability toggle
- Car details: seats, transmission, fuel, daily price in AED
- Booking flow with pickup/return dates, price quote including 5% UAE VAT and refundable deposit
- Validation: UAE driving licence required, date checks, double-booking prevention
- My Bookings list with cancellation
- MVVM architecture with a service protocol, so Firebase can be swapped for a mock in tests

## Project structure
```
CarRentalApp.swift          app entry point
CarRental/Models.swift      Car, Booking, Customer + sample fleet
CarRental/BookingService.swift  pricing, VAT, deposit, validation (pure logic)
CarRental/FirebaseService.swift Firestore service layer (cars/bookings/customers)
CarRental/ViewModels.swift  RentalViewModel (MVVM)
CarRental/Views.swift       CarListView, CarDetailView, MyBookingsView (SwiftUI)
```

## Setup in Xcode
1. Create an iOS App project (SwiftUI lifecycle) and add these files.
2. Add Firebase via Swift Package Manager (`firebase-ios-sdk`: FirebaseFirestore, FirebaseAuth) and your `GoogleService-Info.plist`.
3. Firestore collections: `cars`, `bookings`, `customers`.

## Tech
Swift, SwiftUI, Xcode, Firebase (Firestore/Auth), MVVM, async/await

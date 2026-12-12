import SwiftUI

/// Car Rental iOS App
/// Swift / Xcode / SwiftUI with a Firebase backend.
/// Khalid Faraj Alsieiari - Application Development, Higher Colleges of Technology, Abu Dhabi.
@main
struct CarRentalApp: App {
    @StateObject private var viewModel = RentalViewModel(service: FirebaseRentalService())

    var body: some Scene {
        WindowGroup {
            CarListView()
                .environmentObject(viewModel)
        }
    }
}

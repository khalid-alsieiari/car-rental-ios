import SwiftUI
// Car Rental iOS App - Swift, Xcode, Firebase backend
struct Car: Identifiable { let id = UUID(); let name: String; let pricePerDay: Double; var available: Bool }
class RentalViewModel: ObservableObject {
    @Published var cars = [Car(name: "Toyota Corolla", pricePerDay: 120, available: true),
                           Car(name: "Nissan Patrol", pricePerDay: 350, available: true),
                           Car(name: "Tesla Model 3", pricePerDay: 300, available: false)]
    func book(_ car: Car, days: Int) -> Double? {
        guard car.available, days > 0 else { return nil }
        // Booking saved to Firebase in the full app
        return car.pricePerDay * Double(days)
    }
}
struct ContentView: View {
    @StateObject var vm = RentalViewModel()
    var body: some View {
        NavigationView { List(vm.cars) { car in
            HStack { Text(car.name); Spacer(); Text("AED \(Int(car.pricePerDay))/day")
                .foregroundColor(car.available ? .green : .red) }
        }.navigationTitle("Car Rental") }
    }
}

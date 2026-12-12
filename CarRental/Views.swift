import SwiftUI

struct CarListView: View {
    @EnvironmentObject var viewModel: RentalViewModel

    var body: some View {
        NavigationStack {
            List(viewModel.filteredCars) { car in
                NavigationLink(destination: CarDetailView(car: car)) {
                    CarRowView(car: car)
                }
            }
            .navigationTitle("Car Rental")
            .searchable(text: $viewModel.searchText, prompt: "Search cars")
            .toolbar {
                Menu("Category") {
                    Button("All") { viewModel.selectedCategory = nil }
                    ForEach(Car.Category.allCases, id: \.self) { category in
                        Button(category.rawValue.capitalized) {
                            viewModel.selectedCategory = category
                        }
                    }
                }
                Toggle("Available only", isOn: $viewModel.onlyAvailable)
            }
            .task { await viewModel.load() }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}

struct CarRowView: View {
    let car: Car
    var body: some View {
        HStack {
            Image(systemName: "car.fill")
                .font(.title2)
                .foregroundColor(car.isAvailable ? .blue : .gray)
            VStack(alignment: .leading) {
                Text(car.name).font(.headline)
                Text("\(car.category.rawValue.capitalized) - \(car.seats) seats - \(car.fuel.rawValue)")
                    .font(.subheadline).foregroundColor(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(car.formattedPrice).font(.headline)
                Text(car.isAvailable ? "Available" : "Booked")
                    .font(.caption)
                    .foregroundColor(car.isAvailable ? .green : .red)
            }
        }
    }
}

struct CarDetailView: View {
    let car: Car
    @EnvironmentObject var viewModel: RentalViewModel
    @State private var pickup = Date()
    @State private var returnDate = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
    @State private var name = ""
    @State private var phone = ""
    @State private var licence = ""
    @State private var booked = false

    private var quote: (days: Int, subtotal: Double, vat: Double, deposit: Double, total: Double) {
        BookingService.quote(car: car, pickup: pickup, returnDate: returnDate)
    }

    var body: some View {
        Form {
            Section("Car") {
                LabeledContent("Model", value: car.name)
                LabeledContent("Price", value: car.formattedPrice)
                LabeledContent("Seats", value: "\(car.seats)")
                LabeledContent("Transmission", value: car.transmission.rawValue.capitalized)
            }
            Section("Rental period") {
                DatePicker("Pickup", selection: $pickup, displayedComponents: .date)
                DatePicker("Return", selection: $returnDate, displayedComponents: .date)
                LabeledContent("Days", value: "\(quote.days)")
                LabeledContent("Subtotal", value: "AED \(quote.subtotal, specifier: "%.2f")")
                LabeledContent("VAT (5%)", value: "AED \(quote.vat, specifier: "%.2f")")
                LabeledContent("Refundable deposit", value: "AED \(quote.deposit, specifier: "%.2f")")
                LabeledContent("Total", value: "AED \(quote.total, specifier: "%.2f")")
                    .font(.headline)
            }
            Section("Your details") {
                TextField("Full name", text: $name)
                TextField("Phone", text: $phone).keyboardType(.phonePad)
                TextField("UAE driving licence number", text: $licence)
            }
            Button(booked ? "Booked" : "Confirm booking") {
                Task {
                    let customer = Customer(id: UUID().uuidString, fullName: name,
                                            email: "", phone: phone,
                                            drivingLicenceNumber: licence)
                    booked = await viewModel.book(car: car, customer: customer,
                                                  pickup: pickup, returnDate: returnDate)
                }
            }
            .disabled(!car.isAvailable || booked || name.isEmpty || licence.isEmpty)
        }
        .navigationTitle(car.name)
    }
}

struct MyBookingsView: View {
    @EnvironmentObject var viewModel: RentalViewModel
    var body: some View {
        List(viewModel.bookings) { booking in
            VStack(alignment: .leading) {
                Text(booking.carName).font(.headline)
                Text("\(booking.pickupDate, style: .date) to \(booking.returnDate, style: .date)")
                    .font(.subheadline)
                Text("AED \(booking.totalPrice, specifier: "%.2f") - \(booking.status.rawValue.capitalized)")
                    .font(.subheadline).foregroundColor(.secondary)
            }
            .swipeActions {
                if booking.status == .confirmed {
                    Button("Cancel", role: .destructive) {
                        Task { await viewModel.cancel(booking: booking) }
                    }
                }
            }
        }
        .navigationTitle("My Bookings")
        .task { await viewModel.load() }
    }
}

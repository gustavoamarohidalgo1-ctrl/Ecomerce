//
//  CartView.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject private var cart: CartStore

    var body: some View {
        Group {
            if cart.items.isEmpty {
                EmptyCartView()
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(cart.items) { item in
                            CartItemRow(item: item)
                        }

                        CartSummaryView()
                    }
                    .padding()
                }
                .background(Color(uiColor: .systemGroupedBackground))
            }
        }
        .navigationTitle("Carrito")
        .toolbar {
            if !cart.items.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Limpiar", role: .destructive) {
                        cart.clear()
                    }
                }
            }
        }
    }
}

struct CartItemRow: View {
    @EnvironmentObject private var cart: CartStore

    let item: CartItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ProductArtView(product: item.product)
                .frame(width: 82, height: 82)

            VStack(alignment: .leading, spacing: 7) {
                Text(item.product.brand)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(item.product.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)

                if !item.variantSummary.isEmpty {
                    Text(item.variantSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Text(item.product.price.priceText)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(ShopTheme.tint)

                    HStack(spacing: 12) {
                        QuantityButton(systemName: "minus") {
                            cart.decrement(item)
                        }

                        Text("\(item.quantity)")
                            .font(.headline.monospacedDigit())
                            .frame(width: 30)

                        QuantityButton(systemName: "plus") {
                            cart.increment(item)
                        }
                    }
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 12) {
                Button(role: .destructive) {
                    cart.remove(item)
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Eliminar")

                Spacer()

                Text(item.subtotal.priceText)
                    .font(.subheadline.weight(.bold))
            }
        }
        .padding(12)
        .shopCard()
    }
}

struct CartSummaryView: View {
    @EnvironmentObject private var cart: CartStore

    var body: some View {
        VStack(spacing: 14) {
            SummaryLine(title: "Subtotal", value: cart.subtotal.priceText)
            SummaryLine(title: "Envio estimado", value: cart.deliveryFee == 0 ? "Gratis" : cart.deliveryFee.priceText)

            Divider()

            SummaryLine(title: "Total estimado", value: cart.total.priceText, isTotal: true)

            NavigationLink {
                CheckoutView()
            } label: {
                Label("Continuar compra", systemImage: "creditcard")
            }
            .buttonStyle(PrimaryShopButtonStyle())
            .padding(.top, 4)
        }
        .padding(14)
        .shopCard()
    }
}

struct SummaryLine: View {
    let title: String
    let value: String
    var isTotal = false

    var body: some View {
        HStack {
            Text(title)
                .font(isTotal ? .headline : .subheadline)
                .foregroundStyle(isTotal ? .primary : .secondary)

            Spacer()

            Text(value)
                .font(isTotal ? .title3.weight(.bold) : .subheadline.weight(.semibold))
        }
    }
}

struct EmptyCartView: View {
    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "cart")
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(ShopTheme.tint)

            Text("Tu carrito esta vacio")
                .font(.title3.weight(.bold))

            Text("Agrega productos desde la tienda para preparar tu primer pedido.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

struct CheckoutView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var cart: CartStore
    @EnvironmentObject private var addressBook: AddressBookStore

    @State private var fullName = "Gustavo"
    @State private var phone = ""
    @State private var address = ""
    @State private var note = ""
    @State private var selectedCity = ShippingData.defaultDestination.city
    @State private var selectedDistrict = ShippingData.defaultDestination.district
    @State private var selectedDeliveryWindowID = ShippingData.defaultDeliveryWindow.id
    @State private var selectedSavedAddressID = ""
    @State private var saveFrequentAddress = true
    @State private var paymentMethod = "Tarjeta"
    @State private var attemptedSubmit = false
    @State private var showConfirmation = false
    @State private var createdOrder: Order?

    private let paymentMethods = ["Tarjeta", "Yape", "Contraentrega"]

    private var trimmedName: String {
        fullName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedAddress: String {
        address.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var phoneDigits: String {
        String(phone.filter { $0.isNumber })
    }

    private var nameError: String? {
        trimmedName.count >= 3 ? nil : "Ingresa un nombre completo valido."
    }

    private var phoneError: String? {
        phoneDigits.count == 9 ? nil : "Ingresa un telefono de 9 digitos."
    }

    private var addressError: String? {
        trimmedAddress.count >= 8 ? nil : "Ingresa una direccion mas especifica."
    }

    private var districtOptions: [String] {
        ShippingData.districts(for: selectedCity)
    }

    private var selectedDestination: DeliveryDestination {
        ShippingData.destination(city: selectedCity, district: selectedDistrict)
            ?? ShippingData.defaultDestination
    }

    private var selectedDeliveryWindow: DeliveryWindow {
        ShippingData.deliveryWindows.first { $0.id == selectedDeliveryWindowID }
            ?? ShippingData.defaultDeliveryWindow
    }

    private var deliveryFee: Double {
        selectedDestination.fee(for: cart.subtotal)
    }

    private var checkoutTotal: Double {
        cart.subtotal + deliveryFee
    }

    private var canSubmit: Bool {
        !cart.items.isEmpty
            && nameError == nil
            && phoneError == nil
            && addressError == nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                savedAddressSection
                checkoutContactSection
                checkoutAddressSection
                checkoutLocationSection
                checkoutScheduleSection
                checkoutPaymentSection
                checkoutSummarySection
            }
            .padding()
            .padding(.bottom, 82)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                submitOrder()
            } label: {
                Label(canSubmit ? "Confirmar pedido" : "Revisar datos", systemImage: "checkmark.circle")
            }
            .buttonStyle(PrimaryShopButtonStyle())
            .disabled(cart.items.isEmpty)
            .opacity(cart.items.isEmpty ? 0.55 : 1)
            .padding()
            .background(.bar)
        }
        .onChange(of: selectedCity) { _, _ in
            syncDistrictWithSelectedCity()
        }
        .onChange(of: selectedSavedAddressID) { _, newValue in
            applySavedAddress(withID: newValue)
        }
        .alert("Pedido creado", isPresented: $showConfirmation) {
            Button("Listo") {
                dismiss()
            }
        } message: {
            if let createdOrder {
                Text("Tu numero de pedido es \(createdOrder.number).")
            }
        }
    }

    private var savedAddressSection: some View {
        Group {
            if !addressBook.addresses.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Direcciones frecuentes")
                        .font(.headline)

                    Picker("Usar direccion guardada", selection: $selectedSavedAddressID) {
                        Text("Nueva direccion").tag("")

                        ForEach(addressBook.addresses) { savedAddress in
                            Text(savedAddress.displayName)
                                .tag(savedAddress.id.uuidString)
                        }
                    }
                    .pickerStyle(.menu)
                }
                .padding(14)
                .shopCard()
            }
        }
    }

    private var checkoutContactSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contacto")
                .font(.headline)

            TextField("Nombre completo", text: $fullName)
                .textContentType(.name)
                .textFieldStyle(.roundedBorder)

            if attemptedSubmit, let nameError {
                ValidationMessage(text: nameError)
            }

            TextField("Telefono", text: $phone)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
                .textFieldStyle(.roundedBorder)

            if attemptedSubmit, let phoneError {
                ValidationMessage(text: phoneError)
            }
        }
        .padding(14)
        .shopCard()
    }

    private var checkoutAddressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Entrega")
                .font(.headline)

            TextField("Direccion", text: $address, axis: .vertical)
                .lineLimit(2...4)
                .textContentType(.fullStreetAddress)
                .textFieldStyle(.roundedBorder)

            if attemptedSubmit, let addressError {
                ValidationMessage(text: addressError)
            }

            TextField("Nota para el repartidor", text: $note, axis: .vertical)
                .lineLimit(2...3)
                .textFieldStyle(.roundedBorder)

            Toggle("Guardar como direccion frecuente", isOn: $saveFrequentAddress)
                .font(.subheadline)
        }
        .padding(14)
        .shopCard()
    }

    private var checkoutLocationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ciudad y distrito")
                .font(.headline)

            Picker("Ciudad", selection: $selectedCity) {
                ForEach(ShippingData.cities, id: \.self) { city in
                    Text(city).tag(city)
                }
            }
            .pickerStyle(.menu)

            Picker("Distrito", selection: $selectedDistrict) {
                ForEach(districtOptions, id: \.self) { district in
                    Text(district).tag(district)
                }
            }
            .pickerStyle(.menu)

            HStack {
                Label("Costo de envio", systemImage: "truck.box")
                    .font(.subheadline.weight(.semibold))

                Spacer()

                Text(deliveryFee == 0 ? "Gratis" : deliveryFee.priceText)
                    .font(.headline)
                    .foregroundStyle(ShopTheme.tint)
            }

            if deliveryFee == 0 && selectedDestination.fee > 0 {
                Text("Envio gratis por superar S/ \(Int(selectedDestination.freeShippingMinimum)).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .shopCard()
    }

    private var checkoutScheduleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Horario de entrega")
                .font(.headline)

            Picker("Horario", selection: $selectedDeliveryWindowID) {
                ForEach(ShippingData.deliveryWindows) { window in
                    Text(window.label).tag(window.id)
                }
            }
            .pickerStyle(.menu)

            Text(selectedDeliveryWindow.detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .shopCard()
    }

    private var checkoutPaymentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pago")
                .font(.headline)

            Picker("Metodo de pago", selection: $paymentMethod) {
                ForEach(paymentMethods, id: \.self) { method in
                    Text(method)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(14)
        .shopCard()
    }

    private var checkoutSummarySection: some View {
        VStack(spacing: 12) {
            SummaryLine(title: "Productos", value: cart.subtotal.priceText)
            SummaryLine(title: "Envio", value: deliveryFee == 0 ? "Gratis" : deliveryFee.priceText)
            SummaryLine(title: "Entrega", value: selectedDeliveryWindow.label)
            Divider()
            SummaryLine(title: "Total", value: checkoutTotal.priceText, isTotal: true)
        }
        .padding(14)
        .shopCard()
    }

    private func submitOrder() {
        attemptedSubmit = true

        guard canSubmit else {
            return
        }

        if saveFrequentAddress {
            addressBook.saveAddress(
                recipientName: trimmedName,
                phone: phoneDigits,
                addressLine: trimmedAddress,
                note: trimmedNote,
                city: selectedCity,
                district: selectedDistrict
            )
        }

        createdOrder = cart.placeOrder(
            customerName: trimmedName,
            phone: phoneDigits,
            address: trimmedAddress,
            note: trimmedNote,
            city: selectedCity,
            district: selectedDistrict,
            deliveryFee: deliveryFee,
            deliveryWindow: selectedDeliveryWindow.label,
            paymentMethod: paymentMethod
        )
        showConfirmation = true
    }

    private func syncDistrictWithSelectedCity() {
        guard !districtOptions.contains(selectedDistrict), let firstDistrict = districtOptions.first else {
            return
        }

        selectedDistrict = firstDistrict
    }

    private func applySavedAddress(withID id: String) {
        guard
            !id.isEmpty,
            let savedAddress = addressBook.addresses.first(where: { $0.id.uuidString == id })
        else {
            return
        }

        fullName = savedAddress.recipientName
        phone = savedAddress.phone
        address = savedAddress.addressLine
        note = savedAddress.note
        selectedCity = savedAddress.city
        selectedDistrict = savedAddress.district
        saveFrequentAddress = true
    }
}

struct ValidationMessage: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "exclamationmark.circle.fill")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.red)
    }
}

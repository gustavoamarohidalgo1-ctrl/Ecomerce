//
//  OrdersAccountViews.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import SwiftUI

struct OrdersView: View {
    @EnvironmentObject private var cart: CartStore

    var body: some View {
        Group {
            if cart.orders.isEmpty {
                EmptyOrdersView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(cart.orders) { order in
                            NavigationLink {
                                OrderDetailView(order: order)
                            } label: {
                                OrderRowView(order: order)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
                .background(Color(uiColor: .systemGroupedBackground))
            }
        }
        .navigationTitle("Historial")
    }
}

struct OrderRowView: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pedido \(order.number)")
                        .font(.headline)

                    Text(order.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(order.status.rawValue)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(order.status == .cancelled ? Color.red : ShopTheme.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }

            Divider()

            HStack {
                Label("\(order.itemCount) articulos", systemImage: "bag")
                Spacer()
                Label(order.deliveryWindow, systemImage: "clock")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            SummaryLine(title: "Total", value: order.total.priceText, isTotal: true)
        }
        .padding(14)
        .shopCard()
    }
}

struct OrderDetailView: View {
    @EnvironmentObject private var cart: CartStore
    @State private var showRepeatConfirmation = false
    @State private var repeatedItemCount = 0

    let order: Order

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                OrderHeaderCard(order: order)
                OrderStatusTimelineView(status: order.status)
                OrderItemsCard(order: order)

                Button {
                    repeatedItemCount = cart.repeatOrder(order)
                    showRepeatConfirmation = true
                } label: {
                    Label("Repetir pedido", systemImage: "arrow.clockwise")
                }
                .buttonStyle(PrimaryShopButtonStyle())
                .padding(.top, 4)
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(order.number)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Pedido repetido", isPresented: $showRepeatConfirmation) {
            Button("Listo") { }
        } message: {
            if repeatedItemCount > 0 {
                Text("Agregamos \(repeatedItemCount) articulos al carrito.")
            } else {
                Text("No hay productos con stock para repetir este pedido.")
            }
        }
    }
}

struct OrderHeaderCard: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pedido \(order.number)")
                        .font(.headline)

                    Text(order.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(order.status.rawValue)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(order.status == .cancelled ? Color.red : ShopTheme.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }

            Divider()

            SummaryLine(title: "Articulos", value: "\(order.itemCount)")
            SummaryLine(title: "Cliente", value: order.customerName)
            SummaryLine(title: "Telefono", value: order.phone.isEmpty ? "No registrado" : order.phone)
            SummaryLine(title: "Pago", value: order.paymentMethod)
            SummaryLine(title: "Envio", value: order.deliveryFee == 0 ? "Gratis" : order.deliveryFee.priceText)
            SummaryLine(title: "Total", value: order.total.priceText, isTotal: true)

            Text(order.deliveryAddressText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            Text(order.deliveryWindow)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(ShopTheme.tint)

            if !order.note.isEmpty {
                Text(order.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .shopCard()
    }
}

struct OrderStatusTimelineView: View {
    let status: OrderStatus

    private let regularStatuses: [OrderStatus] = [.received, .preparing, .onTheWay, .delivered]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Seguimiento")
                .font(.headline)

            if status == .cancelled {
                OrderStatusRow(icon: status.icon, title: status.rawValue, isDone: true)
            } else {
                ForEach(regularStatuses) { timelineStatus in
                    OrderStatusRow(
                        icon: timelineStatus.icon,
                        title: timelineStatus.rawValue,
                        isDone: isDone(timelineStatus)
                    )
                }
            }
        }
        .padding(14)
        .shopCard()
    }

    private func isDone(_ timelineStatus: OrderStatus) -> Bool {
        guard
            let currentIndex = regularStatuses.firstIndex(of: status),
            let timelineIndex = regularStatuses.firstIndex(of: timelineStatus)
        else {
            return false
        }

        return timelineIndex <= currentIndex
    }
}

struct OrderItemsCard: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Productos")
                .font(.headline)

            ForEach(order.items) { item in
                HStack(spacing: 10) {
                    ProductArtView(product: item.product)
                        .frame(width: 44, height: 44)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.product.name)
                            .font(.subheadline.weight(.semibold))

                        if !item.variantSummary.isEmpty {
                            Text(item.variantSummary)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Text("Cantidad: \(item.quantity)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(item.subtotal.priceText)
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .padding(14)
        .shopCard()
    }
}

struct OrderStatusRow: View {
    let icon: String
    let title: String
    let isDone: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(isDone ? ShopTheme.tint : .secondary)
                .frame(width: 28, height: 28)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isDone ? .primary : .secondary)

            Spacer()
        }
    }
}

struct EmptyOrdersView: View {
    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "shippingbox")
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(ShopTheme.tint)

            Text("Aun no tienes pedidos")
                .font(.title3.weight(.bold))

            Text("Cuando confirmes una compra, podras revisar su estado aqui.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

struct AccountView: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var addressBook: AddressBookStore

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 74))
                        .foregroundStyle(ShopTheme.tint)

                    VStack(spacing: 4) {
                        Text("Gustavo")
                            .font(.title2.weight(.bold))

                        Text("Cliente frecuente")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .shopCard()

                VStack(spacing: 0) {
                    AccountRow(
                        icon: "heart",
                        title: "Favoritos",
                        subtitle: "\(favorites.count) productos guardados"
                    )
                    Divider().padding(.leading, 48)
                    AccountRow(
                        icon: "location",
                        title: "Direcciones",
                        subtitle: "\(addressBook.count) direcciones guardadas"
                    )
                    Divider().padding(.leading, 48)
                    AccountRow(icon: "creditcard", title: "Metodos de pago", subtitle: "Tarjeta, Yape y contraentrega")
                    Divider().padding(.leading, 48)
                    AccountRow(icon: "questionmark.circle", title: "Ayuda", subtitle: "Soporte para compras")
                }
                .padding(.vertical, 6)
                .shopCard()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Beneficios")
                        .font(.headline)

                    Label("Envio gratis desde S/ 180", systemImage: "truck.box")
                    Label("Cambios disponibles durante 7 dias", systemImage: "arrow.triangle.2.circlepath")
                    Label("Atencion por WhatsApp", systemImage: "message")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .shopCard()
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Cuenta")
    }
}

struct AccountRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        Button {
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(ShopTheme.tint)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}

//
//  CartStore.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import Combine
import Foundation

@MainActor
final class CartStore: ObservableObject {
    @Published private(set) var items: [CartItem] = [] {
        didSet {
            saveCart()
        }
    }

    @Published private(set) var orders: [Order] = [] {
        didSet {
            saveOrders()
        }
    }

    private let cartStorageKey = "ecomerce.cart.items"
    private let lastOrderStorageKey = "ecomerce.orders.last"
    private let orderHistoryStorageKey = "ecomerce.orders.history"

    init() {
        items = Self.loadCartItems(from: cartStorageKey)
        orders = Self.loadOrders(from: orderHistoryStorageKey, legacyKey: lastOrderStorageKey)
    }

    var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    var subtotal: Double {
        items.reduce(0) { $0 + $1.subtotal }
    }

    var deliveryFee: Double {
        guard subtotal > 0 else { return 0 }
        return subtotal >= 180 ? 0 : 12.90
    }

    var total: Double {
        subtotal + deliveryFee
    }

    var lastOrder: Order? {
        orders.first
    }

    func add(
        _ product: Product,
        quantity: Int = 1,
        selectedVariants: [String: String]? = nil
    ) {
        guard quantity > 0, product.stock > 0 else { return }

        let variants = selectedVariants ?? product.defaultVariantSelection

        if let index = items.firstIndex(where: {
            $0.product.id == product.id && $0.selectedVariants == variants
        }) {
            let nextQuantity = min(product.stock, items[index].quantity + quantity)
            items[index].quantity = nextQuantity
        } else {
            let initialQuantity = min(product.stock, quantity)
            items.append(CartItem(product: product, selectedVariants: variants, quantity: initialQuantity))
        }
    }

    func increment(_ item: CartItem) {
        add(item.product, selectedVariants: item.selectedVariants)
    }

    func decrement(_ item: CartItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else {
            return
        }

        if items[index].quantity > 1 {
            items[index].quantity -= 1
        } else {
            items.remove(at: index)
        }
    }

    func remove(_ item: CartItem) {
        items.removeAll { $0.id == item.id }
    }

    func clear() {
        items.removeAll()
    }

    @discardableResult
    func placeOrder(
        customerName: String,
        phone: String,
        address: String,
        note: String,
        city: String,
        district: String,
        deliveryFee: Double,
        deliveryWindow: String,
        paymentMethod: String
    ) -> Order {
        let newOrder = Order(
            number: "EC-\(Int.random(in: 10000...99999))",
            date: .now,
            items: items,
            customerName: customerName,
            phone: phone,
            total: subtotal + deliveryFee,
            address: address,
            note: note,
            city: city,
            district: district,
            deliveryFee: deliveryFee,
            deliveryWindow: deliveryWindow,
            paymentMethod: paymentMethod,
            status: .preparing
        )

        orders.insert(newOrder, at: 0)
        clear()
        return newOrder
    }

    @discardableResult
    func repeatOrder(_ order: Order) -> Int {
        var repeatedCount = 0

        for item in order.items where item.product.stock > 0 {
            add(
                item.product,
                quantity: item.quantity,
                selectedVariants: item.selectedVariants
            )
            repeatedCount += item.quantity
        }

        return repeatedCount
    }

    private func saveCart() {
        let persistedItems = items.map { item in
            PersistedCartItem(
                productID: item.product.id,
                selectedVariants: item.selectedVariants,
                quantity: item.quantity
            )
        }

        save(persistedItems, forKey: cartStorageKey)
    }

    private func saveOrders() {
        let persistedOrders = orders.map(Self.persistedOrder)
        save(persistedOrders, forKey: orderHistoryStorageKey)
    }

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private static func loadCartItems(from key: String) -> [CartItem] {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let persistedItems = try? JSONDecoder().decode([PersistedCartItem].self, from: data)
        else {
            return []
        }

        return persistedItems.compactMap { persistedItem in
            guard let product = ShopData.product(withID: persistedItem.productID) else {
                return nil
            }

            return CartItem(
                product: product,
                selectedVariants: persistedItem.selectedVariants,
                quantity: min(max(persistedItem.quantity, 1), product.stock)
            )
        }
        .filter { $0.product.stock > 0 }
    }

    private static func loadOrders(from key: String, legacyKey: String) -> [Order] {
        if
            let data = UserDefaults.standard.data(forKey: key),
            let persistedOrders = try? JSONDecoder().decode([PersistedOrder].self, from: data)
        {
            return persistedOrders.compactMap(restoreOrder)
        }

        guard
            let legacyData = UserDefaults.standard.data(forKey: legacyKey),
            let persistedOrder = try? JSONDecoder().decode(PersistedOrder.self, from: legacyData),
            let restoredOrder = restoreOrder(from: persistedOrder)
        else {
            return []
        }

        return [restoredOrder]
    }

    private static func restoreOrder(from persistedOrder: PersistedOrder) -> Order? {
        let restoredItems: [CartItem] = persistedOrder.items.compactMap { persistedItem in
            guard let product = ShopData.product(withID: persistedItem.productID) else {
                return nil
            }

            return CartItem(
                product: product,
                selectedVariants: persistedItem.selectedVariants,
                quantity: max(persistedItem.quantity, 1)
            )
        }

        guard !restoredItems.isEmpty else { return nil }

        return Order(
            number: persistedOrder.number,
            date: persistedOrder.date,
            items: restoredItems,
            customerName: persistedOrder.customerName ?? "Cliente",
            phone: persistedOrder.phone ?? "",
            total: persistedOrder.total,
            address: persistedOrder.address,
            note: persistedOrder.note ?? "",
            city: persistedOrder.city ?? ShippingData.defaultDestination.city,
            district: persistedOrder.district ?? ShippingData.defaultDestination.district,
            deliveryFee: persistedOrder.deliveryFee ?? 0,
            deliveryWindow: persistedOrder.deliveryWindow ?? ShippingData.defaultDeliveryWindow.label,
            paymentMethod: persistedOrder.paymentMethod,
            status: OrderStatus(rawValue: persistedOrder.status ?? "") ?? .preparing
        )
    }

    private static func persistedOrder(from order: Order) -> PersistedOrder {
        PersistedOrder(
            number: order.number,
            date: order.date,
            items: order.items.map { item in
                PersistedCartItem(
                    productID: item.product.id,
                    selectedVariants: item.selectedVariants,
                    quantity: item.quantity
                )
            },
            customerName: order.customerName,
            phone: order.phone,
            total: order.total,
            address: order.address,
            note: order.note,
            city: order.city,
            district: order.district,
            deliveryFee: order.deliveryFee,
            deliveryWindow: order.deliveryWindow,
            paymentMethod: order.paymentMethod,
            status: order.status.rawValue
        )
    }
}

private struct PersistedCartItem: Codable {
    let productID: String
    let selectedVariants: [String: String]
    let quantity: Int
}

private struct PersistedOrder: Codable {
    let number: String
    let date: Date
    let items: [PersistedCartItem]
    let customerName: String?
    let phone: String?
    let total: Double
    let address: String
    let note: String?
    let city: String?
    let district: String?
    let deliveryFee: Double?
    let deliveryWindow: String?
    let paymentMethod: String
    let status: String?
}

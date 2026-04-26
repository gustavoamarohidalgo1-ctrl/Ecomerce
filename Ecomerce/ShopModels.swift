//
//  ShopModels.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import Foundation

enum ProductCategory: String, CaseIterable, Identifiable {
    case all = "Todo"
    case technology = "Tecnologia"
    case fashion = "Moda"
    case home = "Hogar"
    case care = "Cuidado"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .all:
            "square.grid.2x2"
        case .technology:
            "iphone"
        case .fashion:
            "tshirt"
        case .home:
            "house"
        case .care:
            "sparkles"
        }
    }
}

struct Product: Identifiable, Hashable {
    let id: String
    let name: String
    let brand: String
    let category: ProductCategory
    let price: Double
    let previousPrice: Double?
    let rating: Double
    let reviewCount: Int
    let imageURL: String
    let accentHex: String
    let shortDescription: String
    let details: [String]
    let badges: [ProductBadge]
    let stock: Int
    let variantGroups: [ProductVariantGroup]

    var defaultVariantSelection: [String: String] {
        Dictionary(
            uniqueKeysWithValues: variantGroups.compactMap { group in
                guard let firstValue = group.values.first else { return nil }
                return (group.name, firstValue)
            }
        )
    }

    var discountPercentage: Int? {
        guard let previousPrice, previousPrice > price else { return nil }
        return Int(((previousPrice - price) / previousPrice * 100).rounded())
    }

    var stockText: String {
        if stock == 0 {
            return "Sin stock"
        }

        if stock <= 5 {
            return "Ultimas \(stock) unidades"
        }

        return "Stock disponible: \(stock)"
    }

    var badgeTexts: [String] {
        var texts = badges.map(\.rawValue)

        if let discountPercentage {
            texts.append("-\(discountPercentage)%")
        }

        return texts
    }
}

struct CartItem: Identifiable, Equatable {
    let product: Product
    let selectedVariants: [String: String]
    var quantity: Int

    var id: String {
        let variantKey = selectedVariants
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "|")

        return "\(product.id)-\(variantKey)"
    }

    var subtotal: Double { product.price * Double(quantity) }

    var variantSummary: String {
        selectedVariants
            .sorted { $0.key < $1.key }
            .map { "\($0.key): \($0.value)" }
            .joined(separator: " / ")
    }
}

struct Order: Identifiable {
    let number: String
    let date: Date
    let items: [CartItem]
    let customerName: String
    let phone: String
    let total: Double
    let address: String
    let note: String
    let city: String
    let district: String
    let deliveryFee: Double
    let deliveryWindow: String
    let paymentMethod: String
    let status: OrderStatus

    var id: String { number }

    var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    var deliveryAddressText: String {
        "\(address), \(district), \(city)"
    }
}

enum OrderStatus: String, Codable, CaseIterable, Identifiable {
    case received = "Pedido recibido"
    case preparing = "En preparacion"
    case onTheWay = "En camino"
    case delivered = "Entregado"
    case cancelled = "Cancelado"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .received:
            "checkmark.circle.fill"
        case .preparing:
            "takeoutbag.and.cup.and.straw.fill"
        case .onTheWay:
            "truck.box.fill"
        case .delivered:
            "house.fill"
        case .cancelled:
            "xmark.circle.fill"
        }
    }

    var isCompleted: Bool {
        self == .delivered
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case featured = "Destacados"
    case priceLow = "Menor precio"
    case priceHigh = "Mayor precio"
    case topRated = "Mejor valorados"

    var id: String { rawValue }
}

enum ProductBadge: String, Hashable {
    case new = "Nuevo"
    case offer = "Oferta"
    case bestSeller = "Más vendido"
}

struct ProductVariantGroup: Identifiable, Hashable {
    let name: String
    let values: [String]

    var id: String { name }
}

struct DeliveryDestination: Identifiable, Hashable {
    let city: String
    let district: String
    let fee: Double
    let freeShippingMinimum: Double

    var id: String { "\(city)-\(district)" }

    func fee(for subtotal: Double) -> Double {
        subtotal >= freeShippingMinimum ? 0 : fee
    }
}

struct DeliveryWindow: Identifiable, Hashable {
    let label: String
    let detail: String

    var id: String { label }
}

struct SavedAddress: Identifiable, Codable, Equatable {
    let id: UUID
    var recipientName: String
    var phone: String
    var addressLine: String
    var note: String
    var city: String
    var district: String

    var displayName: String {
        "\(district) - \(addressLine)"
    }
}

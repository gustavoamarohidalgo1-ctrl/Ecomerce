//
//  FavoritesStore.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import Combine
import Foundation

@MainActor
final class FavoritesStore: ObservableObject {
    @Published private(set) var productIDs: Set<String> = [] {
        didSet {
            saveFavorites()
        }
    }

    private let storageKey = "ecomerce.favorites.productIDs"

    init() {
        productIDs = Self.loadFavorites(from: storageKey)
    }

    var count: Int {
        productIDs.count
    }

    func contains(_ product: Product) -> Bool {
        productIDs.contains(product.id)
    }

    func toggle(_ product: Product) {
        if contains(product) {
            remove(product)
        } else {
            productIDs.insert(product.id)
        }
    }

    func remove(_ product: Product) {
        productIDs.remove(product.id)
    }

    func clear() {
        productIDs.removeAll()
    }

    private func saveFavorites() {
        guard let data = try? JSONEncoder().encode(Array(productIDs)) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private static func loadFavorites(from key: String) -> Set<String> {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let productIDs = try? JSONDecoder().decode([String].self, from: data)
        else {
            return []
        }

        let validProductIDs = Set(ShopData.products.map(\.id))
        return Set(productIDs).intersection(validProductIDs)
    }
}

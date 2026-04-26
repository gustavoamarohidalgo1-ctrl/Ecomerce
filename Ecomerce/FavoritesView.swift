//
//  FavoritesView.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @State private var selectedProduct: Product?

    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 14)
    ]

    private var favoriteProducts: [Product] {
        ShopData.products.filter { favorites.productIDs.contains($0.id) }
    }

    var body: some View {
        Group {
            if favoriteProducts.isEmpty {
                EmptyFavoritesView()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        FavoritesHeaderView(count: favoriteProducts.count)

                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(favoriteProducts) { product in
                                ProductCardView(
                                    product: product,
                                    isFavorite: true,
                                    onFavorite: { favorites.remove(product) },
                                    onOpen: { selectedProduct = product }
                                )
                            }
                        }
                    }
                    .padding()
                }
                .background(Color(uiColor: .systemGroupedBackground))
            }
        }
        .navigationTitle("Favoritos")
        .toolbar {
            if !favoriteProducts.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Limpiar", role: .destructive) {
                        favorites.clear()
                    }
                }
            }
        }
        .navigationDestination(
            isPresented: Binding(
                get: { selectedProduct != nil },
                set: { isPresented in
                    if !isPresented {
                        selectedProduct = nil
                    }
                }
            )
        ) {
            Group {
                if let selectedProduct {
                    ProductDetailView(product: selectedProduct)
                }
            }
        }
    }
}

struct FavoritesHeaderView: View {
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.headline)
                .foregroundStyle(.red)
                .frame(width: 38, height: 38)
                .background(Color.red.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("\(count) productos guardados")
                    .font(.headline)

                Text("Abre el detalle, quita favoritos o agregalos al carrito.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(14)
        .shopCard()
    }
}

struct EmptyFavoritesView: View {
    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "heart")
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(ShopTheme.tint)

            Text("Aun no tienes favoritos")
                .font(.title3.weight(.bold))

            Text("Guarda productos con el corazon para encontrarlos rapido aqui.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

//
//  CatalogView.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import SwiftUI

struct CatalogView: View {
    @EnvironmentObject private var favorites: FavoritesStore

    @State private var searchText = ""
    @State private var selectedCategory: ProductCategory = .all
    @State private var sortOption: SortOption = .featured
    @State private var selectedProduct: Product?

    private let products = ShopData.products
    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 14)
    ]

    private var visibleProducts: [Product] {
        let filtered = products.filter { product in
            let matchesCategory = selectedCategory == .all || product.category == selectedCategory
            let matchesSearch = searchText.isEmpty
                || product.name.localizedCaseInsensitiveContains(searchText)
                || product.brand.localizedCaseInsensitiveContains(searchText)
                || product.shortDescription.localizedCaseInsensitiveContains(searchText)

            return matchesCategory && matchesSearch
        }

        switch sortOption {
        case .featured:
            return filtered
        case .priceLow:
            return filtered.sorted { $0.price < $1.price }
        case .priceHigh:
            return filtered.sorted { $0.price > $1.price }
        case .topRated:
            return filtered.sorted { $0.rating > $1.rating }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                FeaturedBanner(product: products[0]) {
                    selectedProduct = products[0]
                }

                categoryScroller

                HStack {
                    Text("\(visibleProducts.count) productos")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    sortMenu
                }

                if visibleProducts.isEmpty {
                    EmptySearchView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 48)
                } else {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(visibleProducts) { product in
                            ProductCardView(
                                product: product,
                                isFavorite: favorites.contains(product),
                                onFavorite: { favorites.toggle(product) },
                                onOpen: { selectedProduct = product }
                            )
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Tienda")
        .searchable(text: $searchText, prompt: "Buscar productos")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                } label: {
                    Image(systemName: "bell")
                }
                .accessibilityLabel("Notificaciones")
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

    private var categoryScroller: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ProductCategory.allCases) { category in
                    CategoryChip(
                        category: category,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
        }
    }

    private var sortMenu: some View {
        Menu {
            ForEach(SortOption.allCases) { option in
                Button {
                    sortOption = option
                } label: {
                    if sortOption == option {
                        Label(option.rawValue, systemImage: "checkmark")
                    } else {
                        Text(option.rawValue)
                    }
                }
            }
        } label: {
            Label(sortOption.rawValue, systemImage: "arrow.up.arrow.down")
                .font(.subheadline.weight(.semibold))
        }
    }

}

struct FeaturedBanner: View {
    let product: Product
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 16) {
                ProductArtView(product: product)
                    .frame(width: 112, height: 112)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Oferta destacada")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(ShopTheme.tint)
                        .textCase(.uppercase)

                    Text(product.name)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Text(product.shortDescription)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)

                    ProductBadgeStrip(product: product, maxBadges: 2)

                    Text(product.stockText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(product.stock == 0 ? .red : .secondary)

                    Text(product.price.priceText)
                        .font(.headline)
                        .foregroundStyle(.primary)
                }

                Spacer(minLength: 0)
            }
            .padding(14)
            .shopCard()
        }
        .buttonStyle(.plain)
    }
}

struct CategoryChip: View {
    let category: ProductCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(category.rawValue, systemImage: category.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 14)
                .frame(height: 40)
                .background(isSelected ? ShopTheme.tint : ShopTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(isSelected ? .clear : ShopTheme.border, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }
}

struct ProductCardView: View {
    @EnvironmentObject private var cart: CartStore

    let product: Product
    let isFavorite: Bool
    let onFavorite: () -> Void
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                Button(action: onOpen) {
                    ProductArtView(product: product)
                        .frame(height: 132)
                }
                .buttonStyle(.plain)

                Button(action: onFavorite) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(isFavorite ? .red : .primary)
                        .frame(width: 34, height: 34)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(8)
                .accessibilityLabel(isFavorite ? "Quitar de favoritos" : "Agregar a favoritos")
            }

            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(product.brand)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        Spacer(minLength: 4)

                        RatingView(rating: product.rating)
                    }

                    Text(product.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .frame(minHeight: 38, alignment: .topLeading)

                    ProductBadgeStrip(product: product, maxBadges: 2)

                    Text(product.stockText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(product.stock == 0 ? .red : .secondary)
                        .lineLimit(1)
                }
            }
            .buttonStyle(.plain)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.price.priceText)
                        .font(.headline)

                    if let previousPrice = product.previousPrice {
                        Text(previousPrice.priceText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .strikethrough()
                    }
                }

                Spacer()

                Button {
                    cart.add(product)
                } label: {
                    Image(systemName: product.stock == 0 ? "xmark" : "plus")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(product.stock == 0 ? Color.secondary : ShopTheme.tint)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(product.stock == 0)
                .accessibilityLabel("Agregar al carrito")
            }
        }
        .padding(10)
        .shopCard()
    }
}

struct ProductArtView: View {
    let product: Product

    var body: some View {
        let accent = Color(hex: product.accentHex)

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            accent.opacity(0.18),
                            accent.opacity(0.08),
                            ShopTheme.softBackground
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            AsyncImage(url: URL(string: product.imageURL)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .tint(accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                case .failure:
                    Image(systemName: "photo")
                        .font(.system(size: 42, weight: .semibold))
                        .foregroundStyle(accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                @unknown default:
                    EmptyView()
                }
            }

            LinearGradient(
                colors: [.black.opacity(0.38), .clear],
                startPoint: .top,
                endPoint: .center
            )

            ProductBadgeStack(product: product)
                .padding(8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct ProductBadgeStrip: View {
    let product: Product
    var maxBadges = 3

    var body: some View {
        if !product.badgeTexts.isEmpty {
            HStack(spacing: 6) {
                ForEach(Array(product.badgeTexts.prefix(maxBadges)), id: \.self) { text in
                    ProductBadgeLabel(text: text, color: Color(hex: product.accentHex))
                }
            }
            .lineLimit(1)
        }
    }
}

struct ProductBadgeStack: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(product.badgeTexts.prefix(3)), id: \.self) { text in
                ProductBadgeLabel(text: text, color: Color(hex: product.accentHex))
            }
        }
    }
}

struct ProductBadgeLabel: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

struct RatingView: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .foregroundStyle(.yellow)

            Text(String(format: "%.1f", rating))
                .foregroundStyle(.secondary)
        }
        .font(.caption2.weight(.semibold))
    }
}

struct EmptySearchView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(.secondary)

            Text("No encontramos productos")
                .font(.headline)

            Text("Prueba con otra palabra o cambia el filtro.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }
}

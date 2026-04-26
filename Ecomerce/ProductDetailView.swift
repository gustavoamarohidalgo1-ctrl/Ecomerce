//
//  ProductDetailView.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import SwiftUI

struct ProductDetailView: View {
    @EnvironmentObject private var cart: CartStore
    @EnvironmentObject private var favorites: FavoritesStore

    @State private var quantity = 1
    @State private var addedMessageVisible = false
    @State private var selectedVariants: [String: String] = [:]

    let product: Product

    private var canAddToCart: Bool {
        product.stock > 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ProductArtView(product: product)
                    .frame(height: 300)
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(product.brand)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ShopTheme.tint)

                        Spacer()

                        RatingView(rating: product.rating)

                        Text("(\(product.reviewCount))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(product.name)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(ShopTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(product.price.priceText)
                            .font(.title2.weight(.bold))

                        if let previousPrice = product.previousPrice {
                            Text(previousPrice.priceText)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .strikethrough()
                        }
                    }

                    ProductBadgeStrip(product: product)

                    StockAvailabilityView(product: product)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Descripcion")
                        .font(.headline)

                    Text(product.shortDescription)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VariantSelectorSection(
                    product: product,
                    selectedVariants: $selectedVariants
                )

                HStack {
                    Text("Cantidad")
                        .font(.headline)

                    Spacer()

                    HStack(spacing: 12) {
                        QuantityButton(systemName: "minus") {
                            quantity = max(1, quantity - 1)
                        }

                        Text("\(quantity)")
                            .font(.headline.monospacedDigit())
                            .frame(width: 32)

                        QuantityButton(systemName: "plus") {
                            quantity = min(product.stock, quantity + 1)
                        }
                        .disabled(product.stock == 0 || quantity >= product.stock)
                    }
                }
                .padding(14)
                .shopCard()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Detalles")
                        .font(.headline)

                    ForEach(product.details, id: \.self) { detail in
                        Label(detail, systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .labelStyle(.titleAndIcon)
                    }
                }
                .padding(14)
                .shopCard()

                VStack(spacing: 12) {
                    ProductPromiseRow(
                        icon: "truck.box",
                        title: "Envio rapido",
                        subtitle: "Gratis desde S/ 180 en Lima Metropolitana."
                    )

                    Divider()

                    ProductPromiseRow(
                        icon: "arrow.triangle.2.circlepath",
                        title: "Cambios simples",
                        subtitle: "Tienes 7 dias para solicitar cambio del producto."
                    )
                }
                .padding(14)
                .shopCard()

                RelatedProductsSection(product: product)
            }
            .padding()
            .padding(.bottom, 84)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Producto")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    favorites.toggle(product)
                } label: {
                    Image(systemName: favorites.contains(product) ? "heart.fill" : "heart")
                        .foregroundStyle(favorites.contains(product) ? .red : .primary)
                }
                .accessibilityLabel(favorites.contains(product) ? "Quitar de favoritos" : "Agregar a favoritos")
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if addedMessageVisible {
                    Text("Agregado al carrito")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(ShopTheme.tint)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Button {
                    addToCart()
                } label: {
                    Label(
                        canAddToCart ? "Agregar \(quantity) al carrito" : "Sin stock",
                        systemImage: canAddToCart ? "cart.badge.plus" : "xmark.circle"
                    )
                }
                .buttonStyle(PrimaryShopButtonStyle())
                .disabled(!canAddToCart)
                .opacity(canAddToCart ? 1 : 0.55)
            }
            .padding()
            .background(.bar)
        }
        .onAppear(perform: prepareDefaultVariants)
    }

    private func addToCart() {
        cart.add(product, quantity: quantity, selectedVariants: selectedVariants)

        withAnimation(.snappy) {
            addedMessageVisible = true
        }

        Task {
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.snappy) {
                addedMessageVisible = false
            }
        }
    }

    private func prepareDefaultVariants() {
        guard selectedVariants.isEmpty else { return }
        selectedVariants = product.defaultVariantSelection
        quantity = min(max(quantity, 1), max(product.stock, 1))
    }
}

struct StockAvailabilityView: View {
    let product: Product

    var body: some View {
        Label(product.stockText, systemImage: product.stock == 0 ? "xmark.circle.fill" : "checkmark.circle.fill")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(product.stock == 0 ? .red : ShopTheme.tint)
    }
}

struct VariantSelectorSection: View {
    let product: Product
    @Binding var selectedVariants: [String: String]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Variantes")
                .font(.headline)

            ForEach(product.variantGroups) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(group.values, id: \.self) { value in
                                VariantChip(
                                    value: value,
                                    isSelected: selectedVariants[group.name] == value
                                ) {
                                    selectedVariants[group.name] = value
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(14)
        .shopCard()
    }
}

struct VariantChip: View {
    let value: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 14)
                .frame(height: 38)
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

struct RelatedProductsSection: View {
    let product: Product

    private var relatedProducts: [Product] {
        ShopData.relatedProducts(for: product)
    }

    var body: some View {
        if !relatedProducts.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Productos relacionados")
                    .font(.headline)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(relatedProducts) { relatedProduct in
                            NavigationLink {
                                ProductDetailView(product: relatedProduct)
                            } label: {
                                RelatedProductCard(product: relatedProduct)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

struct RelatedProductCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ProductArtView(product: product)
                .frame(width: 146, height: 108)

            Text(product.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(width: 146, alignment: .topLeading)
                .frame(minHeight: 38, alignment: .topLeading)

            Text(product.price.priceText)
                .font(.footnote.weight(.bold))
                .foregroundStyle(ShopTheme.tint)
        }
        .padding(10)
        .frame(width: 166)
        .shopCard()
    }
}

struct ProductPromiseRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(ShopTheme.tint)
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))

                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
    }
}

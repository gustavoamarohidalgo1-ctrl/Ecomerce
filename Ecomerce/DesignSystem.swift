//
//  DesignSystem.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import SwiftUI

enum ShopTheme {
    static let tint = Color(hex: "12664F")
    static let ink = Color(hex: "1F2937")
    static let softBackground = Color(uiColor: .secondarySystemBackground)
    static let cardBackground = Color(uiColor: .systemBackground)
    static let border = Color.black.opacity(0.08)
}

enum PriceFormatter {
    static let soles: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "es_PE")
        formatter.currencyCode = "PEN"
        formatter.maximumFractionDigits = 2
        return formatter
    }()
}

extension Double {
    var priceText: String {
        PriceFormatter.soles.string(from: NSNumber(value: self)) ?? "S/ \(self)"
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)

        let red = Double((value & 0xFF0000) >> 16) / 255
        let green = Double((value & 0x00FF00) >> 8) / 255
        let blue = Double(value & 0x0000FF) / 255

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }
}

struct ShopCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(ShopTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(ShopTheme.border, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.05), radius: 14, x: 0, y: 7)
    }
}

extension View {
    func shopCard() -> some View {
        modifier(ShopCardModifier())
    }
}

struct PrimaryShopButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(configuration.isPressed ? ShopTheme.tint.opacity(0.82) : ShopTheme.tint)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct QuantityButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.footnote.weight(.bold))
                .frame(width: 32, height: 32)
                .background(ShopTheme.softBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(systemName == "plus" ? "Aumentar" : "Disminuir")
    }
}

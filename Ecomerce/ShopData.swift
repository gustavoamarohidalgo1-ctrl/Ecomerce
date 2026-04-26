//
//  ShopData.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import Foundation

enum ShopData {
    static let products: [Product] = [
        Product(
            id: "iphone-aurora",
            name: "iPhone Aurora 15",
            brand: "Nexa",
            category: .technology,
            price: 3299,
            previousPrice: 3699,
            rating: 4.9,
            reviewCount: 286,
            imageURL: "https://images.unsplash.com/photo-1592750475338-74b7b21085ab?auto=format&fit=crop&w=900&q=80",
            accentHex: "5B8DEF",
            shortDescription: "Pantalla OLED, camara avanzada y bateria para todo el dia.",
            details: ["256 GB de almacenamiento", "Camara dual de 48 MP", "Carga rapida USB-C"],
            badges: [.offer, .bestSeller],
            stock: 14,
            variantGroups: [
                ProductVariantGroup(name: "Color", values: ["Azul", "Negro", "Titanio"]),
                ProductVariantGroup(name: "Capacidad", values: ["128 GB", "256 GB", "512 GB"])
            ]
        ),
        Product(
            id: "headphones-pro",
            name: "Audifonos Flow Pro",
            brand: "Onda",
            category: .technology,
            price: 449,
            previousPrice: 599,
            rating: 4.7,
            reviewCount: 142,
            imageURL: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=900&q=80",
            accentHex: "2A9D8F",
            shortDescription: "Cancelacion de ruido, sonido espacial y estuche compacto.",
            details: ["Hasta 32 horas de bateria", "Bluetooth multipunto", "Modo transparencia"],
            badges: [.new, .offer],
            stock: 9,
            variantGroups: [
                ProductVariantGroup(name: "Color", values: ["Negro", "Blanco", "Verde"]),
                ProductVariantGroup(name: "Presentacion", values: ["Con estuche", "Pack viaje"])
            ]
        ),
        Product(
            id: "linen-jacket",
            name: "Casaca Lino Urbano",
            brand: "LimaWear",
            category: .fashion,
            price: 189,
            previousPrice: nil,
            rating: 4.6,
            reviewCount: 78,
            imageURL: "https://images.unsplash.com/photo-1523381294911-8d3cead13475?auto=format&fit=crop&w=900&q=80",
            accentHex: "E76F51",
            shortDescription: "Ligera, fresca y facil de combinar para uso diario.",
            details: ["Corte regular", "Bolsillos interiores", "Lavado delicado"],
            badges: [.new],
            stock: 5,
            variantGroups: [
                ProductVariantGroup(name: "Talla", values: ["S", "M", "L", "XL"]),
                ProductVariantGroup(name: "Color", values: ["Arena", "Oliva", "Negro"])
            ]
        ),
        Product(
            id: "runner-shoes",
            name: "Zapatillas Aero Run",
            brand: "Kinetic",
            category: .fashion,
            price: 259,
            previousPrice: 319,
            rating: 4.8,
            reviewCount: 213,
            imageURL: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=900&q=80",
            accentHex: "F4A261",
            shortDescription: "Amortiguacion reactiva para caminar, correr o viajar.",
            details: ["Suela antideslizante", "Plantilla respirable", "Peso liviano"],
            badges: [.bestSeller, .offer],
            stock: 18,
            variantGroups: [
                ProductVariantGroup(name: "Talla", values: ["38", "39", "40", "41", "42"]),
                ProductVariantGroup(name: "Color", values: ["Rojo", "Azul", "Blanco"])
            ]
        ),
        Product(
            id: "coffee-maker",
            name: "Cafetera Moka Smart",
            brand: "Casa Viva",
            category: .home,
            price: 329,
            previousPrice: nil,
            rating: 4.5,
            reviewCount: 96,
            imageURL: "https://images.unsplash.com/photo-1517668808822-9ebb02f2a0e6?auto=format&fit=crop&w=900&q=80",
            accentHex: "8D6E63",
            shortDescription: "Prepara cafe intenso con temporizador y control de temperatura.",
            details: ["Capacidad de 6 tazas", "Filtro reutilizable", "Apagado automatico"],
            badges: [.bestSeller],
            stock: 7,
            variantGroups: [
                ProductVariantGroup(name: "Color", values: ["Acero", "Negro"]),
                ProductVariantGroup(name: "Capacidad", values: ["6 tazas", "9 tazas"])
            ]
        ),
        Product(
            id: "desk-lamp",
            name: "Lampara Focus LED",
            brand: "Nordik",
            category: .home,
            price: 149,
            previousPrice: 199,
            rating: 4.7,
            reviewCount: 121,
            imageURL: "https://images.unsplash.com/photo-1494438639946-1ebd1d20bf85?auto=format&fit=crop&w=900&q=80",
            accentHex: "6D597A",
            shortDescription: "Luz regulable, base estable y carga inalambrica integrada.",
            details: ["3 tonos de luz", "Control tactil", "Brazo ajustable"],
            badges: [.offer],
            stock: 3,
            variantGroups: [
                ProductVariantGroup(name: "Color", values: ["Blanco", "Negro", "Madera"]),
                ProductVariantGroup(name: "Presentacion", values: ["Individual", "Pack escritorio"])
            ]
        ),
        Product(
            id: "skin-serum",
            name: "Serum Vitamina C",
            brand: "Brilla",
            category: .care,
            price: 89,
            previousPrice: 109,
            rating: 4.9,
            reviewCount: 164,
            imageURL: "https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=900&q=80",
            accentHex: "E5989B",
            shortDescription: "Formula ligera para iluminar y mejorar textura de la piel.",
            details: ["30 ml", "Uso diario", "Sin parabenos"],
            badges: [.new, .offer],
            stock: 22,
            variantGroups: [
                ProductVariantGroup(name: "Presentacion", values: ["30 ml", "Pack x2"]),
                ProductVariantGroup(name: "Tipo", values: ["Dia", "Noche"])
            ]
        ),
        Product(
            id: "wellness-kit",
            name: "Kit Relax Noche",
            brand: "Calma",
            category: .care,
            price: 129,
            previousPrice: nil,
            rating: 4.6,
            reviewCount: 67,
            imageURL: "https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?auto=format&fit=crop&w=900&q=80",
            accentHex: "3D405B",
            shortDescription: "Aceite esencial, antifaz suave y spray de descanso.",
            details: ["Fragancia lavanda", "Incluye estuche", "Ideal para regalo"],
            badges: [.bestSeller],
            stock: 11,
            variantGroups: [
                ProductVariantGroup(name: "Presentacion", values: ["Caja regalo", "Bolsa eco"]),
                ProductVariantGroup(name: "Aroma", values: ["Lavanda", "Eucalipto"])
            ]
        )
    ]

    static func relatedProducts(for product: Product, limit: Int = 4) -> [Product] {
        let sameCategory = products.filter {
            $0.category == product.category && $0.id != product.id
        }

        let fallback = products.filter { $0.id != product.id }
        return Array((sameCategory.isEmpty ? fallback : sameCategory).prefix(limit))
    }

    static func product(withID id: String) -> Product? {
        products.first { $0.id == id }
    }
}

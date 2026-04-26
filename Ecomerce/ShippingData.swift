//
//  ShippingData.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import Foundation

enum ShippingData {
    static let destinations: [DeliveryDestination] = [
        DeliveryDestination(city: "Lima", district: "Miraflores", fee: 9.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Lima", district: "San Isidro", fee: 9.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Lima", district: "Santiago de Surco", fee: 11.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Lima", district: "San Miguel", fee: 12.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Lima", district: "Los Olivos", fee: 14.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Callao", district: "Bellavista", fee: 13.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Callao", district: "La Perla", fee: 13.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Callao", district: "Callao Cercado", fee: 15.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Arequipa", district: "Cercado", fee: 16.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Arequipa", district: "Yanahuara", fee: 17.90, freeShippingMinimum: 180),
        DeliveryDestination(city: "Arequipa", district: "Cayma", fee: 18.90, freeShippingMinimum: 180)
    ]

    static let deliveryWindows: [DeliveryWindow] = [
        DeliveryWindow(label: "Hoy 6:00 p.m. - 9:00 p.m.", detail: "Entrega express segun disponibilidad"),
        DeliveryWindow(label: "Manana 9:00 a.m. - 1:00 p.m.", detail: "Horario recomendado"),
        DeliveryWindow(label: "Manana 2:00 p.m. - 6:00 p.m.", detail: "Ideal para oficina"),
        DeliveryWindow(label: "Sabado 9:00 a.m. - 1:00 p.m.", detail: "Entrega de fin de semana")
    ]

    static var cities: [String] {
        Array(Set(destinations.map(\.city))).sorted()
    }

    static func districts(for city: String) -> [String] {
        destinations
            .filter { $0.city == city }
            .map(\.district)
            .sorted()
    }

    static func destination(city: String, district: String) -> DeliveryDestination? {
        destinations.first { $0.city == city && $0.district == district }
    }

    static var defaultDestination: DeliveryDestination {
        destinations[0]
    }

    static var defaultDeliveryWindow: DeliveryWindow {
        deliveryWindows[1]
    }
}

//
//  AddressBookStore.swift
//  Ecomerce
//
//  Created by Codex on 26/04/26.
//

import Combine
import Foundation

@MainActor
final class AddressBookStore: ObservableObject {
    @Published private(set) var addresses: [SavedAddress] = [] {
        didSet {
            saveAddresses()
        }
    }

    private let storageKey = "ecomerce.addressBook.savedAddresses"

    init() {
        addresses = Self.loadAddresses(from: storageKey)
    }

    var count: Int {
        addresses.count
    }

    func saveAddress(
        recipientName: String,
        phone: String,
        addressLine: String,
        note: String,
        city: String,
        district: String
    ) {
        let normalizedAddress = addressLine.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)

        if let index = addresses.firstIndex(where: {
            $0.addressLine.caseInsensitiveCompare(normalizedAddress) == .orderedSame
                && $0.district == district
                && $0.city == city
        }) {
            addresses[index].recipientName = recipientName
            addresses[index].phone = normalizedPhone
            addresses[index].note = note
            return
        }

        let address = SavedAddress(
            id: UUID(),
            recipientName: recipientName,
            phone: normalizedPhone,
            addressLine: normalizedAddress,
            note: note,
            city: city,
            district: district
        )

        addresses.insert(address, at: 0)

        if addresses.count > 8 {
            addresses = Array(addresses.prefix(8))
        }
    }

    func delete(_ address: SavedAddress) {
        addresses.removeAll { $0.id == address.id }
    }

    private func saveAddresses() {
        guard let data = try? JSONEncoder().encode(addresses) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private static func loadAddresses(from key: String) -> [SavedAddress] {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let addresses = try? JSONDecoder().decode([SavedAddress].self, from: data)
        else {
            return []
        }

        return addresses.filter { address in
            ShippingData.destination(city: address.city, district: address.district) != nil
        }
    }
}

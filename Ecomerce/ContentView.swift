//
//  ContentView.swift
//  Ecomerce
//
//  Created by Gustavo on 26/04/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var cart = CartStore()
    @StateObject private var favorites = FavoritesStore()
    @StateObject private var addressBook = AddressBookStore()

    var body: some View {
        TabView {
            NavigationStack {
                CatalogView()
            }
            .tabItem {
                Label("Tienda", systemImage: "bag")
            }

            NavigationStack {
                CartView()
            }
            .tabItem {
                Label("Carrito", systemImage: "cart")
            }
            .badge(cart.itemCount)

            NavigationStack {
                FavoritesView()
            }
            .tabItem {
                Label("Favoritos", systemImage: "heart")
            }
            .badge(favorites.count)

            NavigationStack {
                OrdersView()
            }
            .tabItem {
                Label("Pedidos", systemImage: "shippingbox")
            }

            NavigationStack {
                AccountView()
            }
            .tabItem {
                Label("Cuenta", systemImage: "person")
            }
        }
        .environmentObject(cart)
        .environmentObject(favorites)
        .environmentObject(addressBook)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

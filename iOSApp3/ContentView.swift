//
//  ContentView.swift
//  iOSApp3
//
//  Description:
//  Simple Fruit List App demonstrating three features:
//  1. Navigation (List → Detail view)
//  2. State management (@State and @AppStorage for favorites)
//  3. Local data persistence using UserDefaults
//

import SwiftUI

// MARK: - Model
// Represents a simple Fruit item
struct Fruit: Identifiable, Hashable {
    let id = UUID()                // Each fruit has a unique ID
    let name: String               // Display name
    let description: String        // Short description
}

// MARK: - ViewModel
// Handles saving/loading favorites using UserDefaults
class FruitViewModel: ObservableObject {
    @Published var fruits: [Fruit] = [
        Fruit(name: "Apple", description: "Sweet and crispy. Great for snacking."),
        Fruit(name: "Banana", description: "Rich in potassium and easy to digest."),
        Fruit(name: "Cherry", description: "Small, juicy and bright red fruit."),
        Fruit(name: "Mango", description: "Tropical fruit loved worldwide."),
        Fruit(name: "Orange", description: "Full of Vitamin C and refreshing!")
    ]
    
    // Store favorite fruit names persistently
    @AppStorage("favoriteFruits") private var favoriteNames: String = ""
    
    // Computed property: returns current favorites as a Set
    var favoriteSet: Set<String> {
        Set(favoriteNames.split(separator: ",").map(String.init))
    }
    
    // Check if a fruit is marked favorite
    func isFavorite(_ fruit: Fruit) -> Bool {
        favoriteSet.contains(fruit.name)
    }
    
    // Toggle favorite on/off and save to UserDefaults
    func toggleFavorite(_ fruit: Fruit) {
        var newSet = favoriteSet
        if newSet.contains(fruit.name) {
            newSet.remove(fruit.name)
        } else {
            newSet.insert(fruit.name)
        }
        favoriteNames = newSet.joined(separator: ",")
    }
}

// MARK: - Main Content View
struct ContentView: View {
    @StateObject private var viewModel = FruitViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.fruits) { fruit in
                    NavigationLink(destination: FruitDetailView(fruit: fruit, viewModel: viewModel)) {
                        HStack {
                            Text(fruit.name)
                                .font(.title3)
                            Spacer()
                            if viewModel.isFavorite(fruit) {
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.red)
                                    .accessibilityLabel("Favorite")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Fruit List 🍎")
            .toolbar {
                NavigationLink("Favorites") {
                    FavoritesView(viewModel: viewModel)
                }
            }
        }
    }
}

// MARK: - Detail View
struct FruitDetailView: View {
    let fruit: Fruit
    @ObservedObject var viewModel: FruitViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            Text(fruit.name)
                .font(.largeTitle)
                .bold()
            
            Text(fruit.description)
                .font(.body)
                .padding()
            
            Button(action: {
                withAnimation {
                    viewModel.toggleFavorite(fruit)
                }
            }) {
                HStack {
                    Image(systemName: viewModel.isFavorite(fruit) ? "heart.fill" : "heart")
                    Text(viewModel.isFavorite(fruit) ? "Remove from Favorites" : "Add to Favorites")
                }
                .padding()
                .background(viewModel.isFavorite(fruit) ? Color.red.opacity(0.2) : Color.blue.opacity(0.2))
                .cornerRadius(12)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle(fruit.name)
    }
}

// MARK: - Favorites View
struct FavoritesView: View {
    @ObservedObject var viewModel: FruitViewModel
    
    var body: some View {
        List {
            ForEach(viewModel.fruits.filter { viewModel.isFavorite($0) }) { fruit in
                Text(fruit.name)
            }
        }
        .navigationTitle("Your Favorites ❤️")
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
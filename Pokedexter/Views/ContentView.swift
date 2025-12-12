import SwiftUI

struct ContentView: View {
    @State private var pokemonList = Pokemon.samplePokemon
    @State private var searchText = ""
    @State private var showFavoritesOnly = false
    @State private var selectedType = "All"
    
    var filteredPokemon: [Pokemon] {
        var filtered = pokemonList
        
        if showFavoritesOnly {
            filtered = filtered.filter { $0.isFavorite }
        }
        
        if selectedType != "All" {
            filtered = filtered.filter { $0.type.contains(selectedType) }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.name.lowercased().contains(searchText.lowercased()) }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBarView(searchText: $searchText)
                
                FilterView(showFavoritesOnly: $showFavoritesOnly,
                          selectedType: $selectedType)
                
                PokemonListView(pokemonList: $pokemonList,
                               filteredPokemon: filteredPokemon)
            }
            .navigationTitle("PokéDexter")
            .padding()
        }
    }
}

struct SearchBarView: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search Pokémon...", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }
}

struct FilterView: View {
    @Binding var showFavoritesOnly: Bool
    @Binding var selectedType: String
    
    let pokemonTypes = ["All", "Fire", "Water", "Grass", "Electric", "Psychic", "Poison"]
    
    var body: some View {
        VStack {
            Toggle("Show Favorites Only", isOn: $showFavoritesOnly)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(pokemonTypes, id: \.self) { type in
                        TypeBadge(type: type, isSelected: selectedType == type)
                            .onTapGesture {
                                selectedType = type
                            }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct TypeBadge: View {
    let type: String
    let isSelected: Bool
    
    var typeColor: Color {
        switch type {
        case "Fire": return .red
        case "Water": return .blue
        case "Grass": return .green
        case "Electric": return .yellow
        case "Psychic": return .purple
        case "Poison": return .indigo
        default: return .gray
        }
    }
    
    var body: some View {
        Text(type)
            .font(.caption)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? typeColor : Color.gray.opacity(0.2))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(15)
    }
}

struct PokemonListView: View {
    @Binding var pokemonList: [Pokemon]
    let filteredPokemon: [Pokemon]
    
    var body: some View {
        List {
            ForEach(filteredPokemon) { pokemon in
                NavigationLink(destination: PokemonDetailView(pokemon: binding(for: pokemon))) {
                    PokemonRow(pokemon: pokemon)
                }
            }
        }
    }
    
    private func binding(for pokemon: Pokemon) -> Binding<Pokemon> {
        guard let index = pokemonList.firstIndex(where: { $0.id == pokemon.id }) else {
            fatalError("Pokemon not found")
        }
        return $pokemonList[index]
    }
}

struct PokemonRow: View {
    let pokemon: Pokemon
    
    var body: some View {
        HStack {
            AsyncImage(url: pokemon.imageURL) { image in
                image.resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                ProgressView()
            }
            .frame(width: 60, height: 60)
            
            VStack(alignment: .leading) {
                Text(pokemon.name)
                    .font(.headline)
                HStack {
                    ForEach(pokemon.type, id: \.self) { type in
                        Text(type)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: pokemon.isFavorite ? "star.fill" : "star")
                .foregroundColor(pokemon.isFavorite ? .yellow : .gray)
        }
        .padding(.vertical, 4)
    }
}

struct PokemonDetailView: View {
    @Binding var pokemon: Pokemon
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                AsyncImage(url: pokemon.imageURL) { image in
                    image.resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 200, height: 200)
                
                VStack(spacing: 10) {
                    Text(pokemon.name)
                        .font(.largeTitle)
                        .bold()
                    
                    HStack {
                        ForEach(pokemon.type, id: \.self) { type in
                            TypeBadge(type: type, isSelected: true)
                        }
                    }
                    
                    HStack {
                        VStack {
                            Text("Height")
                                .font(.caption)
                            Text("\(pokemon.height) dm")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        
                        VStack {
                            Text("Weight")
                                .font(.caption)
                            Text("\(pokemon.weight) hg")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Abilities:")
                            .font(.headline)
                        ForEach(pokemon.abilities, id: \.self) { ability in
                            Text("• \(ability)")
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle(pokemon.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    pokemon.isFavorite.toggle()
                }) {
                    Image(systemName: pokemon.isFavorite ? "star.fill" : "star")
                        .foregroundColor(pokemon.isFavorite ? .yellow : .gray)
                }
            }
        }
    }
}

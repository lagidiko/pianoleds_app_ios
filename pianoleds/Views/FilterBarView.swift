import SwiftUI

struct FilterBarView: View {
    @ObservedObject var viewModel: LibraryViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // Favorites filter
                FilterChip(
                    title: "Favorites",
                    icon: "heart.fill",
                    isSelected: viewModel.showFavoritesOnly,
                    action: {
                        viewModel.toggleFavoritesFilter()
                    }
                )
                
                // Genre filters
                ForEach(viewModel.genres, id: \.self) { genre in
                    FilterChip(
                        title: genre,
                        icon: "music.note",
                        isSelected: viewModel.selectedGenre == genre,
                        action: {
                            if viewModel.selectedGenre == genre {
                                viewModel.setGenreFilter(nil)
                            } else {
                                viewModel.setGenreFilter(genre)
                            }
                        }
                    )
                }
                
                // Difficulty filters
                ForEach(viewModel.difficulties, id: \.self) { difficulty in
                    FilterChip(
                        title: difficulty,
                        icon: "chart.bar",
                        isSelected: viewModel.selectedDifficulty == difficulty,
                        action: {
                            if viewModel.selectedDifficulty == difficulty {
                                viewModel.setDifficultyFilter(nil)
                            } else {
                                viewModel.setDifficultyFilter(difficulty)
                            }
                        }
                    )
                }
                
                // Clear all button
                if viewModel.selectedGenre != nil || viewModel.selectedDifficulty != nil || viewModel.showFavoritesOnly {
                    Button(action: {
                        viewModel.clearFilters()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark.circle.fill")
                            Text("Clear")
                        }
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.red.opacity(0.8))
                        .cornerRadius(16)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color.black.opacity(0.3))
    }
}

struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .black : .white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.white : Color.gray.opacity(0.3))
            .cornerRadius(16)
        }
    }
}

#Preview {
    FilterBarView(viewModel: LibraryViewModel())
        .background(Color.black)
}


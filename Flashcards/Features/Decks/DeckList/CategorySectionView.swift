//
//  CategorySectionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct CategorySectionView: View {
    let title: String
    let decks: [Deck]
    let onEditDeck: (Deck) -> Void
    let onDeleteDeck: (Deck) -> Void
    
    var onRename: (() -> Void)?
    var onDelete: (() -> Void)?
    
    private var hasActions: Bool {
        onRename != nil || onDelete != nil
    }
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.title3.bold())
                
                Spacer()
                
                if hasActions {
                    Menu {
                        if let onRename {
                            Button("Rename", systemImage: "pencil") {
                                onRename()
                            }
                        }
                        
                        if let onDelete {
                            Divider()
                            
                            Button(role: .destructive) {
                                onDelete()
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 32, height: 32)
                            .contentShape(Rectangle())
                    }
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(decks) { deck in
                        NavigationLink {
                            DeckView(deck: deck)
                        } label: {
                            DeckPreviewView(deck: deck)
                                .frame(width: 180)
                        }
                        .buttonStyle(.plain)
                        .transition(
                            .asymmetric(
                                insertion: .identity,
                                removal: .scale(scale: 0.92)
                                    .combined(with: .opacity)
                            )
                        )
                        .contextMenu {
                            Button {
                                onEditDeck(deck)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }

                            Divider()

                            Button(role: .destructive) {
                                onDeleteDeck(deck)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .animation(
                    DeckAnimation.removal,
                    value: decks.map(\.id)
                )
            }
            .scrollClipDisabled()
        }
    }

}





#Preview {
    let category = PreviewSampleData.shared.categories.first!
    
    NavigationStack {
        CategorySectionView(
            title: category.name,
            decks: category.decks,
            onEditDeck: { _ in },
            onDeleteDeck: { _ in },
            onRename: {},
            onDelete: {}
        )
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}

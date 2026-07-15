//
//  CategoryActionsModifier.swift
//  Flashcards
//
//  Created by Denis Svintkov on 14.07.2026.
//

import SwiftUI
import SwiftData

enum CategoryAction: Identifiable {
    case rename(Category)
    case delete(Category)

    var id: String {
        switch self {
        case .rename(let category):
            "rename-\(category.id)"
            
        case .delete(let category):
            "delete-\(category.id)"
        }
    }

    var category: Category {
        switch self {
        case .rename(let category),
             .delete(let category):
            category
        }
    }
}



extension View {
    func categoryActions(
        action: Binding<CategoryAction?>,
        categories: [Category]
    ) -> some View {
        modifier(
            CategoryActionsModifier(
                action: action,
                categories: categories
            )
        )
    }
}



private struct CategoryActionsModifier: ViewModifier {
    @Environment(\.modelContext) private var modelContext

    @Binding var action: CategoryAction?
    let categories: [Category]

    @State private var categoryName = ""
    @State private var errorMessage: String?

    func body(content: Content) -> some View {
        content
            .onChange(of: action?.id) {
                prepareAction()
            }
            .alert(
                actionTitle,
                isPresented: isActionPresented,
                presenting: action
            ) { action in
                actionButtons(for: action)
            } message: { action in
                actionMessage(for: action)
            }
            .alert(
                "Couldn’t Complete Action",
                isPresented: isErrorPresented
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
    }
    
}



// MARK: - Alert Content
private extension CategoryActionsModifier {
    
    @ViewBuilder
    func actionButtons(for action: CategoryAction) -> some View {
        switch action {
        case .rename(let category):
            TextField("Category name", text: $categoryName)

            Button("Cancel", role: .cancel) {}

            Button("Save") {
                rename(category)
            }
            .disabled(!canRename(category))

        case .delete(let category):
            Button("Cancel", role: .cancel) {}

            Button("Delete", role: .destructive) {
                delete(category)
            }
        }
    }

    @ViewBuilder
    func actionMessage(for action: CategoryAction) -> some View {
        switch action {
        case .rename:
            Text("Enter a new category name.")

        case .delete(let category):
            if category.decks.isEmpty {
                Text(
                    "The category “\(category.name)” "
                    + "will be permanently deleted."
                )
            } else {
                Text(
                    "The category “\(category.name)” and its "
                    + "\(category.decks.count) decks will be permanently deleted."
                )
            }
        }
    }
    
}


// MARK: - Show States
private extension CategoryActionsModifier {
    
    var actionTitle: String {
        switch action {
        case .rename:
            "Rename Category"
        case .delete:
            "Delete Category?"
        case nil:
            ""
        }
    }

    var isActionPresented: Binding<Bool> {
        Binding(
            get: {
                action != nil
            },
            set: { isPresented in
                if !isPresented {
                    action = nil
                }
            }
        )
    }

    var isErrorPresented: Binding<Bool> {
        Binding(
            get: {
                errorMessage != nil
            },
            set: { isPresented in
                if !isPresented {
                    errorMessage = nil
                }
            }
        )
    }

    func prepareAction() {
        guard case .rename(let category) = action else { return }
        
        categoryName = category.name
    }

    func canRename(_ category: Category) -> Bool {
        let cleanName = categoryName.trimmingCharacters(in: .whitespacesAndNewlines)

        return !cleanName.isEmpty && cleanName != category.name
    }
    
}



// MARK: - Data Changing Metods
private extension CategoryActionsModifier {
    
    func rename(_ category: Category) {
        let cleanName = categoryName.trimmingCharacters(in: .whitespacesAndNewlines)

        let duplicateExists = categories.contains {
            $0.id != category.id &&
            $0.name.localizedCaseInsensitiveCompare(cleanName) == .orderedSame
        }

        guard !duplicateExists else {
            presentError("A category with this name already exists.")
            return
        }

        let previousName = category.name
        category.name = cleanName

        do {
            try modelContext.save()
            action = nil
        } catch {
            category.name = previousName
            presentError("Couldn’t rename the category. Please try again.")
        }
    }

    func delete(_ category: Category) {
        let cards = category.decks.flatMap(\.cards)
        let affectedTags = cards.flatMap(\.tags)

        for card in cards {
            card.tags.removeAll()
        }

        Tag.deleteOrphans(among: affectedTags, from: modelContext)
        modelContext.delete(category)

        do {
            try modelContext.save()
            action = nil
        } catch {
            modelContext.rollback()
            presentError("Couldn’t delete the category. Please try again.")
        }
    }

    func presentError(_ message: String) {
        action = nil

        Task { @MainActor in
            await Task.yield() // Сначала закрывается alert действия, а затем показывается alert ошибки
            errorMessage = message
        }
    }
}


//
//  TagSelector.swift
//  Flashcards
//
//  Created by Denis Svintkov on 15.07.2026.
//

import SwiftUI

struct TagSelector: View {
    
    // MARK: - Private Constants
    private enum Constants {
        /// Roughly three rows of tags at the default Dynamic Type size.
        static let collapsedHeight: CGFloat = 115
        static let heightComparisonTolerance: CGFloat = 1
        static let contentSpacing: CGFloat = 8
    }
    
    
    // MARK: - Properties
    let tags: [Tag]
    
    @Binding var selectedTagIDs: Set<UUID>
    @Binding var pendingTagNames: [String]
    
    @State private var tagName = ""
    @State private var contentHeight: CGFloat = 0
    @State private var isExpanded = false
    
    private var canAddTag: Bool {
        let normalizedName = Tag.normalizedName(for: tagName)
        guard !normalizedName.isEmpty else { return false }
        
        let isPending = pendingTagNames.contains {
            Tag.normalizedName(for: $0) == normalizedName
        }
        let isSelected = tags.contains {
            $0.normalizedName == normalizedName
            && selectedTagIDs.contains($0.id)
        }
        
        return !isPending && !isSelected
    }
    
    private var selectedTags: [Tag] {
        tags.filter { selectedTagIDs.contains($0.id) }
    }
    
    private var availableTags: [Tag] {
        tags.filter { !selectedTagIDs.contains($0.id) }
    }
    
    private var contentOverflows: Bool {
        contentHeight > Constants.collapsedHeight
            + Constants.heightComparisonTolerance
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.contentSpacing) {
            tagInput
            tagContent
        }
        .padding(.vertical, 4)
    }
    
    
    // MARK: - UI Elements
    private var tagInput: some View {
        HStack {
            TextField("Tag name", text: $tagName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit(addTag)
            
            Button(action: addTag) {
                Image(systemName: "plus.circle.fill")
                    .imageScale(.large)
            }
            .buttonStyle(.plain)
            .disabled(!canAddTag)
        }
    }
    
    @ViewBuilder
    private var tagContent: some View {
        if tags.isEmpty && pendingTagNames.isEmpty {
            ContentUnavailableView(
                "No Tags",
                systemImage: "tag",
                description: Text("Add the first tag for this card.")
            )
        } else {
            VStack(spacing: Constants.contentSpacing) {
                tagFlow
                expansionButton
            }
        }
    }
    
    private var tagFlow: some View {
        FlowLayout {
            ForEach(selectedTags) { tag in
                TagChip(name: tag.name, isSelected: true) {
                    selectedTagIDs.remove(tag.id)
                }
            }
            
            ForEach(pendingTagNames, id: \.self) { name in
                TagChip(name: name, isSelected: true) {
                    removePendingTag(named: name)
                }
            }
            
            ForEach(availableTags) { tag in
                TagChip(name: tag.name, isSelected: false) {
                    selectedTagIDs.insert(tag.id)
                }
            }
        }
        .animation(.snappy, value: selectedTagIDs)
        .animation(.snappy, value: pendingTagNames)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            contentHeight = height
        }
        .frame(
            maxHeight: isExpanded ? nil : Constants.collapsedHeight,
            alignment: .top
        )
        .clipped()
    }
    
    @ViewBuilder
    private var expansionButton: some View {
        if contentOverflows {
            Button {
                withAnimation(.snappy) {
                    isExpanded.toggle()
                }
            } label: {
                Label(
                    isExpanded ? "Less" : "More",
                    systemImage: isExpanded ? "chevron.up" : "chevron.down"
                )
                .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.tint)
        }
    }
    
    
    // MARK: - Private Methods
    private func addTag() {
        guard canAddTag else { return }
        
        let cleanName = Tag.displayName(for: tagName)
        let normalizedName = Tag.normalizedName(for: cleanName)
        
        if let storedTag = tags.first(where: {
            $0.normalizedName == normalizedName
        }) {
            selectedTagIDs.insert(storedTag.id)
        } else {
            pendingTagNames.append(cleanName)
        }
        
        tagName = ""
    }
    
    private func removePendingTag(named name: String) {
        pendingTagNames.removeAll {
            Tag.normalizedName(for: $0) == Tag.normalizedName(for: name)
        }
    }
    
}





#Preview {
    @Previewable @State var selectedTagIDs = Set<UUID>()
    @Previewable @State var pendingTagNames: [String] = []
    
    Form {
        Section("Details") {
            TagSelector(
                tags: Tag.sampleData,
                selectedTagIDs: $selectedTagIDs,
                pendingTagNames: $pendingTagNames
            )
        }
    }
}

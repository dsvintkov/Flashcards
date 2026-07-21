//
//  IntervalSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 17.07.2026.
//

import SwiftUI

struct IntervalSettingsView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let modalScreenHeight: CGFloat = 300
    }
    
    
    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings

    @State private var intervalEditorRoute: IntervalEditorRoute?
    
    
    // MARK: - Body
    var body: some View {
        @Bindable var settings = settings
        
        Form {
            Section {
                Stepper(
                    value: $settings.repetitionStageCount,
                    in: AppSettingsStore.repetitionStageCountRange
                ) {
                    LabeledContent(
                        "Repetition Stages",
                        value: settings.repetitionStageCount.formatted()
                    )
                }
            } footer: {
                Text("You can use between 5 and 7 stages")
            }
            
            Section {
                ForEach(0..<settings.repetitionStageCount, id: \.self) { index in
                    Button {
                        intervalEditorRoute = IntervalEditorRoute(index: index)
                    } label: {
                        RepetitionRow(index: index)
                    }
                    .foregroundStyle(.primary)
                }
            } footer: {
                Text(
                    "Each interval is counted after a successful response"
                )
            }
        }
        .navigationTitle("Intervals")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $intervalEditorRoute) { route in
            IntervalEditorView(
                index: route.index,
                initialIntervalInMinutes: settings.intervalsInMinutes[route.index]
            ) { intervalInMinutes in
                settings.intervalsInMinutes[route.index] = intervalInMinutes
            }
            .presentationDetents([.height(Constants.modalScreenHeight)])
            .presentationDragIndicator(.visible)
        }
    }

}



private struct IntervalEditorRoute: Identifiable {
    let index: Int

    var id: Int { index }
}





#Preview {
    NavigationStack {
        IntervalSettingsView()
            .environment(AppSettingsStore())
    }
}

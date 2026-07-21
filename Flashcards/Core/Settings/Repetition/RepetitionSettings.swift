//
//  RepetitionSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct RepetitionSettings: Codable, Equatable {
    var stageCount: Int
    var intervalsInMinutes: [Int]


    // MARK: - Initialization
    init(
        stageCount: Int = Rules.stageCount.defaultValue,
        intervalsInMinutes: [Int] = Rules.defaultIntervalsInMinutes
    ) {
        self.stageCount = Rules.stageCount.clamp(stageCount)
        self.intervalsInMinutes = Self.normalizedIntervals(intervalsInMinutes)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        let stageCount = try container.decodeIfPresent(
            Int.self,
            forKey: .stageCount
        ) ?? Rules.stageCount.defaultValue

        let intervals = try container.decodeIfPresent(
            [Int].self,
            forKey: .intervalsInMinutes
        ) ?? Rules.defaultIntervalsInMinutes

        self.init(
            stageCount: stageCount,
            intervalsInMinutes: intervals
        )
    }


    // MARK: - Validation
    private static func normalizedIntervals(_ intervals: [Int]) -> [Int] {
        guard intervals.count == Rules.stages.count else {
            return Rules.defaultIntervalsInMinutes
        }

        return zip(intervals, Rules.stages).map { interval, rules in
            let clampedInterval = rules.clamp(interval)

            return rules.values.min {
                abs($0 - clampedInterval) < abs($1 - clampedInterval)
            } ?? rules.defaultValue
        }
    }
}



extension RepetitionSettings {
    enum Rules {
        static let stageCount = IntSettingRules(
            range: 5...7,
            step: 1,
            defaultValue: 7
        )

        static let stages = [
            IntSettingRules(
                range: 10...60,
                step: 10,
                defaultValue: 20
            ),
            IntSettingRules(
                range: 60...240,
                step: 60,
                defaultValue: 120
            ),
            IntSettingRules(
                range: 300...480,
                step: 60,
                defaultValue: 480
            ),
            IntSettingRules(
                range: 960...1_440,
                step: 60,
                defaultValue: 1_440
            ),
            IntSettingRules(
                range: 2_880...4_320,
                step: 1_440,
                defaultValue: 4_320
            ),
            IntSettingRules(
                range: 5_760...10_080,
                step: 1_440,
                defaultValue: 10_080
            ),
            IntSettingRules(
                range: 20_160...43_200,
                step: 1_440,
                defaultValue: 30_240
            )
        ]

        static var defaultIntervalsInMinutes: [Int] {
            stages.map(\.defaultValue)
        }
    }
}

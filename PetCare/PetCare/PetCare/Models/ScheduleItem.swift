//
//  ScheduleItem.swift
//  One row on the Upcoming Care Schedule screen.
//  It is built from Vaccination and Grooming records (not stored in Firestore).
//  Syllabus: enum, switch with range matching, closures ($0, trailing closure),
//            static function, for-in loop.
//

import Foundation

enum CareKind: String {
    case vaccination = "Vaccination"
    case grooming = "Grooming"

    var iconName: String {
        switch self {
        case .vaccination: return "syringe.fill"
        case .grooming: return "scissors"
        }
    }
}

struct ScheduleItem: Identifiable, CareRecord {
    let id: String
    let petID: String
    let petName: String
    let careTitle: String
    let kind: CareKind
    let dueDate: Date

    // Switch with RANGE MATCHING to create a friendly status message.
    var statusText: String {
        let days = daysUntilDue
        switch days {
        case ..<0:
            return "Overdue by \(-days) day(s)"
        case 0:
            return "Due today"
        case 1:
            return "Due tomorrow"
        case 2...7:
            return "Due in \(days) days"
        default:
            return "In \(days) days"
        }
    }

    // Combines both record types into one list sorted by due date.
    static func buildSchedule(pets: [Pet],
                              vaccinations: [Vaccination],
                              groomings: [Grooming]) -> [ScheduleItem] {
        var items: [ScheduleItem] = []

        for record in vaccinations {
            items.append(ScheduleItem(id: "vac-\(record.id ?? UUID().uuidString)",
                                      petID: record.petID,
                                      petName: petName(for: record.petID, in: pets),
                                      careTitle: record.vaccineName,
                                      kind: .vaccination,
                                      dueDate: record.nextDueDate))
        }

        for record in groomings {
            items.append(ScheduleItem(id: "groom-\(record.id ?? UUID().uuidString)",
                                      petID: record.petID,
                                      petName: petName(for: record.petID, in: pets),
                                      careTitle: record.groomingType,
                                      kind: .grooming,
                                      dueDate: record.nextGroomingDate))
        }

        // Trailing closure + shorthand argument names ($0, $1)
        return items.sorted { $0.dueDate < $1.dueDate }
    }

    private static func petName(for petID: String, in pets: [Pet]) -> String {
        pets.first(where: { $0.id == petID })?.name ?? "Unknown Pet"
    }
}

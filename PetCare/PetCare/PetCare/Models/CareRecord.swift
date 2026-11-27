//
//  CareRecord.swift
//  A protocol shared by Vaccination, Grooming and ScheduleItem.
//  Syllabus: protocol definition, protocol extension, conformance,
//            static functions (type methods).
//

import Foundation

// Protocol = a blueprint. Any type that conforms MUST provide these properties.
protocol CareRecord {
    var petID: String { get }
    var careTitle: String { get }
    var dueDate: Date { get }
}

// Protocol extension: every CareRecord gets these computed properties for free.
extension CareRecord {
    var daysUntilDue: Int {
        DateHelper.daysFromToday(to: dueDate)
    }

    var isOverdue: Bool {
        daysUntilDue < 0
    }
}

// Small helper for dates. An enum with no cases is just a namespace for static functions.
enum DateHelper {
    static func daysFromToday(to date: Date) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: date)
        return calendar.dateComponents([.day], from: today, to: target).day ?? 0  // nil-coalescing
    }

    static func shortDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }
}

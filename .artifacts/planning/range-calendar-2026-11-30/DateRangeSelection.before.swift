//
//  DateRangeSelection.swift
//  
//
//  Created by Victor Cantu on 7/9/23.
//

import Foundation

public enum DateRangeSelection: String, Payloadable, CaseIterable {
        
    case custome
    case today
    case yesterday
    case thisWeek
    case lastWeek
    case lastSevenDays
    case thisByWeekly
    case lastByWeekly
    case lastFiveteenDays
    case thisMonthly
    case lastMonth
    case lastThirtydays
    //    case thisBymester
    //    case lastSixtydays
    case thisSixmenster
    case lastSixmenster
    case lastSixMonth
    case thisYear
    case lastYear
    case last360Days

    public var description: String {
        switch self {
        case .custome:
            return "Fecha Manual"
        case .today:
            return "Hoy"
        case .yesterday:
            return "Ayer"
        case .thisWeek:
            return "Esta Semana"
        case .lastWeek:
            return "Semana Pasada"
        case .lastSevenDays:
            return "Ultimos Siete Días"
        case .thisByWeekly:
            return "Esta Quincena"
        case .lastByWeekly:
            return "Quincena pasada"
        case .lastFiveteenDays:
            return "Ultimos Quince Días"
        case .thisMonthly:
            return "Este Mes"
        case .lastMonth:
            return "Mes Pasado"
        case .lastThirtydays:
            return "Ultimos 30 Días"
    //        case .thisBymester:
    //            return "Este Bimestre"
    //        case .lastSixtydays:
    //            return "Ultimos 60 dias"
        case .thisSixmenster:
            return "Este Semestre"
        case .lastSixmenster:
            return "Pasado Semestre"
        case .lastSixMonth:
            return "Ultimos 6 meses"
        case .thisYear:
            return "Este Año"
        case .lastYear:
            return "Año Pasado"
        case .last360Days:
            return "Ultimos 365 dias"
        }
    }

    public var range: DateRange? {
        
        let uts = Date().timeIntervalSince1970
        
        let date = Date(timeIntervalSince1970: uts)
        
        var components = DateComponents()
        
        switch self {
        case .custome:
            return nil
        case .today:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
        case .yesterday:
            
            components.day = date.day - 1
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .thisWeek:
            
            /// 0 is Sunday
            let weekday = date.weekday
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            print("weekday \(weekday)")
            print((60 * 60 * 24 * weekday))
            
            let startAt = endAt - (60 * 60 * 24 * weekday).toInt64 - 86340
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastWeek:
            
            /// 0 is Sunday
            let weekday = date.weekday
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let today = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let endAt = today - (60 * 60 * 24 * (weekday + 1)).toInt64
            
            let startAt = endAt - (60 * 60 * 24 * 7).toInt64 + 60
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastSevenDays:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let startAt = endAt - (60 * 60 * 24 * 6).toInt64 - 86340
            
            return .init(startAt: startAt , endAt: endAt)
            
        case .thisByWeekly:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            if date.day > 15 {
                components.day = 15
            }
            else {
                components.day = 1
            }
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastByWeekly:
            
            var day = date.day
            
            var month = date.month
            
            var year = date.year
            
            if day > 15 {
                day = 15
            }
            else{
                day = 30
                if  month > 1 {
                    month -= 1
                }
                else {
                    month = 12
                    year -= 1
                }
            }
            
            components.day = day
            components.month = month
            components.year = year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let startAt = endAt - (60 * 60 * 24 * 15).toInt64 - 86340
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastFiveteenDays:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let startAt = endAt - (60 * 60 * 24 * 15).toInt64 - 86340
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .thisMonthly:
            
            components.day = 1
            components.month = date.month
            components.year = date.year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastMonth:
            
            let day = 1
            
            var month = date.month
            
            var year = date.year
            
            if month > 1 {
                month -= 1
            }
            else {
                month = 12
                year -= 1
            }
            
            let lastDay = daysInMonth(month: month, year: year)
            
            components.day = day
            components.month = month
            components.year = year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            components.day = lastDay
            components.month = month
            components.year = year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
            
        case .lastThirtydays:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let startAt = endAt - (60 * 60 * 24 * 30).toInt64 - 86340
            
            return .init(startAt: startAt, endAt: endAt)
          /*
        case .thisBymester:
            
        case .lastSixtydays:
            */
        case .thisSixmenster:
            
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let day = 1
            
            var month = date.month
            
            let year = date.year
            
            if month > 6 {
                month = 7
            }
            else {
                month = 1
            }
            
            components.day = day
            components.month = month
            components.year = year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastSixmenster:
            
            var month = date.month
            
            var year = date.year
            
            if month > 6 {
                month = 6
            }
            else {
                month = 12
                year -= 1
            }
            
            let day = daysInMonth(month: month, year: year)
            
            components.day = day
            components.month = month
            components.year = year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            if month == 6 {
                month = 1
            }
            /// month == 12
            else {
                month = 12
            }
            
            components.day = 1
            components.month = month
            components.year = year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .lastSixMonth:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            let startAt = endAt - (60 * 60 * 24 * 30 * 6).toInt64 - 86340
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .thisYear:
            
            components.day = date.day
            components.month = date.month
            components.year = date.year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            components.day = 1
            components.month = 1
            components.year = date.year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
        case .lastYear:
            
            let year = date.year - 1
            
            components.day = 31
            components.month = 12
            components.year = year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            components.day = 1
            components.month = 1
            components.year = year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
            
        case .last360Days:
            
            var year = date.year
            
            components.day = date.day
            components.month = date.month
            components.year = year
            
            components.hour = 23
            components.minute = 59
            components.second = 59
            
            guard let endAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            year -= 1
            
            components.day = date.day
            components.month = date.month
            components.year = year
            
            components.hour = 0
            components.minute = 0
            components.second = 0
            
            guard let startAt = Calendar.current.date(from: components)?.uts else {
                return nil
            }
            
            return .init(startAt: startAt, endAt: endAt)
        }
        
    }

    public struct DateRange: Payloadable {
        public var startAt: Int64
        public var endAt: Int64
        public init(
            startAt: Int64,
            endAt: Int64
        ) {
            self.startAt = startAt
            self.endAt = endAt
        }
    }

}

func daysInMonth(month: Int, year: Int) -> Int{
    let dateComponents = DateComponents(year: year, month: month)
    let calendar = Calendar.current
    let date = calendar.date(from: dateComponents)!
    
    let range = calendar.range(of: .day, in: .month, for: date)!
    let numDays = range.count
    return numDays
}

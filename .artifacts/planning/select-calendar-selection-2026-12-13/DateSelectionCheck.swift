import Foundation
extension String { func explode(_ separator: String) -> [String] { components(separatedBy: separator) } }
extension Double { var value: Double { self } }
enum DateRangeSelection {
public static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Monterrey") ?? TimeZone(secondsFromGMT: -21600)!
        return calendar
    }
}
struct Grid {
    let year: Int
    let month: Int
    let count: Int
    let firstWeekday: Int
    let monthName: String
}
class Picker {
    let calendar = DateRangeSelection.calendar
    let now: Date
    var selectedDateStamp: String
    var year = 0, month = 0, day = 0, realYear = 0, realMonth = 0, realDay = 0
    var currentMonthName = ""
    var highPriority = false
    var grid: Grid!
    var callback: (String, Double, Bool) -> Void = { _, _, _ in }
    init(now: Date, stamp: String) {
        self.now = now
        self.selectedDateStamp = stamp
        initialize()
    }
    func initialize() {
        let today = calendar.dateComponents([.year, .month, .day], from: now)
        self.realDay = today.day!
        self.realMonth = today.month!
        self.realYear = today.year!
        self.day = self.realDay
        self.month = self.realMonth
        self.year = self.realYear

        let parts = selectedDateStamp.explode("/")
        if parts.count == 3,
           let _year = Int(parts[0]),
           let _month = Int(parts[1]),
           let _day = Int(parts[2]),
           let date = calendar.date(from: DateComponents(year: _year, month: _month, day: _day)),
           calendar.component(.year, from: date) == _year,
           calendar.component(.month, from: date) == _month,
           calendar.component(.day, from: date) == _day {
            self.day = _day
            self.month = _month
            self.year = _year
        }
        

        drawCalendar()
    }
func changeCalandarMonth(add: Bool){

        guard let displayedMonth = calendar.date(from: DateComponents(year: self.year, month: self.month, day: 1)),
              let nextMonth = calendar.date(byAdding: .month, value: add ? 1 : -1, to: displayedMonth),
              let thisMonth = calendar.dateInterval(of: .month, for: now)?.start else {
            return
        }

        // Do not navigate back before the current business month.
        if !add && nextMonth < thisMonth {
            return
        }

        self.month = calendar.component(.month, from: nextMonth)
        self.year = calendar.component(.year, from: nextMonth)

        drawCalendar()
        
    }
func getDateName(day: Int) -> String {
        
        var comps = DateComponents()
        comps.day = day
        comps.month = self.month
        comps.year = self.year
        
        guard let date = calendar.date(from: comps) else {
            return "N/A"
        }

        let names = ["Domingo", "Lunes", "Martes", "Miercoles", "Jueves", "Viernes", "Sabado"]
        return names[calendar.component(.weekday, from: date) - 1]
    }
    func drawCalendar() {
        let displayedYear = self.year
        let displayedMonth = self.month
        let comps = DateComponents(year: displayedYear, month: displayedMonth, day: 1)

        guard let date = calendar.date(from: comps),
              let range = calendar.range(of: .day, in: .month, for: date) else {
            return
        }

        let monthNames = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
        currentMonthName = monthNames[calendar.component(.month, from: date) - 1]
        let numberOfDay = range.count
        

        grid = Grid(year: displayedYear, month: displayedMonth, count: numberOfDay,
                    firstWeekday: calendar.component(.weekday, from: date) - 1, monthName: currentMonthName)
    }
    func selectionFromDisplayedGrid(hour _hour: Int = 16, minute _min: Int = 0) -> (Int) -> Void {
        let displayedYear = grid.year
        let displayedMonth = grid.month
        return { cday in
                        self.day = cday
                        
                        let _dateComponents = DateComponents(
                            year: displayedYear,
                            month: displayedMonth,
                            day: cday,
                            hour: _hour,
                            minute: _min
                        )
                        
                        // Interpret the entered time in Skyline's business timezone.
                        let _calendar = self.calendar

                        let _td = _calendar.date(from: _dateComponents)!
                        
                        self.callback(
                            "\(displayedYear)/\(displayedMonth)/\(cday)",
                            _td.timeIntervalSince1970.value,
                            self.highPriority
                        )

        }
    }
}
let iso = ISO8601DateFormatter()
func utc(_ value: String) -> Date { iso.date(from: value)! }
var checks = 0
func check(_ value: Bool, _ message: String) {
    precondition(value, message)
    checks += 1
}
let now = utc("2026-12-13T18:00:00Z")
let picker = Picker(now: now, stamp: "2026/12/17")
check(picker.grid.year == 2026 && picker.grid.month == 12 && picker.grid.monthName == "Diciembre", "December header")
check(picker.grid.count == 31 && picker.grid.firstWeekday == 2, "December 2026 grid geometry")
check(picker.getDateName(day: 17) == "Jueves", "December 17 2026 is Thursday")
var returned: (String, Double, Bool)?
picker.callback = { returned = ($0, $1, $2) }
picker.highPriority = true
let decemberSelection = picker.selectionFromDisplayedGrid()
decemberSelection(17)
check(returned?.0 == "2026/12/17" && returned?.1 == utc("2026-12-17T22:00:00Z").timeIntervalSince1970 && returned?.2 == true, "December 17 exact callback")
picker.changeCalandarMonth(add: true)
check(picker.year == 2027 && picker.month == 1 && picker.grid.monthName == "Enero", "December -> January")
picker.changeCalandarMonth(add: true)
check(picker.year == 2027 && picker.month == 2 && picker.grid.monthName == "Febrero" && picker.grid.count == 28, "January -> February")
// A retained December cell must return December even if mutable state later shows February.
decemberSelection(17)
check(returned?.0 == "2026/12/17" && returned?.1 == utc("2026-12-17T22:00:00Z").timeIntervalSince1970, "Cell callback retains its displayed date")
picker.changeCalandarMonth(add: false)
check(picker.year == 2027 && picker.month == 1, "February -> January")
picker.changeCalandarMonth(add: false)
check(picker.year == 2026 && picker.month == 12, "January -> December")
picker.changeCalandarMonth(add: false)
check(picker.year == 2026 && picker.month == 12, "Cannot navigate before current month")
for index in 1...48 {
    picker.changeCalandarMonth(add: true)
    let absoluteMonth = 11 + index
    check(picker.year == 2026 + absoluteMonth / 12 && picker.month == absoluteMonth % 12 + 1, "Normalized forward month \(index)")
}
for index in (0..<48).reversed() {
    picker.changeCalandarMonth(add: false)
    let absoluteMonth = 11 + index
    check(picker.year == 2026 + absoluteMonth / 12 && picker.month == absoluteMonth % 12 + 1, "Normalized backward month \(index)")
}
let november = Picker(now: utc("2026-11-01T18:00:00Z"), stamp: "2026/11/17")
november.changeCalandarMonth(add: true)
check(november.year == 2026 && november.month == 12 && november.grid.monthName == "Diciembre", "November -> December stays in same year")
let leap = Picker(now: now, stamp: "2028/2/29")
check(leap.day == 29 && leap.grid.count == 29 && leap.getDateName(day: 29) == "Martes", "Leap February")
for invalid in ["", "invalid", "2026/0/17", "2026/13/17", "2026/14/17", "2026/2/30", "2026/12/0"] {
    let restored = Picker(now: now, stamp: invalid)
    check(restored.year == 2026 && restored.month == 12 && restored.day == 13, "Invalid stamp falls back to business today")
}
let midnight = Picker(now: utc("2027-01-01T02:00:00Z"), stamp: "")
check(midnight.realYear == 2026 && midnight.realMonth == 12 && midnight.realDay == 31, "Today uses Monterrey before local midnight")
let startOfYear = Picker(now: utc("2027-01-01T06:00:00Z"), stamp: "")
check(startOfYear.realYear == 2027 && startOfYear.realMonth == 1 && startOfYear.realDay == 1, "Today uses Monterrey after local midnight")
let expectedNames = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
let expectedDays = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
for month in 1...12 {
    let restored = Picker(now: now, stamp: "2027/\(month)/17")
    check(restored.grid.month == month && restored.grid.year == 2027 && restored.grid.monthName == expectedNames[month - 1] && restored.grid.count == expectedDays[month - 1], "Restored month/grid matches stamp")
    var result: (String, Double)?
    restored.callback = { stamp, seconds, _ in result = (stamp, seconds) }
    restored.selectionFromDisplayedGrid()(17)
    let date = Date(timeIntervalSince1970: result!.1)
    let parts = restored.calendar.dateComponents([.year, .month, .day, .hour], from: date)
    check(result?.0 == "2027/\(month)/17" && parts.year == 2027 && parts.month == month && parts.day == 17 && parts.hour == 16, "Selected month/stamp/instant agrees")
}
print("PASS: \(checks) selection/navigation checks; runtime zone \(TimeZone.current.identifier)")

import Foundation

enum DateRangeSelection {
    public static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Monterrey") ?? TimeZone(secondsFromGMT: -21600)!
        return calendar
    }
}

func selectedTimestamp(year: Int, month: Int, cday: Int, _hour: Int, _min: Int) -> TimeInterval {
                        let _dateComponents = DateComponents(
                            year: year,
                            month: month,
                            day: cday,
                            hour: _hour,
                            minute: _min
                        )
                        
                        // Interpret the entered time in Skyline's business timezone.
                        let _calendar = DateRangeSelection.calendar
                        
                        let _td = _calendar.date(from: _dateComponents)!
                        

    return _td.timeIntervalSince1970
}

let fixtures: [(Int, Int, Int, Int, Int, String)] = [
    (2026, 12, 13, 16, 0, "2026-12-13T22:00:00Z"),
    (2026, 12, 13, 0, 0, "2026-12-13T06:00:00Z"),
    (2026, 12, 31, 23, 59, "2027-01-01T05:59:00Z"),
    (2028, 2, 29, 0, 0, "2028-02-29T06:00:00Z"),
    (2026, 7, 1, 16, 30, "2026-07-01T22:30:00Z"),
    (2022, 7, 1, 16, 0, "2022-07-01T21:00:00Z")
]
let formatter = ISO8601DateFormatter()
for (year, month, day, hour, minute, expectedUTC) in fixtures {
    let stamp = selectedTimestamp(year: year, month: month, cday: day, _hour: hour, _min: minute)
    let expected = formatter.date(from: expectedUTC)!.timeIntervalSince1970
    precondition(stamp == expected, "Wrong UTC instant for \(expectedUTC): \(stamp)")
    let parts = DateRangeSelection.calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: Date(timeIntervalSince1970: stamp))
    precondition(parts.year == year && parts.month == month && parts.day == day && parts.hour == hour && parts.minute == minute && parts.second == 0, "Wall-time round trip failed")
}
let currentCalendar = Calendar.current
if currentCalendar.timeZone.secondsFromGMT() == 0 {
    let oldDate = currentCalendar.date(from: DateComponents(year: 2026, month: 12, day: 13, hour: 16, minute: 0))!
    let newStamp = selectedTimestamp(year: 2026, month: 12, cday: 13, _hour: 16, _min: 0)
    precondition(newStamp - oldDate.timeIntervalSince1970 == 21600, "UTC negative control did not reproduce the six-hour error")
    print("PASS: previous UTC-calendar conversion reproduces six-hour error")
}
print("PASS: \(fixtures.count) epoch and wall-time cases; runtime zone \(TimeZone.current.identifier)")

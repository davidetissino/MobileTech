import Foundation
import EventKit

class CalendarService: ObservableObject {
    private let eventStore = EKEventStore()
    
    func requestAccess(completion: @escaping (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToEvents { granted, error in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { granted, error in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        }
    }
    
    func fetchTodayEvents(completion: @escaping ([EKEvent]) -> Void) {
        requestAccess { [weak self] granted in
            guard granted, let self = self else {
                completion([])
                return
            }
            
            let calendars = self.eventStore.calendars(for: .event)
            let startOfDay = Calendar.current.startOfDay(for: Date())
            var endOfDayComponents = DateComponents()
            endOfDayComponents.day = 1
            endOfDayComponents.second = -1
            let endOfDay = Calendar.current.date(byAdding: endOfDayComponents, to: startOfDay)!
            
            let predicate = self.eventStore.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: calendars)
            let events = self.eventStore.events(matching: predicate)
            
            completion(events)
        }
    }
}

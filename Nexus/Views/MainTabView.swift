import SwiftUI
import CoreData

struct MainTabView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [],
        predicate: NSPredicate(format: "status != %@ AND dueDate < %@", FollowUpStatus.done.rawValue, Date() as NSDate),
        animation: .default)
    private var overdueFollowUps: FetchedResults<FollowUp>

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            EventsListView()
                .tabItem {
                    Label("Events", systemImage: "calendar")
                }
            
            FollowUpInboxView()
                .tabItem {
                    Label("Follow-ups", systemImage: "checkmark.circle")
                }
                .badge(overdueFollowUps.count)
            
            ContactsListView()
                .tabItem {
                    Label("Contacts", systemImage: "person.2")
                }
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
    }
}

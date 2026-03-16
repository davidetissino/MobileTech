import SwiftUI
import CoreData

struct EventsListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Event.date, ascending: false)],
        animation: .default)
    private var events: FetchedResults<Event>
    
    @State private var showingAddEvent = false
    @State private var newEventName = ""
    @State private var newEventLocation = ""
    @State private var newEventDate = Date()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(events) { event in
                    NavigationLink(destination: EventDetailView(event: event)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.name ?? "Unnamed Event")
                                .font(.headline)
                            HStack {
                                Text(event.date ?? Date(), style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(event.location ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Text("\(event.interactions?.count ?? 0) contacts logged")
                                .font(.caption)
                                .foregroundColor(Theme.accent)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: deleteEvents)
            }
            .navigationTitle("Events")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddEvent = true }) {
                        Label("Add Event", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddEvent) {
                NavigationView {
                    Form {
                        TextField("Event Name", text: $newEventName)
                        TextField("Location", text: $newEventLocation)
                        DatePicker("Date", selection: $newEventDate, displayedComponents: .date)
                    }
                    .navigationTitle("New Event")
                    .navigationBarItems(
                        leading: Button("Cancel") { showingAddEvent = false },
                        trailing: Button("Save") { saveNewEvent() }
                    )
                }
            }
        }
    }
    
    private func deleteEvents(offsets: IndexSet) {
        withAnimation {
            offsets.map { events[$0] }.forEach(viewContext.delete)
            try? viewContext.save()
        }
    }
    
    private func saveNewEvent() {
        let newEvent = Event(context: viewContext)
        newEvent.id = UUID()
        newEvent.name = newEventName
        newEvent.location = newEventLocation
        newEvent.date = newEventDate
        
        try? viewContext.save()
        
        newEventName = ""
        newEventLocation = ""
        newEventDate = Date()
        showingAddEvent = false
    }
}

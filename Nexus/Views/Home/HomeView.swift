import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Event.date, ascending: false)],
        animation: .default)
    private var events: FetchedResults<Event>
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Interaction.timestamp, ascending: false)],
        animation: .default)
    private var interactions: FetchedResults<Interaction>
    
    @State private var showingCaptureSheet = false
    @State private var activeEvent: Event?
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.padding * 1.5) {
                        
                        // Active Event Section
                        ActiveEventCard(activeEvent: $activeEvent, events: Array(events))
                        
                        // Quick Add CTA
                        Button(action: {
                            showingCaptureSheet = true
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                Text("Met someone")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.accent)
                            .foregroundColor(.white)
                            .cornerRadius(Theme.cornerRadius)
                            .shadow(color: Theme.accent.opacity(0.3), radius: 10, y: 5)
                        }
                        
                        // Summary Cards
                        HStack(spacing: Theme.padding) {
                            SummaryCard(title: "Contacts Today", value: countContactsToday(), icon: "person.crop.circle")
                            SummaryCard(title: "Due Follow-ups", value: countPendingFollowUps(), icon: "checklist")
                        }
                        
                        // Recent Activity Feed
                        VStack(alignment: .leading, spacing: Theme.padding) {
                            Text("Recent Activity")
                                .font(.title3.bold())
                                .foregroundColor(Theme.textPrimary)
                            
                            if interactions.isEmpty {
                                Text("No recent activity.")
                                    .foregroundColor(Theme.textSecondary)
                                    .italic()
                            } else {
                                ForEach(interactions.prefix(5)) { interaction in
                                    InteractionRow(interaction: interaction)
                                }
                            }
                        }
                    }
                    .padding(Theme.padding)
                }
            }
            .navigationTitle("Nexus")
            .sheet(isPresented: $showingCaptureSheet) {
                ContactCaptureView(activeEvent: activeEvent)
            }
            .onAppear {
                determineActiveEvent()
            }
        }
    }
    
    private func determineActiveEvent() {
        // Simple logic: if there's an event today, make it active
        if let firstEvent = events.first, Calendar.current.isDateInToday(firstEvent.date ?? Date()) {
            activeEvent = firstEvent
        } else {
            activeEvent = nil
        }
    }
    
    private func countContactsToday() -> String {
        let today = Calendar.current.startOfDay(for: Date())
        let count = interactions.filter { interaction in
            guard let timestamp = interaction.timestamp else { return false }
            return Calendar.current.isDateInToday(timestamp)
        }.count
        return "\(count)"
    }
    
    private func countPendingFollowUps() -> String {
        // In a real app we'd fetch FollowUps directly, this is a proxy
        let count = interactions.compactMap { $0.followUp }.filter { $0.status == FollowUpStatus.pending.rawValue }.count
        return "\(count)"
    }
}

// MARK: - Subviews
struct ActiveEventCard: View {
    @Binding var activeEvent: Event?
    var events: [Event]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Active Event")
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
            
            HStack {
                if let event = activeEvent {
                    VStack(alignment: .leading) {
                        Text(event.name ?? "Unnamed Event")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                        Text(event.location ?? "No location")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                    }
                } else {
                    Text("No active event today.")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                }
                
                Spacer()
                
                // Add/Change Active Event Button (simplified)
            }
            .padding()
            .background(Theme.cardBackground)
            .cornerRadius(Theme.cornerRadius)
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(Theme.accent)
                Spacer()
                Text(value)
                    .font(.title2.bold())
            }
            Text(title)
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
    }
}

struct InteractionRow: View {
    let interaction: Interaction
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Theme.accent.opacity(0.1))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(interaction.contact?.name?.prefix(1) ?? "?"))
                        .foregroundColor(Theme.accent)
                        .fontWeight(.bold)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(interaction.contact?.name ?? "Unknown")
                    .font(.subheadline.bold())
                    .foregroundColor(Theme.textPrimary)
                Text(interaction.event?.name ?? "No Event")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            Text(interaction.timestamp ?? Date(), style: .time)
                .font(.caption2)
                .foregroundColor(Theme.textSecondary)
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
    }
}

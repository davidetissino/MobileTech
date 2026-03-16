import SwiftUI

struct EventDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var event: Event
    
    var body: some View {
        VStack(spacing: 0) {
            // Header Info
            VStack(alignment: .leading, spacing: 8) {
                Text(event.name ?? "Event")
                    .font(.title2.bold())
                HStack {
                    Label(event.date?.formatted(.dateTime.year().month().day()) ?? "", systemImage: "calendar")
                    Spacer()
                    Label(event.location ?? "No Location", systemImage: "mappin.and.ellipse")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                
                Divider().padding(.vertical, 8)
                Text("\(interactions.count) Contacts Met")
                    .font(.headline)
            }
            .padding()
            .background(Theme.cardBackground)
            
            // Contacts List
            List {
                ForEach(interactions) { interaction in
                    if let contact = interaction.contact {
                        NavigationLink(destination: ContactProfileView(contact: contact)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(contact.name ?? "")
                                        .font(.headline)
                                    Text("\(contact.role ?? "") at \(contact.company ?? "")")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                // Follow-up status color indicator
                                Circle()
                                    .fill(statusColor(for: interaction.followUp))
                                    .frame(width: 12, height: 12)
                            }
                        }
                    }
                }
            }
            .listStyle(PlainListStyle())
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var interactions: [Interaction] {
        let set = event.interactions as? Set<Interaction> ?? []
        return Array(set).sorted { ($0.timestamp ?? Date()) > ($1.timestamp ?? Date()) }
    }
    
    private func statusColor(for followUp: FollowUp?) -> Color {
        guard let followUp = followUp, let status = followUp.status else {
            return Theme.statusNone
        }
        switch followUp.status {
        case FollowUpStatus.done.rawValue: return Theme.statusDone
        case FollowUpStatus.pending.rawValue:
            if let due = followUp.dueDate, due < Date() {
                return Theme.statusOverdue
            }
            return Theme.statusPending
        case FollowUpStatus.snoozed.rawValue: return Theme.statusPending
        default: return Theme.statusNone
        }
    }
}

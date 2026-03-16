import SwiftUI

enum FollowUpFilter: String, CaseIterable {
    case all = "All"
    case overdue = "Overdue"
    case thisWeek = "This Week"
    case done = "Done"
}

struct FollowUpInboxView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FollowUp.dueDate, ascending: true)],
        animation: .default)
    private var followUps: FetchedResults<FollowUp>
    
    @State private var selectedFilter: FollowUpFilter = .all
    
    var filteredFollowUps: [FollowUp] {
        switch selectedFilter {
        case .all:
            return followUps.filter { $0.status != FollowUpStatus.done.rawValue }
        case .overdue:
            return followUps.filter {
                $0.status != FollowUpStatus.done.rawValue &&
                ($0.dueDate ?? Date()) < Date()
            }
        case .thisWeek:
            let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
            return followUps.filter {
                $0.status != FollowUpStatus.done.rawValue &&
                ($0.dueDate ?? Date()) <= nextWeek
            }
        case .done:
            return followUps.filter { $0.status == FollowUpStatus.done.rawValue }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(FollowUpFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                List {
                    ForEach(filteredFollowUps) { followUp in
                        FollowUpRow(followUp: followUp)
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    markAsDone(followUp)
                                } label: {
                                    Label("Done", systemImage: "checkmark")
                                }
                                .tint(.green)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button {
                                    snooze(followUp)
                                } label: {
                                    Label("Snooze", systemImage: "clock")
                                }
                                .tint(.orange)
                            }
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Follow-ups")
        }
    }
    
    private func markAsDone(_ followUp: FollowUp) {
        withAnimation {
            followUp.status = FollowUpStatus.done.rawValue
            try? viewContext.save()
        }
    }
    
    private func snooze(_ followUp: FollowUp) {
        withAnimation {
            followUp.status = FollowUpStatus.snoozed.rawValue
            if let currentDate = followUp.dueDate {
                followUp.dueDate = Calendar.current.date(byAdding: .day, value: 3, to: currentDate)
            } else {
                followUp.dueDate = Calendar.current.date(byAdding: .day, value: 3, to: Date())
            }
            try? viewContext.save()
        }
    }
}

struct FollowUpRow: View {
    @ObservedObject var followUp: FollowUp
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: iconForType(followUp.type))
                .foregroundColor(Theme.accent)
                .font(.title2)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(followUp.interaction?.contact?.name ?? "Unknown Contact")
                    .font(.headline)
                Text(followUp.interaction?.event?.name ?? "No Event")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                if let due = followUp.dueDate {
                    Text(due, style: .date)
                        .font(.caption.bold())
                        .foregroundColor(due < Date() && followUp.status != FollowUpStatus.done.rawValue ? .red : .secondary)
                }
                Text(followUp.status?.capitalized ?? "Pending")
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func iconForType(_ typeString: String?) -> String {
        guard let typeString = typeString, let type = FollowUpType(rawValue: typeString) else {
            return "checkmark.circle"
        }
        return type.iconName
    }
}

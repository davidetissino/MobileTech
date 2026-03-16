import SwiftUI

struct ContactProfileView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var contact: Contact
    
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.padding) {
                // Header
                VStack(spacing: 8) {
                    Circle()
                        .fill(Theme.accent.opacity(0.1))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(String(contact.name?.prefix(1) ?? "?"))
                                .font(.largeTitle.bold())
                                .foregroundColor(Theme.accent)
                        )
                        .padding(.top)
                    
                    Text(contact.name ?? "Unknown")
                        .font(.title.bold())
                    Text("\(contact.role ?? "") \(contact.company != nil ? "at " + contact.company! : "")")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    // Quick Actions
                    HStack(spacing: 24) {
                        QuickActionButton(icon: "envelope.fill", label: "Email", urlString: contact.email != nil ? "mailto:\(contact.email!)" : nil)
                        QuickActionButton(icon: "phone.fill", label: "Call", urlString: contact.phone != nil ? "tel:\(contact.phone!)" : nil)
                        QuickActionButton(icon: "link", label: "LinkedIn", urlString: contact.linkedInURL)
                    }
                    .padding(.top, 8)
                }
                
                Divider().padding(.vertical)
                
                // Interaction History
                VStack(alignment: .leading, spacing: Theme.padding) {
                    Text("Interaction History")
                        .font(.title3.bold())
                    
                    let interactions = (contact.interactions as? Set<Interaction> ?? []).sorted { ($0.timestamp ?? Date()) > ($1.timestamp ?? Date()) }
                    
                    if interactions.isEmpty {
                        Text("No interactions recorded.")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(interactions) { interaction in
                            InteractionHistoryCard(interaction: interaction)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let urlString: String?
    
    var body: some View {
        Button(action: {
            if let urlStr = urlString, let url = URL(string: urlStr) {
                UIApplication.shared.open(url)
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(urlString != nil ? Theme.accent.opacity(0.1) : Color.gray.opacity(0.1))
                    .foregroundColor(urlString != nil ? Theme.accent : .gray)
                    .clipShape(Circle())
                Text(label)
                    .font(.caption)
                    .foregroundColor(urlString != nil ? Theme.textPrimary : .gray)
            }
        }
        .disabled(urlString == nil)
    }
}

struct InteractionHistoryCard: View {
    @ObservedObject var interaction: Interaction
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(interaction.event?.name ?? "No Event")
                    .font(.headline)
                Spacer()
                Text(interaction.timestamp ?? Date(), style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let notes = interaction.textNotes, !notes.isEmpty {
                Text(notes)
                    .font(.body)
                    .foregroundColor(Theme.textSecondary)
            }
            
            if let voiceURL = interaction.voiceMemoURL {
                HStack {
                    Image(systemName: "waveform")
                        .foregroundColor(Theme.accent)
                    Text("Voice Memo Available")
                        .font(.caption)
                        .foregroundColor(Theme.accent)
                }
                .padding(.top, 4)
            }
            
            Divider()
            
            // Follow up Section
            if let followUp = interaction.followUp {
                HStack {
                    Label(followUp.type ?? "Follow-up", systemImage: "arrow.uturn.right")
                        .font(.subheadline.bold())
                    Spacer()
                    Text(followUp.status ?? "Pending")
                        .font(.caption)
                        .padding(4)
                        .background(Color.yellow.opacity(0.2))
                        .cornerRadius(4)
                }
            } else {
                Button(action: {
                    // Logic to present add follow-up
                }) {
                    Text("Add Follow-up")
                        .font(.subheadline)
                        .foregroundColor(Theme.accent)
                }
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
    }
}

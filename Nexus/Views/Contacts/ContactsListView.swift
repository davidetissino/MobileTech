import SwiftUI

struct ContactsListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Contact.name, ascending: true)],
        animation: .default)
    private var contacts: FetchedResults<Contact>
    
    @State private var searchText = ""
    
    var filteredContacts: [Contact] {
        if searchText.isEmpty {
            return Array(contacts)
        } else {
            return contacts.filter { contact in
                (contact.name?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (contact.company?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (contact.role?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(filteredContacts) { contact in
                    NavigationLink(destination: ContactProfileView(contact: contact)) {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Theme.accent.opacity(0.1))
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Text(String(contact.name?.prefix(1) ?? "?"))
                                        .font(.title3.bold())
                                        .foregroundColor(Theme.accent)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(contact.name ?? "Unknown")
                                    .font(.headline)
                                Text("\(contact.role ?? "") \(contact.company != nil ? "at " + contact.company! : "")")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Contacts")
            .searchable(text: $searchText, prompt: "Search by name, company, role")
        }
    }
}

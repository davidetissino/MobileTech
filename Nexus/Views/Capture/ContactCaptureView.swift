import SwiftUI
import CoreData

struct ContactCaptureView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    var activeEvent: Event?
    
    @State private var name: String = ""
    @State private var role: String = ""
    @State private var company: String = ""
    @State private var email: String = ""
    @State private var linkedIn: String = ""
    @State private var textNotes: String = ""
    
    @State private var showingImagePicker = false
    @State private var inputImage: UIImage?
    
    @StateObject private var ocrScanner = OCRScannerManager()
    @StateObject private var audioRecorder = AudioRecorderManager()
    @StateObject private var speechRecognizer = SpeechRecognizerManager()
    
    // Unique ID for the contact being captured right now, useful for naming the audio file
    @State private var captureSessionId = UUID()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Contact Info")) {
                    TextField("Name (Required)", text: $name)
                        .textContentType(.name)
                    TextField("Role", text: $role)
                        .textContentType(.jobTitle)
                    TextField("Company", text: $company)
                        .textContentType(.organizationName)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("LinkedIn URL", text: $linkedIn)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section(header: Text("Notes & Context")) {
                    TextEditor(text: $textNotes)
                        .frame(minHeight: 80)
                }
                
                Section {
                    Button(action: {
                        showingImagePicker = true
                    }) {
                        HStack {
                            Image(systemName: "camera.viewfinder")
                            Text("Scan Business Card / Badge")
                        }
                        .foregroundColor(Theme.accent)
                    }
                    
                    Button(action: {
                        toggleRecording()
                    }) {
                        HStack {
                            Image(systemName: audioRecorder.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                                .foregroundColor(audioRecorder.isRecording ? .red : Theme.accent)
                            Text(audioRecorder.isRecording ? "Stop Recording" : "Record Voice Memo")
                                .foregroundColor(audioRecorder.isRecording ? .red : Theme.accent)
                        }
                    }
                }
                
                if ocrScanner.isScanning {
                    HStack {
                        ProgressView()
                        Text("Scanning...")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding()
                }
            }
            .navigationTitle("New Contact")
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Save") {
                    saveContact()
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            )
            .sheet(isPresented: $showingImagePicker, onDismiss: processScannedImage) {
                ImagePicker(image: $inputImage)
            }
            .onAppear {
                audioRecorder.checkPermission { _ in }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func toggleRecording() {
        if audioRecorder.isRecording {
            audioRecorder.stopRecording()
        } else {
            audioRecorder.startRecording(contactId: captureSessionId)
        }
    }
    
    private func processScannedImage() {
        guard let image = inputImage else { return }
        ocrScanner.scanImage(image) { data in
            if let data = data {
                if let newName = data.name, name.isEmpty { name = newName }
                if let newEmail = data.email, email.isEmpty { email = newEmail }
                if let newCompany = data.company, company.isEmpty { company = newCompany }
                if let newPhone = data.phone {
                    // Could put phone in textNotes or create a field for it
                    if textNotes.isEmpty {
                        textNotes = "Phone: \(newPhone)"
                    } else {
                        textNotes += "\nPhone: \(newPhone)"
                    }
                }
            }
        }
    }
    
    private func saveContact() {
        let newContact = Contact(context: viewContext)
        newContact.id = captureSessionId
        newContact.name = name.trimmingCharacters(in: .whitespaces)
        newContact.role = role
        newContact.company = company
        newContact.email = email
        newContact.linkedInURL = linkedIn
        newContact.createdAt = Date()
        
        let newInteraction = Interaction(context: viewContext)
        newInteraction.id = UUID()
        newInteraction.timestamp = Date()
        newInteraction.textNotes = textNotes
        newInteraction.contact = newContact
        newInteraction.event = activeEvent
        
        if let memoURL = audioRecorder.lastRecordingURL {
            newInteraction.voiceMemoURL = memoURL.path
            
            // Transcribe asynchronously and update the context later
            let objectID = newInteraction.objectID
            speechRecognizer.transcribeAudio(url: memoURL) { transcription in
                if let text = transcription, !text.isEmpty {
                    let backgroundContext = self.viewContext.persistentStoreCoordinator?.managedObjectModel != nil ? self.viewContext : nil // Simplified, better to use backgroundContext properly
                    self.viewContext.perform {
                        if let currentInteraction = try? self.viewContext.existingObject(with: objectID) as? Interaction {
                            let oldNotes = currentInteraction.textNotes ?? ""
                            currentInteraction.textNotes = oldNotes.isEmpty ? "Transcription: \(text)" : "\(oldNotes)\n\nTranscription:\n\(text)"
                            try? self.viewContext.save()
                        }
                    }
                }
            }
        }
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving contact: \(error)")
        }
    }
}

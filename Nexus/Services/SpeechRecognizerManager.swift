import Foundation
import Speech

class SpeechRecognizerManager: ObservableObject {
    @Published var isTranscribing = false
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                completion(authStatus == .authorized)
            }
        }
    }
    
    func transcribeAudio(url: URL, completion: @escaping (String?) -> Void) {
        guard let recognizer = SFSpeechRecognizer(), recognizer.isAvailable else {
            completion(nil)
            return
        }
        
        requestAuthorization { authorized in
            guard authorized else {
                completion(nil)
                return
            }
            
            DispatchQueue.main.async {
                self.isTranscribing = true
            }
            
            let request = SFSpeechURLRecognitionRequest(url: url)
            recognizer.recognitionTask(with: request) { result, error in
                guard let result = result else {
                    if let error = error {
                        print("Transcription error: \(error.localizedDescription)")
                    }
                    DispatchQueue.main.async {
                        self.isTranscribing = false
                        completion(nil)
                    }
                    return
                }
                
                if result.isFinal {
                    DispatchQueue.main.async {
                        self.isTranscribing = false
                        completion(result.bestTranscription.formattedString)
                    }
                }
            }
        }
    }
}

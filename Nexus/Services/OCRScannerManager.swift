import Foundation
import Vision
import UIKit

struct ScannedContactData {
    var name: String?
    var email: String?
    var phone: String?
    var company: String?
    var role: String? // Optional bonus
}

class OCRScannerManager: ObservableObject {
    @Published var isScanning = false
    
    func scanImage(_ image: UIImage, completion: @escaping (ScannedContactData?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }
        
        self.isScanning = true
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let request = VNRecognizeTextRequest { [weak self] request, error in
            defer { DispatchQueue.main.async { self?.isScanning = false } }
            
            guard let observations = request.results as? [VNRecognizedTextObservation], error == nil else {
                completion(nil)
                return
            }
            
            let recognizedStrings = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            
            let contactData = self?.parseContactData(from: recognizedStrings)
            DispatchQueue.main.async {
                completion(contactData)
            }
        }
        request.recognitionLevel = .accurate
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try requestHandler.perform([request])
            } catch {
                print("Failed to perform OCR: \(error)")
                DispatchQueue.main.async {
                    self.isScanning = false
                    completion(nil)
                }
            }
        }
    }
    
    private func parseContactData(from strings: [String]) -> ScannedContactData {
        var data = ScannedContactData()
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let phoneRegex = "^\\+?[0-9\\-\\s()]{7,15}$"
        
        for string in strings {
            if string.range(of: emailRegex, options: .regularExpression) != nil {
                data.email = string
            } else if string.range(of: phoneRegex, options: .regularExpression) != nil {
                data.phone = string
            } else if data.name == nil && string.split(separator: " ").count >= 2 {
                // Heuristic: First string with multiple words assumes Name
                data.name = string
            } else if data.company == nil {
                // Heuristic: Assign other strings to company or role
                data.company = string
            }
        }
        return data
    }
}

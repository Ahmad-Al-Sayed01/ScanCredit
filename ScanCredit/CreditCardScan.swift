//
//  CreditCardScan.swift
//  ScanCredit
//
//  Created by Ahmad Al Sayed on 11/05/2023.
//

import UIKit
import Vision
import VisionKit


protocol CreditCardScannerDelegate: AnyObject {
    func creditCardScannerText(_ text:String, image: UIImage)
}


class CreditCardScanner: NSObject, VNDocumentCameraViewControllerDelegate {
    
    weak var delegate: CreditCardScannerDelegate?
    
    
    let documentCameraViewController = VNDocumentCameraViewController()
    
    
    func scanCreditCard(in viewController: UIViewController, completion: @escaping (String?) -> Void) {
        documentCameraViewController.delegate = self
        viewController.present(documentCameraViewController, animated: true)
    }
    
    
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        let lastPageIndex = scan.pageCount - 1
        let image = scan.imageOfPage(at: lastPageIndex)
        recognizeText(in: image) { recognizedText in
            DispatchQueue.main.async {
                self.delegate?.creditCardScannerText(recognizedText!, image: image)
            }
            
            controller.dismiss(animated: true)
            
            
        }
    }
    
    
    private func recognizeText(in image: UIImage, completion: @escaping (String?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }
        
        let request = VNRecognizeTextRequest { [self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation],
                  !observations.isEmpty else {
                completion(nil)
                return
            }
            var recognizedName: String?
            var recognizedDate: String?
            var recognizedNumber: String?
            var recognizedText = ""
            var separateText = ""
            
            for observation in observations {
                guard let topCandidate = observation.topCandidates(1).first else {
                    continue
                }
                
                separateText.append(topCandidate.string + "\n")
            }
            
            let textLines = separateText.components(separatedBy: .newlines)
            
            
            for line in textLines {
                    if let cardNumber = extractCardNumber(from: line) {
                        var separatedNumber = ""
                        
                        for (index, digit) in cardNumber.enumerated() {
                            if index > 0 && index % 4 == 0 {
                                separatedNumber += " "
                            }
                            separatedNumber.append(digit)
                        }
                        
                        recognizedNumber = separatedNumber
                    }
                
                
                    if let expiryDate = extractExpiryDate(from: line) {
                        recognizedDate = expiryDate
                    }
                    
                    if let name = extractName(from: line) {
                        recognizedName = name
                    }
            }
            
            recognizedText += separateText + "\n"
            
            
            var finalRecognizedText = ""
            
            
            if let number = recognizedNumber, let date = recognizedDate, let name = recognizedName  {
                finalRecognizedText = "\(number), \(name), \(date)"
            }
            
//            print(finalRecognizedText)
            completion(finalRecognizedText)
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        do {
            try handler.perform([request])
        } catch {
            print("Error performing OCR: \(error)")
            completion(nil)
        }
    }
    
    
    func extractCardNumber(from text: String) -> String? {
        let cardNumberWithoutSpaces = text.replacingOccurrences(of: " ", with: "")
        let cardNumberRegex = try! NSRegularExpression(pattern: "\\d{16,19}")
        let range = NSRange(location: 0, length: cardNumberWithoutSpaces.utf16.count)
        
        if let match = cardNumberRegex.firstMatch(in: cardNumberWithoutSpaces, options: [], range: range) {
            let matchedNumber = String(cardNumberWithoutSpaces[Range(match.range, in: cardNumberWithoutSpaces)!])
            
            if isLikelyCreditCardNumber(matchedNumber) {
                return matchedNumber
            }
        }
        
        return nil
    }
    
    func isLikelyCreditCardNumber(_ number: String) -> Bool {
        let trimmedNumber = number.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedNumber.count >= 13 {
            let firstDigit = Int(String(trimmedNumber.prefix(1)))
            if [4, 5, 3, 6].contains(firstDigit) {
                return true
            }
        }
        
        return false
    }
    
    
    func extractExpiryDate(from text: String) -> String? {
        let expiryDateRegex = try! NSRegularExpression(pattern: "\\b(0[1-9]|1[0-2])/([0-9]{2}|[0-9]{4})\\b")
        let range = NSRange(location: 0, length: text.utf16.count)
        if let match = expiryDateRegex.firstMatch(in: text, options: [], range: range) {
            return String(text[Range(match.range, in: text)!])
        }
        return nil
    }
    
    
    
    func extractName(from text: String) -> String? {
        let excludedWords = ["VISA", "GOLD", "PLATINUIM", "GOOD THRU", "GOOD", "THRU", "STANDARD", "VALID THRU", "TESCO", "VALID END", "VALID FROM", "MONTH YEAR", "MONTHSEAR", "VALID", "END OF", "EXPIRES"]
        let nameRegex = try! NSRegularExpression(pattern: "^[A-Z][A-Z ]{1,25}$")
        let range = NSRange(location: 0, length: text.utf16.count)
        
        if let match = nameRegex.firstMatch(in: text, options: [], range: range) {
            let name = String(text[Range(match.range, in: text)!])
            if excludedWords.contains(name.uppercased()) {
                return nil
            }
            return name
        }
        
        return nil
    }
   
    
    
    
}

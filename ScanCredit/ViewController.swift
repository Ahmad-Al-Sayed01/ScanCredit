//
//  ViewController.swift
//  ScanCredit
//
//  Created by Ahmad Al Sayed on 11/05/2023.
//

import UIKit




class ViewController: UIViewController, CreditCardScannerDelegate, UITextFieldDelegate {
    
    
    
    let creditCardScanner = CreditCardScanner()
    @IBOutlet weak var nameFiled: UITextField!
    @IBOutlet weak var dateFiled: UITextField!
    @IBOutlet weak var numberFiled: UITextField!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var label: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        creditCardScanner.delegate = self
        nameFiled.delegate = self
        dateFiled.delegate = self
        numberFiled.delegate = self
    }
    
    @IBAction func scanDocumentButtonTapped(_ sender: Any) {
        creditCardScanner.scanCreditCard(in: self) { _ in }
    }
    
    func creditCardScannerText(_ text: String, image: UIImage) {
        // print(text)
        let separatedText = text.components(separatedBy: ",")
        //print("View Controller \n\(text)")
        if separatedText.count >= 3 {
            let valueAtIndex0 = separatedText[0].trimmingCharacters(in: .whitespaces)
            let valueAtIndex1 = separatedText[1].trimmingCharacters(in: .whitespaces)
            let valueAtIndex2 = separatedText[2].trimmingCharacters(in: .whitespaces)
            self.numberFiled!.text = valueAtIndex0
            self.nameFiled!.text = valueAtIndex1
            self.dateFiled!.text = valueAtIndex2
            self.imageView.image = image
            self.label.text = "CreditCard"
        }else {
            self.numberFiled.text = "Invalid Number"
            self.nameFiled.text = "Invalid Name"
            self.dateFiled.text = "Invalid Date"
            self.imageView.image = UIImage()
            self.label.text = "TryAgain"
        }
        
        
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    
}

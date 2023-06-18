//
//  AudioViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/12/23.
//

import UIKit
import AVFoundation

class AudioViewController: UIViewController {
    
    @IBOutlet weak var txtView: UITextView!
    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var btnPause: UIButton!
    
    let speechSynthesizer = AVSpeechSynthesizer()
    var poiContentData = [String: String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    
    @IBAction func btnPlayTapped(_ sender: Any) {
        guard let text = txtView.text else { return }
        let speechUtterance = AVSpeechUtterance(string: text)
        speechSynthesizer.speak(speechUtterance)
        speechSynthesizer.continueSpeaking()
    }
    
    @IBAction func btnPauseTapped(_ sender: Any) {
        speechSynthesizer.pauseSpeaking(at: .word)
    }
    
}

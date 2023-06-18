//
//  VedioViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/12/23.
//

import UIKit
import AVFoundation

class VedioViewController: UIViewController {
    
    @IBOutlet weak var vedioView: UIView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var btnPause: UIButton!
    @IBOutlet weak var btnForward: UIButton!
    
    var player: AVPlayer!
    var playerLayer: AVPlayerLayer!
    var isVedioPlaying = false
    var poiContentData = [String: String]()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("reponse recevied from tab bar controller: \(poiContentData)")
        btnPause.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
        btnBack.setTitle("", for: .normal)
        btnPause.setTitle("", for: .normal)
        btnForward.setTitle("", for: .normal)
        guard let url = URL(string: poiContentData["videoUrl"] ?? "") else {return}
        player = AVPlayer(url: url)
        
        playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resize
        
        vedioView.layer.addSublayer(playerLayer)
        
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer.frame = vedioView.bounds
    }
    
    
    @IBAction func btnBackPressed(_ sender: Any) {
        let currentTime = CMTimeGetSeconds(player.currentTime())
        var newTime = currentTime - 5.0
        
        if newTime < 0 {
            newTime = 0
        }
        
        let time: CMTime = CMTimeMake(value: Int64(newTime) * 1000, timescale: 1000)
        player.seek(to: time)
    }
    
    @IBAction func btnPausePressed(_ sender: Any) {
        if isVedioPlaying {
            btnPause.setImage(UIImage(systemName: "pause.circle.fill"), for: .normal)
            player.pause()
        } else {
            btnPause.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
            player.play()
        }
        isVedioPlaying = !isVedioPlaying
    }
    
    @IBAction func btnForwardPressed(_ sender: Any) {
        guard let duration = player.currentItem?.duration else {return}
        let currentTime = CMTimeGetSeconds(player.currentTime())
        let newTime = currentTime + 5.0
        
        if newTime < (CMTimeGetSeconds(duration) - 5.0) {
            let time: CMTime = CMTimeMake(value: Int64(newTime) * 1000, timescale: 1000)
            player.seek(to: time)
        }
    }
}

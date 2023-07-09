//
//  PlayRecordingViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 5/21/23.
//

import UIKit
import AVFoundation

class AudioViewController: UIViewController {
    
    private var player: AVPlayer?
    private var playerItem: AVPlayerItem?
    var isAudioPlaying: Bool = false
    var poiContentData = [String: String]()
    var audioUrl = ""
    
    @IBOutlet weak var btnForward: UIButton!
    @IBOutlet weak var btnPauseAndPlay: UIButton!
    @IBOutlet weak var btnBackward: UIButton!
    @IBOutlet weak var lblPoiContentTitle: UILabel!
    
    var pointOfInterestContentTitle: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        lblPoiContentTitle.text = pointOfInterestContentTitle
        btnForward.setTitle("", for: .normal)
        btnPauseAndPlay.setTitle("", for: .normal)
        btnBackward.setTitle("", for: .normal)
        audioUrl = UrlConstant.allContentStartUrl + "\(poiContentData["audioUrl"] ?? "")"
        guard let url = URL(string: audioUrl) else {return}
        playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)

    }
    
    
    @IBAction func btnBackwardPressed(_ sender: Any) {
        let currentTime = CMTimeGetSeconds(player?.currentTime() ?? CMTime.zero)
        var newTime = currentTime - 5.0
        
        if newTime < 0 {
            newTime = 0
        }
        
        let time: CMTime = CMTimeMake(value: Int64(newTime) * 1000, timescale: 1000)
        player?.seek(to: time)
    }
    
    
    @IBAction func btnPlayAndPausePressed(_ sender: Any) {
        if isAudioPlaying {
            player?.pause()
        } else {
            player?.play()
        }
        
        isAudioPlaying = !isAudioPlaying
    }
    
    @IBAction func btnForwardPressed(_ sender: Any) {
        guard let duration = player?.currentItem?.duration else {return}
        let currentTime = CMTimeGetSeconds(player?.currentTime() ?? CMTime.zero)
        let newTime = currentTime + 5.0
        
        if newTime < (CMTimeGetSeconds(duration) - 5.0) {
            let time: CMTime = CMTimeMake(value: Int64(newTime) * 1000, timescale: 1000)
            player?.seek(to: time)
        }
    }
    
    
}

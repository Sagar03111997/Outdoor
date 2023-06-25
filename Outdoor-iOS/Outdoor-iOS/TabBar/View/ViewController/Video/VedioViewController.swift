//
//  VedioViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/12/23.
//

import UIKit
import AVFoundation
import ProgressHUD
import AVKit

class VedioViewController: UIViewController {
    
    @IBOutlet weak var thumbnailImageView: UIImageView!
    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var lblPoiContentTitle: UILabel!
    var pointOfInterestContentTitle: String?
    
    var poiContentData = [String: String]()
    var playerViewController = AVPlayerViewController()
    var playerView = AVPlayer()
    var videoUrl = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        btnPlay.isHidden = true
        btnPlay.setTitle("", for: .normal)
        let fullUrl = UrlConstant.allContentStartUrl + "\(poiContentData["videoUrl"] ?? "")"
        guard let url = URL(string: fullUrl) else {return}
        ProgressHUD.show()
        self.getthumbnailFromImage(url: url) { [self] image in
            ProgressHUD.dismiss()
            thumbnailImageView.layer.cornerRadius = 10
            thumbnailImageView.image = image
            btnPlay.isHidden = false
            lblPoiContentTitle.text = pointOfInterestContentTitle
        }
        
    }
    
    // Create func for thumbnail
    func getthumbnailFromImage(url: URL, completion: @escaping ((_ image: UIImage?)-> Void))
    {
        DispatchQueue.global().async {
            
            let asset = AVAsset(url: url)
            let avAssetImageGenerator = AVAssetImageGenerator(asset: asset)
            avAssetImageGenerator.appliesPreferredTrackTransform = true
            
            let thumbnailTime = CMTimeMake(value: 2, timescale: 1)
            do {
                let cgThumbImage = try avAssetImageGenerator.copyCGImage(at: thumbnailTime, actualTime: nil)
                let thumbImage = UIImage(cgImage: cgThumbImage)
                
                DispatchQueue.main.async {
                    completion(thumbImage)
                }
            } catch {
                print(error.localizedDescription)
            }
        }
 
    }
    
    // Function handles video playing
    
    func playVideo() {
        guard let url = URL(string: poiContentData["videoUrl"] ?? "") else {return}
        playerView = AVPlayer(url: url)
        playerViewController.player = playerView
        
        self.present(playerViewController, animated: true) {
            self.playerViewController.player?.play()
        }
    }
    
    
    @IBAction func btnPlayTapped(_ sender: Any) {
        playVideo()
    }
    
}

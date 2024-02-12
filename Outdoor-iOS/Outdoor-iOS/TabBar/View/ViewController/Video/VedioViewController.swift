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
import CoreData

class VedioViewController: UIViewController {
    
    @IBOutlet weak var thumbnailImageView: UIImageView!
    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var btnForward: UIButton!
    @IBOutlet weak var btnBackward: UIButton!
    @IBOutlet weak var lblPoiContentTitle: UILabel!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var lblNoVideo: UILabel!
    
    var pointOfInterestContentTitle: String?
    var localVideoPath: String?
    var pointOfInterestId: Int64?

    var playerViewController = AVPlayerViewController()
    var playerView = AVPlayer()
    var videoUrl: URL?

    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblPoiContentTitle.text = pointOfInterestContentTitle
        btnPlay.isHidden = true
        lblNoVideo.isHidden = true

        fetchVideo()
    }

    func fetchVideo() {
        let request: NSFetchRequest<PointOfInterestContent> = PointOfInterestContent.fetchRequest()
        request.predicate = NSPredicate(format: "pointOfInterestsId == %lld AND contentType == %d", pointOfInterestId ?? 0, 2)
        
        do {
            let result = try context.fetch(request)
            if let videoContent = result.first, let localVideoPath = videoContent.localVideoPath {
                // Load video from local file
                videoUrl = URL(fileURLWithPath: localVideoPath)
                prepareVideoThumbnail()
                mainView.isHidden = false // Show the mainView as video is present
                lblNoVideo.isHidden = true // Hide the 'No video found' label
            } else {
                mainView.isHidden = true // Hide the mainView as no video is present
                lblNoVideo.isHidden = false // Show the 'No video found' label
                lblNoVideo.text = "No video found for this point of Interest!!"
            }
        } catch {
            print("Error fetching video data from context: \(error)")
            mainView.isHidden = true // Hide the mainView as an error occurred
            lblNoVideo.isHidden = false // Show the 'No video found' label
            lblNoVideo.text = "Error loading video"
        }
    }


    func prepareVideoThumbnail() {
        guard let url = videoUrl else { return }

        getThumbnailFromImage(url: url) { [weak self] image in
            guard let self = self else { return }
            self.thumbnailImageView.layer.cornerRadius = 10
            self.thumbnailImageView.image = image
            self.btnPlay.isHidden = false
        }
    }
    
    func getThumbnailFromImage(url: URL, completion: @escaping ((_ image: UIImage?)-> Void)) {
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
    
    func playVideo() {
        guard let url = videoUrl else { return }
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

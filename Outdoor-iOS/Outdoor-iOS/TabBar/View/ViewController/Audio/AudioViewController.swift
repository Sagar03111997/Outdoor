//
//  PlayRecordingViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 5/21/23.
//

import UIKit
import AVFoundation
import CoreData

class AudioViewController: UIViewController {
    
    @IBOutlet weak var btnForward: UIButton!
    @IBOutlet weak var btnPauseAndPlay: UIButton!
    @IBOutlet weak var btnBackward: UIButton!
    @IBOutlet weak var lblPoiContentTitle: UILabel!
    @IBOutlet weak var progressView: UIProgressView!
    @IBOutlet weak var imageAudio: UIImageView!
    @IBOutlet weak var btnDownload: UIButton!
    
    private var player: AVPlayer?
    private var playerItem: AVPlayerItem?
    var isAudioPlaying: Bool = false
    var poiContentData = [String: String]()
    var audioUrl = ""
    var pointOfInterestContentTitle: String?
    var localAudioPath: String?
    private var timer: Timer?
    var pointOfInterestId: Int64?
    
    // Core Data context
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupAudioController()
        fetchAudio()
    }
    
    private func setupAudioController() {
        // Setting up the UI components
        imageAudio.layer.cornerRadius = 5
        lblPoiContentTitle.text = pointOfInterestContentTitle
        setupButtonImages()
        // Other UI setup can be added here
    }
    
    private func setupButtonImages() {
        // Setting images for buttons
        btnForward.setTitle("", for: .normal)
        btnPauseAndPlay.setTitle("", for: .normal)
        btnBackward.setTitle("", for: .normal)
        // Set actual images if needed
    }
    
    private func fetchAudio() {
        let request: NSFetchRequest<PointOfInterestContent> = PointOfInterestContent.fetchRequest()
        request.predicate = NSPredicate(format: "pointOfInterestsId == %lld AND contentType == %d", pointOfInterestId ?? 0, 1) // Assuming 1 is the content type for audio
        
        do {
            let result = try context.fetch(request)
            if let audioContent = result.first, let localAudioPath = audioContent.localAudioPath {
                prepareAudioPlayer(with: URL(fileURLWithPath: localAudioPath))
            } else {
                // Handle scenario where no audio is found
            }
        } catch {
            print("Error fetching audio data from Core Data: \(error)")
        }
    }
    
    private func prepareAudioPlayer(with url: URL) {
        playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        
        // Add observers for playback progress
        addObserverForPlayback()
    }
    
    private func addObserverForPlayback() {
        playerItem?.addObserver(self, forKeyPath: "duration", options: [.new, .initial], context: nil)
        player?.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: 1000), queue: DispatchQueue.main) { [weak self] _ in
            self?.updateProgressView()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        prepareForPlayback()
    }
    
    private func prepareForPlayback() {
        // Resetting playback state and button image
        isAudioPlaying = false
        btnPauseAndPlay.setImage(UIImage(named: "videoPlay"), for: .normal)
        // Stopping the playback
        player?.pause()
        player?.seek(to: CMTime.zero)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Stopping audio playback when the view is disappearing
        player?.pause()
        player?.seek(to: CMTime.zero)
    }
    
    
    private func updateProgressView() {
        guard let currentTime = player?.currentTime(), let duration = player?.currentItem?.duration else {
            progressView.progress = 0
            return
        }
        let progress = CMTimeGetSeconds(currentTime) / CMTimeGetSeconds(duration)
        progressView.progress = Float(progress)
    }
    
    // Add other button actions and functionalities as needed
    
    // Observer handling for AVPlayer
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "duration", let duration = playerItem?.duration.seconds, duration > 0 {
            updateProgressView()
        }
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
        // Handling play/pause button action
        if isAudioPlaying {
            player?.pause()
            (sender as AnyObject).setImage(UIImage(named: "videoPlay"), for: .normal)
        } else {
            player?.play()
            (sender as AnyObject).setImage(UIImage(named: "videoPause"), for: .normal)
        }
        isAudioPlaying.toggle()
    }
    
    @IBAction func btnForwardPressed(_ sender: Any) {
        guard let duration = player?.currentItem?.duration else { return }
        let currentTime = CMTimeGetSeconds(player?.currentTime() ?? CMTime.zero)
        let newTime = currentTime + 5.0
        
        if newTime < (CMTimeGetSeconds(duration) - 5.0) {
            let time: CMTime = CMTimeMake(value: Int64(newTime) * 1000, timescale: 1000)
            player?.seek(to: time)
        }
    }
    
}

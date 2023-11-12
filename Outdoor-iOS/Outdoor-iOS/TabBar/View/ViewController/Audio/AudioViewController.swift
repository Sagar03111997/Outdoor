//
//  PlayRecordingViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 5/21/23.
//

import UIKit
import AVFoundation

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
    private var timer: Timer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        imageAudio.layer.cornerRadius = 5
        lblPoiContentTitle.text = pointOfInterestContentTitle
        btnForward.setTitle("", for: .normal)
        btnDownload.setTitle("", for: .normal)
        btnPauseAndPlay.setTitle("", for: .normal)
        btnBackward.setTitle("", for: .normal)
        audioUrl = UrlConstant.allContentStartUrl + "\(poiContentData["audioUrl"] ?? "")"
        guard let url = URL(string: audioUrl) else { return }
        playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        
        // Add observer for playback progress
        playerItem?.addObserver(self, forKeyPath: "duration", options: [.new, .initial], context: nil)
        player?.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: 1000), queue: DispatchQueue.main) { [weak self] _ in
            self?.updateProgressView()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Reset audio playback state and button image
        isAudioPlaying = false
        btnPauseAndPlay.setImage(UIImage(named: "videoPlay"), for: .normal)
        
        // Stop audio playback
        player?.pause()
        player?.seek(to: CMTime.zero)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // Stop audio playback when switching to a different tab
        player?.pause()
        player?.seek(to: CMTime.zero)
    }
    
    @IBAction func btnDownloadAudioTapped(_ sender: Any) {
        guard let url = URL(string: audioUrl) else { return }
           
           // Show a loader on the download button to indicate the download progress
           let spinner = UIActivityIndicatorView(style: .medium)
           spinner.startAnimating()
           btnDownload.addSubview(spinner)
           spinner.center = CGPoint(x: btnDownload.bounds.midX, y: btnDownload.bounds.midY)
           btnDownload.isEnabled = false
           
           let downloadTask = URLSession.shared.downloadTask(with: url) { (location: URL?, response: URLResponse?, error: Error?) in
               DispatchQueue.main.async {
                   spinner.removeFromSuperview()
                   self.btnDownload.isEnabled = true
               }
               
               guard let location = location, error == nil else {
                   print("Error downloading audio: \(error?.localizedDescription ?? "Unknown error")")
                   return
               }
               
               let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
               let destinationURL = documentsDirectory.appendingPathComponent(response?.suggestedFilename ?? "audio.mp3")
               
               do {
                   try FileManager.default.moveItem(at: location, to: destinationURL)
                   print("Audio downloaded successfully to: \(destinationURL)")
                   
                   // Update the download button's image to a filled tick icon
                   DispatchQueue.main.async {
                       self.btnDownload.setImage(UIImage(named: "tick_filled"), for: .normal) // Replace "tick_filled" with your filled tick icon's name
                       self.btnDownload.tintColor = .green
                   }
                   
               } catch {
                   print("Error saving the audio: \(error)")
               }
           }
           
           downloadTask.resume()
    }
    
    
    @objc private func updateProgressView() {
        guard let player = player, let duration = playerItem?.duration.seconds, duration > 0 else { return }
        
        let currentTime = player.currentTime().seconds
        let progress = Float(currentTime / duration)
        progressView.setProgress(progress, animated: true)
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
            btnPauseAndPlay.setImage(UIImage(named: "videoPlay"), for: .normal)
        } else {
            player?.play()
            btnPauseAndPlay.setImage(UIImage(named: "pause"), for: .normal)
        }
        
        isAudioPlaying = !isAudioPlaying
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
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "duration", let duration = playerItem?.duration.seconds, duration > 0 {
            updateProgressView()
        }
    }
}

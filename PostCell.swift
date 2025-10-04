//
//  PostCell.swift
//  BeReal
//
//  Created by shaun amoah on 9/29/25.
//

import UIKit
import CoreLocation

class PostCell: UITableViewCell {
    
    @IBOutlet weak var usernameLabel: UILabel!
    @IBOutlet weak var postImageView: UIImageView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    
    private var imageLoadTask: URLSessionDataTask?
    private let geocoder = CLGeocoder()
    
    func configure(with post: Post) {
        // Username
        if let user = post.user {
            usernameLabel.text = user.username
        }
        
        // Image
        if let imageFile = post.imageFile,
           let imageUrl = imageFile.url {
            
            // Load image using native URLSession
            loadImage(from: imageUrl)
        }
        
        // Caption
        if let caption = post.caption, !caption.isEmpty {
            captionLabel.text = caption
            captionLabel.isHidden = false
        } else {
            captionLabel.text = nil
            captionLabel.isHidden = true
        }
        
        // Date with relative time
        if let date = post.createdAt {
            dateLabel.text = formatRelativeTime(from: date)
        }
        
        // Location
        if let location = post.location {
            configureLocation(latitude: location.latitude, longitude: location.longitude)
        } else {
            locationLabel.text = nil
            locationLabel.isHidden = true
        }
    }
    
    private func loadImage(from url: URL) {
        // Cancel any existing task
        imageLoadTask?.cancel()
        
        // Show placeholder
        postImageView.image = UIImage(systemName: "photo")
        
        // Create URL session task
        imageLoadTask = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            // Handle errors
            if let error = error {
                print("❌ Error loading image: \(error.localizedDescription)")
                return
            }
            
            // Convert data to image
            guard let data = data,
                  let image = UIImage(data: data) else {
                print("❌ Invalid image data")
                return
            }
            
            // Update UI on main thread
            DispatchQueue.main.async {
                // Animate image appearance
                UIView.transition(with: self?.postImageView ?? UIImageView(),
                                duration: 0.3,
                                options: .transitionCrossDissolve,
                                animations: {
                    self?.postImageView.image = image
                })
            }
        }
        
        // Start the task
        imageLoadTask?.resume()
    }
    
    private func configureLocation(latitude: Double, longitude: Double) {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        
        // Reverse geocode to get readable location
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            if let error = error {
                print("❌ Geocoding error: \(error.localizedDescription)")
                self?.locationLabel.text = "📍 \(String(format: "%.2f", latitude)), \(String(format: "%.2f", longitude))"
                self?.locationLabel.isHidden = false
                return
            }
            
            if let placemark = placemarks?.first {
                var locationParts: [String] = []
                
                if let locality = placemark.locality {
                    locationParts.append(locality)
                }
                if let adminArea = placemark.administrativeArea {
                    locationParts.append(adminArea)
                }
                
                let locationString = locationParts.isEmpty ? "Unknown Location" : locationParts.joined(separator: ", ")
                
                DispatchQueue.main.async {
                    self?.locationLabel.text = "📍 \(locationString)"
                    self?.locationLabel.isHidden = false
                }
            }
        }
    }
    
    private func formatRelativeTime(from date: Date) -> String {
        let now = Date()
        let timeInterval = now.timeIntervalSince(date)
        
        // Less than a minute
        if timeInterval < 60 {
            return "Just now"
        }
        
        // Less than an hour
        if timeInterval < 3600 {
            let minutes = Int(timeInterval / 60)
            return "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        }
        
        // Less than a day
        if timeInterval < 86400 {
            let hours = Int(timeInterval / 3600)
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        }
        
        // Less than a week
        if timeInterval < 604800 {
            let days = Int(timeInterval / 86400)
            return "\(days) day\(days == 1 ? "" : "s") ago"
        }
        
        // More than a week - show actual date
        return DateFormatter.postFormatter.string(from: date)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        // Reset image view image
        postImageView.image = nil
        
        // Cancel any outstanding image request
        imageLoadTask?.cancel()
        
        // Cancel any ongoing geocoding
        geocoder.cancelGeocode()
        
        // Reset labels
        locationLabel.text = nil
        locationLabel.isHidden = true
    }
}

// MARK: - DateFormatter Extension
extension DateFormatter {
    static var postFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

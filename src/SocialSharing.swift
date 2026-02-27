import Foundation
import Social

class SocialManager: ObservableObject {
    @Published var isSharing = false
    @Published var shareError: String?

    func shareRun(_ run: RunSummary, from viewController: UIViewController) {
        isSharing = true
        shareError = nil

        let shareText = "Just completed a \(String(format: "%.1f", run.distance))km run in \(formatDuration(run.duration)) with an average pace of \(formatPace(run.avgPace)). #RunningApp #Fitness"

        let activityVC = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )

        // Exclude certain activities if needed
        activityVC.excludedActivityTypes = [
            .airDrop,
            .assignToContact,
            .saveToCameraRoll
        ]

        activityVC.completionWithItemsHandler = { _, success, _, error in
            DispatchQueue.main.async {
                self.isSharing = false
                if let error = error {
                    self.shareError = error.localizedDescription
                } else if !success {
                    self.shareError = "Share cancelled"
                }
            }
        }

        viewController.present(activityVC, animated: true)
    }

    func shareRunWithPhoto(_ run: RunSummary, photo: UIImage, from viewController: UIViewController) {
        isSharing = true
        shareError = nil

        let shareText = "Just completed a \(String(format: "%.1f", run.distance))km run in \(formatDuration(run.duration)) with an average pace of \(formatPace(run.avgPace)). #RunningApp #Fitness"

        let activityVC = UIActivityViewController(
            activityItems: [shareText, photo],
            applicationActivities: nil
        )

        activityVC.completionWithItemsHandler = { _, success, _, error in
            DispatchQueue.main.async {
                self.isSharing = false
                if let error = error {
                    self.shareError = error.localizedDescription
                } else if !success {
                    self.shareError = "Share cancelled"
                }
            }
        }

        viewController.present(activityVC, animated: true)
    }

    func shareToSocialMedia(_ run: RunSummary, platform: SocialPlatform, from viewController: UIViewController) {
        switch platform {
        case .facebook:
            shareToFacebook(run: run, from: viewController)
        case .twitter:
            shareToTwitter(run: run, from: viewController)
        case .instagram:
            shareToInstagram(run: run, from: viewController)
        }
    }

    private func shareToFacebook(run: RunSummary, from viewController: UIViewController) {
        // Facebook sharing logic (requires Facebook SDK)
        // This is a placeholder implementation
        let shareText = "Just completed a \(String(format: "%.1f", run.distance))km run in \(formatDuration(run.duration)) with an average pace of \(formatPace(run.avgPace)). #RunningApp #Fitness"
        print("Sharing to Facebook: \(shareText)")
    }

    private func shareToTwitter(run: RunSummary, from viewController: UIViewController) {
        // Twitter sharing logic (requires Twitter SDK or URL scheme)
        let shareText = "Just completed a \(String(format: "%.1f", run.distance))km run in \(formatDuration(run.duration)) with an average pace of \(formatPace(run.avgPace)). #RunningApp #Fitness"
        print("Sharing to Twitter: \(shareText)")
    }

    private func shareToInstagram(run: RunSummary, from viewController: UIViewController) {
        // Instagram sharing logic (requires Instagram SDK or URL scheme)
        let shareText = "Just completed a \(String(format: "%.1f", run.distance))km run in \(formatDuration(run.duration)) with an average pace of \(formatPace(run.avgPace)). #RunningApp #Fitness"
        print("Sharing to Instagram: \(shareText)")
    }

    func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    func formatPace(_ pace: Double) -> String {
        return String(format: "%.2f", pace) + " min/km"
    }
}

enum SocialPlatform: String, CaseIterable {
    case facebook = "Facebook"
    case twitter = "Twitter"
    case instagram = "Instagram"
    case whatsapp = "WhatsApp"
    case message = "Message"
}

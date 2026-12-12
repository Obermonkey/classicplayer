import AVFoundation
import MediaPlayer
import Observation
import SwiftUI

/// Reads and sets the system volume (the same one the side buttons change), ADR-0006.
/// Setting it only works through the slider inside an MPVolumeView that is part of the window.
@MainActor
@Observable
final class SystemVolume {
    private(set) var level: Float = AVAudioSession.sharedInstance().outputVolume

    @ObservationIgnored let hostView = MPVolumeView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
    @ObservationIgnored private var observation: NSKeyValueObservation?

    init() {
        observation = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new]) { [weak self] session, _ in
            let value = session.outputVolume
            Task { @MainActor in self?.level = value }
        }
    }

    func change(by delta: Float) {
        let target = min(max(level + delta, 0), 1)
        guard let slider = hostView.subviews.compactMap({ $0 as? UISlider }).first else { return }
        slider.setValue(target, animated: false)
        slider.sendActions(for: .valueChanged)
        level = target
    }
}

/// Puts the hidden volume view into the window. While it is on screen,
/// iOS also hides its own volume overlay, so our bar is the only one.
struct VolumeHostView: UIViewRepresentable {
    let volume: SystemVolume

    func makeUIView(context: Context) -> MPVolumeView {
        volume.hostView.alpha = 0.01
        return volume.hostView
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {}
}

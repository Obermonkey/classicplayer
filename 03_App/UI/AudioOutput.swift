import AVFoundation
import AVKit
import Observation
import SwiftUI

/// Current audio output and the system picker for switching it (T08).
/// Pairing new Bluetooth devices only works in the iOS settings; choosing among
/// paired ones works from inside the app through the system route picker.
@MainActor
@Observable
final class AudioOutput {
    /// Name of the current output, e.g. "iPhone" or the name of the headphones.
    private(set) var name: String = AudioOutput.currentName()

    @ObservationIgnored let pickerView = AVRoutePickerView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
    @ObservationIgnored private var observer: NSObjectProtocol?

    init() {
        pickerView.prioritizesVideoDevices = false
        observer = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.name = AudioOutput.currentName() }
        }
    }

    /// Opens the system list of outputs (iPhone, Bluetooth, AirPlay).
    func showPicker() {
        guard let button = pickerView.subviews.compactMap({ $0 as? UIButton }).first else { return }
        button.sendActions(for: .touchUpInside)
    }

    private static func currentName() -> String {
        guard let port = AVAudioSession.sharedInstance().currentRoute.outputs.first else { return "–" }
        switch port.portType {
        case .builtInSpeaker, .builtInReceiver: return "iPhone"
        default: return port.portName
        }
    }
}

/// Puts the hidden route picker into the window so it can be opened from the menu.
struct RoutePickerHost: UIViewRepresentable {
    let output: AudioOutput

    func makeUIView(context: Context) -> AVRoutePickerView {
        output.pickerView.alpha = 0.01
        return output.pickerView
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

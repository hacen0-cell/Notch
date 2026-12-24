import SwiftUI
import AppKit
import AVFoundation

@main
struct NothApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    var body: some Scene {
        WindowGroup { DashboardView().frame(minWidth: 820, minHeight: 560).preferredColorScheme(.dark) }
            .windowStyle(.hiddenTitleBar)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.appearance = NSAppearance(named: .darkAqua)
    }
}

struct DashboardView: View {
    @State private var selected = "Overview"
    @State private var notchEnabled = true
    @State private var launchAtLogin = false
    @State private var showFacePanel = false
    private let blue = Color(red: 0.20, green: 0.55, blue: 1.0)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.045, blue: 0.075), .black, Color(red: 0.025, green: 0.07, blue: 0.13)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            Circle().fill(blue.opacity(0.12)).frame(width: 420).blur(radius: 110).offset(x: 310, y: -220)
            HStack(spacing: 0) {
                sidebar
                VStack(alignment: .leading, spacing: 22) {
                    header
                    if selected == "Overview" { overview }
                    else if selected == "Face ID" { faceView }
                    else if selected == "Dynamic Notch" { notchView }
                    else { settingsView }
                    Spacer(minLength: 0)
                }.padding(30).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }.padding(14)
        }
        .sheet(isPresented: $showFacePanel) { FaceSetupSheet().preferredColorScheme(.dark) }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "viewfinder").font(.system(size: 19, weight: .semibold)).foregroundStyle(blue).frame(width: 42, height: 42).background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 1) { Text("NØTH").font(.system(size: 18, weight: .bold, design: .rounded)); Text("LIQUID GLASS").font(.system(size: 8, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.4)) }
            }.padding(.bottom, 30)
            nav("Overview", "square.grid.2x2"); nav("Face ID", "faceid"); nav("Dynamic Notch", "capsule.portrait"); nav("Settings", "slider.horizontal.3")
            Spacer()
            HStack(spacing: 8) { Circle().fill(Color.green).frame(width: 7, height: 7); Text("LOCAL MODE").font(.system(size: 9, weight: .bold)).tracking(1.3).foregroundStyle(.white.opacity(0.5)) }.padding(12).frame(maxWidth: .infinity, alignment: .leading).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
        }.padding(18).frame(width: 205).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22)).overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.09), lineWidth: 1))
    }

    private func nav(_ title: String, _ icon: String) -> some View {
        Button { withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { selected = title } } label: {
            HStack(spacing: 12) { Image(systemName: icon).frame(width: 19); Text(title).font(.system(size: 12, weight: .medium)); Spacer() }
                .foregroundStyle(selected == title ? .white : .white.opacity(0.52)).padding(.horizontal, 12).padding(.vertical, 11)
                .background { if selected == title { RoundedRectangle(cornerRadius: 11).fill(blue.opacity(0.19)).overlay(RoundedRectangle(cornerRadius: 11).stroke(blue.opacity(0.32), lineWidth: 1)) } }
        }.buttonStyle(.plain)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) { Text(selected).font(.system(size: 27, weight: .bold, design: .rounded)); Text("Your Mac, with a new layer of intelligence.").font(.system(size: 11)).foregroundStyle(.white.opacity(0.48)) }
            Spacer()
            HStack(spacing: 8) { Image(systemName: "lock.shield").foregroundStyle(blue); Text("ON-DEVICE").font(.system(size: 9, weight: .bold)).tracking(1.2) }.padding(.horizontal, 13).padding(.vertical, 9).background(.ultraThinMaterial, in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.1)))
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 24).fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [blue.opacity(0.16), .clear, .white.opacity(0.035)], startPoint: .topLeading, endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 24).stroke(LinearGradient(colors: [.white.opacity(0.24), .white.opacity(0.035), blue.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                VStack(spacing: 15) {
                    HStack { Text("DYNAMIC ISLAND PREVIEW").font(.system(size: 9, weight: .bold)).tracking(1.8).foregroundStyle(.white.opacity(0.46)); Spacer(); Text("LIVE PREVIEW").font(.system(size: 8, weight: .bold)).foregroundStyle(blue) }
                    NotchPreview()
                    Text("A floating glass experience for your Mac.").font(.system(size: 11)).foregroundStyle(.white.opacity(0.5))
                }.padding(24)
            }.frame(height: 220)
            HStack(spacing: 14) {
                featureCard("Face Recognition", "Local camera-based face matching", "faceid", "Setup Face ID") { showFacePanel = true }
                featureCard("Dynamic Notch", "Music, timer and quick controls", "capsule.portrait", "Customize") { selected = "Dynamic Notch" }
            }
            HStack(spacing: 8) { Image(systemName: "info.circle").foregroundStyle(blue); Text("Face matching in this preview is not enabled yet. NØTH cannot replace the macOS login screen.").font(.system(size: 10)).foregroundStyle(.white.opacity(0.55)) }.padding(13).frame(maxWidth: .infinity, alignment: .leading).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func featureCard(_ title: String, _ detail: String, _ icon: String, _ action: String, run: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon).font(.system(size: 21)).foregroundStyle(blue).padding(11).background(blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            Text(title).font(.system(size: 14, weight: .semibold)); Text(detail).font(.system(size: 10)).foregroundStyle(.white.opacity(0.48)).lineLimit(2)
            Button(action, action: run).font(.system(size: 10, weight: .semibold)).buttonStyle(.plain).foregroundStyle(blue)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(18).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.09)))
    }

    private var faceView: some View { VStack(alignment: .leading, spacing: 18) { FaceSetupSheet(); Text("macOS login authentication remains controlled by macOS. This feature is for NØTH's own interface only.").font(.system(size: 11)).foregroundStyle(.white.opacity(0.48)) } }
    private var notchView: some View {
        VStack(alignment: .leading, spacing: 18) {
            NotchPreview().frame(maxWidth: .infinity).padding(24).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22)).overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.1)))
            toggleRow("Show floating notch", "Keep the NØTH preview visible", isOn: $notchEnabled)
            Text("The always-on desktop notch window is planned for the next build. This first package includes the visual preview and controls.").font(.system(size: 11)).foregroundStyle(.white.opacity(0.48))
        }
    }
    private var settingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            toggleRow("Launch at login", "Start NØTH when you sign in", isOn: $launchAtLogin)
            toggleRow("Liquid Glass effects", "Blur, reflections and translucent layers", isOn: .constant(true))
            toggleRow("Show floating notch", "Display the notch experience", isOn: $notchEnabled)
            Text("Launch-at-login automation and persistent floating window will be added in a later build.").font(.system(size: 11)).foregroundStyle(.white.opacity(0.45))
        }.padding(20).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.1)))
    }
    private func toggleRow(_ title: String, _ detail: String, isOn: Binding<Bool>) -> some View {
        HStack { VStack(alignment: .leading, spacing: 4) { Text(title).font(.system(size: 12, weight: .semibold)); Text(detail).font(.system(size: 10)).foregroundStyle(.white.opacity(0.45)) }; Spacer(); Toggle("", isOn: isOn).labelsHidden().tint(blue) }.padding(14).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13))
    }
}

struct NotchPreview: View {
    @State private var expanded = false
    var body: some View {
        VStack(spacing: 0) {
            Button { withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) { expanded.toggle() } } label: {
                HStack(spacing: 13) {
                    Image(systemName: "waveform").foregroundStyle(Color.blue).font(.system(size: 13, weight: .semibold))
                    if expanded { Text("NØTH • NOW PLAYING").font(.system(size: 9, weight: .bold)).tracking(1.1); Spacer(); Image(systemName: "backward.fill"); Image(systemName: "pause.fill"); Image(systemName: "forward.fill") }
                    else { Capsule().fill(.white.opacity(0.22)).frame(width: 42, height: 4); Spacer(); Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.5)) }
                }.padding(.horizontal, 17).frame(width: expanded ? 340 : 190, height: 42)
            }.buttonStyle(.plain)
            if expanded { HStack { Text("Liquid Glass controls"); Spacer(); Text("00:00").monospacedDigit() }.font(.system(size: 9)).foregroundStyle(.white.opacity(0.55)).padding(.horizontal, 18).padding(.bottom, 13).transition(.opacity.combined(with: .move(edge: .top))) }
        }.background(.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(LinearGradient(colors: [.white.opacity(0.32), .white.opacity(0.04), .blue.opacity(0.28)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
            .shadow(color: .black.opacity(0.45), radius: 20, y: 10)
    }
}

struct FaceSetupSheet: View {
    @State private var cameraStatus = "Camera permission has not been requested"
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack { Image(systemName: "faceid").font(.system(size: 25)).foregroundStyle(.blue); VStack(alignment: .leading) { Text("Face Recognition").font(.system(size: 17, weight: .bold)); Text("Private, on-device setup").font(.system(size: 10)).foregroundStyle(.white.opacity(0.45)) } }
            Text("The camera can be used for a local face-recognition feature in a future build. No image is uploaded by this starter version.").font(.system(size: 11)).foregroundStyle(.white.opacity(0.65))
            HStack { Image(systemName: "camera"); Text(cameraStatus).font(.system(size: 10)); Spacer() }.padding(12).background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
            Button("Request camera access") { AVCameraPermission.request { granted in DispatchQueue.main.async { cameraStatus = granted ? "Camera access granted" : "Camera access denied — check System Settings" } } }.buttonStyle(.borderedProminent).tint(.blue)
            Text("This is not a replacement for Apple's secure login or Touch ID. Face matching is not included in this starter build.").font(.system(size: 10)).foregroundStyle(.orange.opacity(0.85))
        }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.1)))
    }
}

enum AVCameraPermission {
    static func request(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: completion(true)
        case .notDetermined: AVCaptureDevice.requestAccess(for: .video, completionHandler: completion)
        default: completion(false)
        }
    }
}

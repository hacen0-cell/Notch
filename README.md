# NØTH — Liquid Glass macOS starter

SwiftUI starter app for macOS: dark Liquid Glass-inspired interface, interactive Dynamic Notch preview, and camera-permission setup screen.

## Current v0.1 limitations
- Notch is an in-app preview, not yet a persistent overlay across the desktop.
- Camera permission works, but face enrollment/matching is not implemented yet.
- It cannot unlock the macOS login screen. macOS authentication remains controlled by Apple.
- Liquid Glass is simulated with materials and gradients available on macOS Sequoia; no macOS 26-only APIs are used.

## Build through GitHub (no local Xcode required)
1. Create a new GitHub repository named `noth-macos`.
2. Upload the contents of this folder to the repository root, including `.github`.
3. Open **Actions** and enable workflows if prompted.
4. Run **Build NØTH for macOS**, or push to `main`.
5. Download the `NØTH-macOS` artifact from the completed workflow run and unzip it.
6. Move `NØTH.app` to Applications. This is an ad-hoc signed personal build. macOS may block it initially; use Finder > Control-click > Open only if you trust the source.

The workflow currently builds for the macOS runner's default architecture. Universal Intel/Apple Silicon packaging can be added after the first build is verified.

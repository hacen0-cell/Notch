// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "NOTH", platforms: [.macOS(.v12)], products: [.executable(name: "NOTH", targets: ["NOTH"])], targets: [.executableTarget(name: "NOTH", path: "Sources/NOTH")])

// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Retro",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Retro",
            targets: ["Retro"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift", from: "2.0.0")
    ],
    targets: [
        .target(
            name: "Retro",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift")
            ]
        )
    ]
)

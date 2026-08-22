// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "LookinServer",
    platforms: [.macOS(.v10_14)],
    products: [
        .executable(name: "MacTest", targets: ["MacTest"]),
        .library(name: "LookinServerBase", targets: ["LookinServerBase"]),
        .library(name: "LookinServerShared", targets: ["LookinServerShared"]),
        .library(name: "LookinServerMac", targets: ["LookinServerMac", "LookinServerShared"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "LookinServerShared",
            dependencies: [
                .target(name: "LookinServerBase"),
          
                          ],
            path: "Src/Main/Shared",
            publicHeadersPath: "",
            cSettings: [
                .headerSearchPath("../../../LookinServerMac/Classes"),
                .headerSearchPath("**"),
                .headerSearchPath("Category"),
                .headerSearchPath("Message"),
                .headerSearchPath("Peertalk"),
            ],
            cxxSettings: [
                .define("SHOULD_COMPILE_LOOKIN_SERVER", to: "1"),
                .define("TARGET_OS_OSX", to: "1")
            ]
        ),
        .target(
            name: "LookinServerMac",
            dependencies: [
                .target(name: "LookinServerShared"),
                .target(name: "LookinServerBase")],
            path: "LookinServerMac/Classes",
            publicHeadersPath: "",
            cSettings: [
                .headerSearchPath("**"),
                .headerSearchPath("../../Src/Main/Shared"),
                .headerSearchPath("../../Src/Main/Shared/Category"),
                .headerSearchPath("../../Src/Main/Shared/Message"),
                .headerSearchPath("../../Src/Main/Shared/Peertalk"),
                .headerSearchPath("../../Src/Main/Server/Category"),
            ],
            cxxSettings: [
                .define("SHOULD_COMPILE_LOOKIN_SERVER", to: "1"),
                .define("TARGET_OS_OSX", to: "1")
            ]
        ),
        .target(
            name: "LookinServerBase",
            dependencies: [],
            path: "Src/Base",
            publicHeadersPath: "",
            cxxSettings: [
                .define("SHOULD_COMPILE_LOOKIN_SERVER", to: "1")
            ]
        ),
        .target(
            name: "MacTest",
            dependencies: ["LookinServerMac",
                           "LookinServerShared"],
            path: "MacTest",
            cSettings: [
                .headerSearchPath("**"),
                .headerSearchPath("../LookinServerMac/Classes"),
                .headerSearchPath("../Src/Main/Shared")
            ],
            cxxSettings: [
                .define("SHOULD_COMPILE_LOOKIN_SERVER", to: "1")
            ]
        )
    ]
)

---
summary: 'Review Module Refactoring: Practical Example guidance'
read_when:
  - 'planning work related to module refactoring: practical example'
  - 'debugging or extending features described here'
---

# Module Refactoring: Practical Example

## Starting Point: Extract HeimdallModels

Here's a concrete example of how to begin the refactoring with the first module extraction.

### Step 1: Create HeimdallModels Package

```bash
mkdir -p Core/HeimdallModels/Sources/HeimdallModels
mkdir -p Core/HeimdallModels/Tests/HeimdallModelsTests
```

### Step 2: Create Package.swift

```swift
// Core/HeimdallModels/Package.swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "HeimdallModels",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallModels",
            targets: ["HeimdallModels"]),
    ],
    dependencies: [
        // No dependencies! This is the foundation layer
    ],
    targets: [
        .target(
            name: "HeimdallModels",
            dependencies: [],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]),
        .testTarget(
            name: "HeimdallModelsTests",
            dependencies: ["HeimdallModels"]),
    ],
    swiftLanguageModes: [.v6]
)
```

### Step 3: Move Basic Types

Move these files from HeimdallCore to HeimdallModels:

```swift
// Core/HeimdallModels/Sources/HeimdallModels/WindowInfo.swift
import Foundation

public struct WindowInfo: Codable, Sendable {
    public let id: Int
    public let title: String?
    public let app: String
    public let bounds: CGRect
    public let isMinimized: Bool
    
    public init(id: Int, title: String?, app: String, bounds: CGRect, isMinimized: Bool) {
        self.id = id
        self.title = title
        self.app = app
        self.bounds = bounds
        self.isMinimized = isMinimized
    }
}
```

```swift
// Core/HeimdallModels/Sources/HeimdallModels/CaptureTypes.swift
import Foundation

public enum ImageFormat: String, Codable, Sendable {
    case png
    case jpeg
    case tiff
}

public enum CaptureMode: String, Codable, Sendable {
    case screen
    case window
    case area
}

public struct CaptureOptions: Codable, Sendable {
    public let format: ImageFormat
    public let mode: CaptureMode
    public let quality: Float
    
    public init(format: ImageFormat = .png, mode: CaptureMode = .screen, quality: Float = 1.0) {
        self.format = format
        self.mode = mode
        self.quality = quality
    }
}
```

```swift
// Core/HeimdallModels/Sources/HeimdallModels/HeimdallError.swift
import Foundation

public enum HeimdallError: Error, Sendable {
    case permissionDenied(String)
    case windowNotFound(Int)
    case captureFailure(String)
    case invalidInput(String)
    case timeout(TimeInterval)
    
    public var localizedDescription: String {
        switch self {
        case .permissionDenied(let permission):
            return "Permission denied: \(permission)"
        case .windowNotFound(let id):
            return "Window not found: \(id)"
        case .captureFailure(let reason):
            return "Capture failed: \(reason)"
        case .invalidInput(let input):
            return "Invalid input: \(input)"
        case .timeout(let duration):
            return "Operation timed out after \(duration) seconds"
        }
    }
}
```

### Step 4: Update HeimdallCore

```swift
// Core/HeimdallCore/Package.swift
dependencies: [
    .package(path: "../HeimdallModels"),  // Add this
    .package(path: "../../AXorcist"),
    // ... other deps
]

targets: [
    .target(
        name: "HeimdallCore",
        dependencies: [
            .product(name: "HeimdallModels", package: "HeimdallModels"),  // Add this
            // ... other deps
        ]
    )
]
```

### Step 5: Temporary Compatibility Layer

```swift
// Core/HeimdallCore/Sources/HeimdallCore/Compatibility.swift
// Temporary re-exports for backward compatibility
// Remove these after all code is migrated

@_exported import HeimdallModels

// This allows existing code to continue working:
// import HeimdallCore still provides access to WindowInfo, etc.
```

### Step 6: Gradual Migration

```swift
// Old code (still works during migration)
import HeimdallCore

func processWindow(_ window: WindowInfo) { }

// New code (preferred)
import HeimdallModels  // Import only what you need

func processWindow(_ window: WindowInfo) { }
```

## Measuring Success

### Before Extraction
```bash
# Change a model file
echo "// test" >> Core/HeimdallCore/Sources/HeimdallCore/Models/WindowInfo.swift
swift build 2>&1 | grep "Compiling" | wc -l
# Result: 700+ files recompile
```

### After Extraction
```bash
# Change a model file
echo "// test" >> Core/HeimdallModels/Sources/HeimdallModels/WindowInfo.swift
swift build 2>&1 | grep "Compiling" | wc -l
# Result: Only files that import HeimdallModels recompile (~50-100)
```

## Common Pitfalls to Avoid

### ❌ Don't: Create Circular Dependencies
```swift
// HeimdallModels/SomeType.swift
import HeimdallCore  // ❌ Models can't depend on Core!
```

### ✅ Do: Keep Dependencies Flowing Downward
```swift
// HeimdallCore/SomeService.swift
import HeimdallModels  // ✅ Core can depend on Models
```

### ❌ Don't: Move Too Much at Once
Moving 50 files in one PR makes review difficult and risky.

### ✅ Do: Move Incrementally
Move 5-10 related files at a time, test, then continue.

### ❌ Don't: Break Public API
```swift
// Removing without deprecation
// public struct WindowInfo  // ❌ Suddenly gone!
```

### ✅ Do: Maintain Compatibility
```swift
// HeimdallCore re-exports during migration
@_exported import HeimdallModels  // ✅ Still available
```

## Next Module: HeimdallProtocols

After HeimdallModels is stable, extract protocols:

```swift
// Core/HeimdallProtocols/Sources/HeimdallProtocols/CaptureService.swift
import HeimdallModels

public protocol CaptureService: Sendable {
    func captureScreen(options: CaptureOptions) async throws -> Data
    func captureWindow(id: Int, options: CaptureOptions) async throws -> Data
}

public protocol WindowService: Sendable {
    func listWindows() async throws -> [WindowInfo]
    func focusWindow(id: Int) async throws
    func minimizeWindow(id: Int) async throws
}
```

## Build Time Improvements

### Expected Timeline
- **Day 1**: Create HeimdallModels, move 10 files
  - Build improvement: 10-15% faster incremental builds
- **Day 2**: Move remaining model files (20 files)
  - Build improvement: 20-30% faster incremental builds
- **Week 1**: Complete HeimdallModels + HeimdallProtocols
  - Build improvement: 40-50% faster incremental builds

### Validation
```bash
# Create a build timing script
#!/bin/bash
echo "Testing incremental build time..."
echo "// Build test $(date)" >> Apps/CLI/Sources/heimdall/main.swift
time swift build -c debug 2>&1 | tail -1
git checkout Apps/CLI/Sources/heimdall/main.swift
```

Run this before and after each extraction to measure improvement.

## Module Checklist

Before considering a module extraction complete:

- [ ] Package.swift is minimal (no unnecessary dependencies)
- [ ] All types are properly marked with access control
- [ ] Sendable conformance added where appropriate
- [ ] No circular dependencies exist
- [ ] Tests are passing
- [ ] Build time improved measurably
- [ ] Backward compatibility maintained
- [ ] Documentation updated
- [ ] CI/CD still green
- [ ] Team notified of changes

## Conclusion

Start small, measure everything, and maintain compatibility. The first module extraction (HeimdallModels) should take 1-2 days and immediately improve build times by 20-30%. Each subsequent extraction becomes easier as the pattern is established.

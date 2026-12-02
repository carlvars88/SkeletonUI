# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

SkeletonUI is a standalone Swift Package: a native SwiftUI skeleton-loading library (shimmering placeholder views for loading states). Zero dependencies, pure SwiftUI. Platforms: iOS 14+/macOS 11+/tvOS 14+/watchOS 7+/visionOS 1+ (per `Package.swift`), though the README advertises iOS 16+/macOS 13+ as the practical baseline.

## Commands

```bash
swift build
swift test
swift test --filter SkeletonUITests/test_defaultConfiguration_hasExpectedSpeed
swift build -c release
```

## Architecture

The public API is a single `View` extension plus a small modifier/config stack, all under `Sources/SkeletonUI/`:

```
View.skeleton(active:config:)   (View+Skeleton.swift — the public entry point)
     ↓
SkeletonModifier                (ViewModifier — fades content out, overlays ShimmerView clipped to a shape)
     ↓
ShimmerView                     (GeometryReader-based animated gradient band over a persistent base fill)
     ↑
SkeletonConfiguration           (colors, speed, shape — consumed by both of the above)
SkeletonShape                   (.rectangle(cornerRadius:), .circle, .capsule)
```

Everything in `Sources/SkeletonUI/` is wrapped in `#if canImport(SwiftUI)`; `SkeletonUIFallback.swift` provides an empty `#else` stub so the package still compiles on platforms without SwiftUI (relevant to SPI/CI builds).

### ShimmerView mechanics

`ShimmerView` (Sources/SkeletonUI/ShimmerView.swift) renders a persistent base-color fill with a narrower gradient "highlight" band swept across it via animated `.offset`, rather than animating a single sweeping base→highlight→base gradient. This is deliberate: a persistent base means the container is never left fully uncovered mid-loop. The offset formula (`offset(phase) = -bandWidth + phase * (bandWidth + width)`) is tuned so the band's loop endpoints sit fully off-screen in both directions — see the comment in that file before changing the band width fraction or offset math, as it's easy to reintroduce a visible pop/snap at the loop boundary.

### SkeletonConfiguration shape

`cornerRadius` is not a stored property — corner radius lives solely on `SkeletonShape.rectangle(cornerRadius:)`. There is a single `SkeletonConfiguration` initializer (`baseColor:`, `highlightColor:`, `speed:`, `shape:`); a separate `cornerRadius:`-only init was removed as dead/ambiguous surface area since nothing called it. To get a custom corner radius, pass `shape: .rectangle(cornerRadius:)` directly.

As of this writing there's no Reduce Motion / accessibility handling anywhere in `Sources/` — no `isAnimated`, no `.reducedMotion` preset, no `@Environment(\.accessibilityReduceMotion)` usage. README and tests were previously out of sync with the source (referencing a nonexistent `isLoading:` param, `animationDuration`/`isAnimated`, `.reducedMotion`); both have been reconciled to the current `active:`/`speed:`/`shape:` API. If Reduce Motion support gets added later, it's new functionality, not a doc fix.

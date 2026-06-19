import CoreGraphics
import Foundation
import HeimdallAutomationKit
import HeimdallFoundation

extension HeimdallBridgeClient {
    public func captureScreen(
        displayIndex: Int?,
        visualizerMode: CaptureVisualizerMode = .screenshotFlash,
        scale: CaptureScalePreference = .logical1x) async throws -> CaptureResult
    {
        let payload = HeimdallBridgeCaptureScreenRequest(
            displayIndex: displayIndex,
            visualizerMode: visualizerMode,
            scale: scale)
        let response = try await self.send(.captureScreen(payload))
        return try Self.unwrapCapture(from: response)
    }

    public func captureWindow(
        appIdentifier: String,
        windowIndex: Int?,
        visualizerMode: CaptureVisualizerMode = .screenshotFlash,
        scale: CaptureScalePreference = .logical1x) async throws -> CaptureResult
    {
        let payload = HeimdallBridgeCaptureWindowRequest(
            appIdentifier: appIdentifier,
            windowIndex: windowIndex,
            windowId: nil,
            visualizerMode: visualizerMode,
            scale: scale)
        let response = try await self.send(.captureWindow(payload))
        return try Self.unwrapCapture(from: response)
    }

    public func captureWindow(
        windowID: CGWindowID,
        visualizerMode: CaptureVisualizerMode = .screenshotFlash,
        scale: CaptureScalePreference = .logical1x) async throws -> CaptureResult
    {
        let payload = HeimdallBridgeCaptureWindowRequest(
            appIdentifier: "",
            windowIndex: nil,
            windowId: Int(windowID),
            visualizerMode: visualizerMode,
            scale: scale)
        let response = try await self.send(.captureWindow(payload))
        return try Self.unwrapCapture(from: response)
    }

    public func captureFrontmost(
        visualizerMode: CaptureVisualizerMode = .screenshotFlash,
        scale: CaptureScalePreference = .logical1x) async throws -> CaptureResult
    {
        let payload = HeimdallBridgeCaptureFrontmostRequest(visualizerMode: visualizerMode, scale: scale)
        let response = try await self.send(.captureFrontmost(payload))
        return try Self.unwrapCapture(from: response)
    }

    public func captureArea(
        _ rect: CGRect,
        visualizerMode: CaptureVisualizerMode = .screenshotFlash,
        scale: CaptureScalePreference = .logical1x) async throws -> CaptureResult
    {
        let payload = HeimdallBridgeCaptureAreaRequest(rect: rect, visualizerMode: visualizerMode, scale: scale)
        let response = try await self.send(.captureArea(payload))
        return try Self.unwrapCapture(from: response)
    }

    public func detectElements(
        in imageData: Data,
        snapshotId: String?,
        windowContext: WindowContext?,
        requestTimeoutSec: TimeInterval? = nil) async throws -> ElementDetectionResult
    {
        let payload = HeimdallBridgeDetectElementsRequest(
            imageData: imageData,
            snapshotId: snapshotId,
            windowContext: windowContext)
        let response = try await self.send(.detectElements(payload), timeoutSec: requestTimeoutSec)
        switch response {
        case let .elementDetection(result):
            return result
        case let .error(envelope):
            throw envelope
        default:
            throw HeimdallBridgeErrorEnvelope(code: .invalidRequest, message: "Unexpected detectElements response")
        }
    }

    public func inspectAccessibilityTree(
        windowContext: WindowContext?,
        requestTimeoutSec: TimeInterval? = nil) async throws -> ElementDetectionResult
    {
        let payload = HeimdallBridgeInspectAccessibilityTreeRequest(windowContext: windowContext)
        let response = try await self.send(.inspectAccessibilityTree(payload), timeoutSec: requestTimeoutSec)
        switch response {
        case let .elementDetection(result):
            return result
        case let .error(envelope):
            throw envelope
        default:
            throw HeimdallBridgeErrorEnvelope(
                code: .invalidRequest,
                message: "Unexpected inspectAccessibilityTree response")
        }
    }

    private static func unwrapCapture(from response: HeimdallBridgeResponse) throws -> CaptureResult {
        switch response {
        case let .capture(result):
            return result
        case let .error(envelope):
            throw envelope
        default:
            throw HeimdallBridgeErrorEnvelope(code: .invalidRequest, message: "Unexpected capture response")
        }
    }
}

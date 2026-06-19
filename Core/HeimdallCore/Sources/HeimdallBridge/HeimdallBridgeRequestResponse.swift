import CoreGraphics
import Foundation
import HeimdallAutomationKit

public enum HeimdallBridgeRequest: Codable, Sendable {
    case handshake(HeimdallBridgeHandshake)
    case permissionsStatus
    case requestPostEventPermission
    case daemonStatus
    case daemonStop
    case daemonStopIf(HeimdallBridgeDaemonStopRequest)
    case browserStatus(HeimdallBridgeBrowserChannelRequest)
    case browserConnect(HeimdallBridgeBrowserChannelRequest)
    case browserDisconnect
    case browserExecute(HeimdallBridgeBrowserExecuteRequest)
    case captureScreen(HeimdallBridgeCaptureScreenRequest)
    case captureWindow(HeimdallBridgeCaptureWindowRequest)
    case captureFrontmost(HeimdallBridgeCaptureFrontmostRequest)
    case captureArea(HeimdallBridgeCaptureAreaRequest)
    case detectElements(HeimdallBridgeDetectElementsRequest)
    case inspectAccessibilityTree(HeimdallBridgeInspectAccessibilityTreeRequest)
    case desktopObservation(DesktopObservationRequest)
    case click(HeimdallBridgeClickRequest)
    case type(HeimdallBridgeTypeRequest)
    case typeActions(HeimdallBridgeTypeActionsRequest)
    case targetedTypeActions(HeimdallBridgeTargetedTypeActionsRequest)
    case setValue(HeimdallBridgeSetValueRequest)
    case performAction(HeimdallBridgePerformActionRequest)
    case scroll(HeimdallBridgeScrollRequest)
    case hotkey(HeimdallBridgeHotkeyRequest)
    case targetedHotkey(HeimdallBridgeTargetedHotkeyRequest)
    case targetedClick(HeimdallBridgeTargetedClickRequest)
    case swipe(HeimdallBridgeSwipeRequest)
    case drag(HeimdallBridgeDragRequest)
    case moveMouse(HeimdallBridgeMoveMouseRequest)
    case waitForElement(HeimdallBridgeWaitRequest)
    case listWindows(HeimdallBridgeWindowTargetRequest)
    case focusWindow(HeimdallBridgeWindowTargetRequest)
    case moveWindow(HeimdallBridgeWindowMoveRequest)
    case resizeWindow(HeimdallBridgeWindowResizeRequest)
    case setWindowBounds(HeimdallBridgeWindowBoundsRequest)
    case closeWindow(HeimdallBridgeWindowTargetRequest)
    case minimizeWindow(HeimdallBridgeWindowTargetRequest)
    case maximizeWindow(HeimdallBridgeWindowTargetRequest)
    case getFocusedWindow
    case listApplications
    case findApplication(HeimdallBridgeAppIdentifierRequest)
    case getFrontmostApplication
    case isApplicationRunning(HeimdallBridgeAppIdentifierRequest)
    case launchApplication(HeimdallBridgeAppIdentifierRequest)
    case launchApplicationWithOptions(ApplicationLaunchRequest)
    case relaunchApplicationWithOptions(ApplicationRelaunchRequest)
    case activateApplication(HeimdallBridgeAppIdentifierRequest)
    case quitApplication(HeimdallBridgeQuitAppRequest)
    case hideApplication(HeimdallBridgeAppIdentifierRequest)
    case unhideApplication(HeimdallBridgeAppIdentifierRequest)
    case hideOtherApplications(HeimdallBridgeAppIdentifierRequest)
    case showAllApplications
    case listMenus(HeimdallBridgeMenuListRequest)
    case listFrontmostMenus
    case clickMenuItem(HeimdallBridgeMenuClickRequest)
    case clickMenuItemByName(HeimdallBridgeMenuClickByNameRequest)
    case listMenuExtras
    case clickMenuExtra(HeimdallBridgeMenuBarClickByNameRequest)
    case menuExtraOpenMenuFrame(HeimdallBridgeMenuExtraOpenRequest)
    case listMenuBarItems(Bool)
    case clickMenuBarItemNamed(HeimdallBridgeMenuBarClickByNameRequest)
    case clickMenuBarItemIndex(HeimdallBridgeMenuBarClickByIndexRequest)
    case listDockItems(HeimdallBridgeDockListRequest)
    case launchDockItem(HeimdallBridgeDockLaunchRequest)
    case rightClickDockItem(HeimdallBridgeDockRightClickRequest)
    case hideDock
    case showDock
    case isDockHidden
    case findDockItem(HeimdallBridgeDockFindRequest)
    case dialogFindActive(HeimdallBridgeDialogFindRequest)
    case dialogClickButton(HeimdallBridgeDialogClickButtonRequest)
    case dialogEnterText(HeimdallBridgeDialogEnterTextRequest)
    case dialogHandleFile(HeimdallBridgeDialogHandleFileRequest)
    case dialogDismiss(HeimdallBridgeDialogDismissRequest)
    case dialogListElements(HeimdallBridgeDialogFindRequest)
    case createSnapshot(HeimdallBridgeCreateSnapshotRequest)
    case storeDetectionResult(HeimdallBridgeStoreDetectionRequest)
    case getDetectionResult(HeimdallBridgeGetDetectionRequest)
    case storeScreenshot(HeimdallBridgeStoreScreenshotRequest)
    case storeAnnotatedScreenshot(HeimdallBridgeStoreAnnotatedScreenshotRequest)
    case listSnapshots
    case getMostRecentSnapshot(HeimdallBridgeGetMostRecentSnapshotRequest)
    case invalidateImplicitLatestSnapshot(HeimdallBridgeInvalidateImplicitLatestSnapshotRequest)
    case cleanSnapshot(HeimdallBridgeCleanSnapshotRequest)
    case cleanSnapshotsOlderThan(HeimdallBridgeCleanSnapshotsOlderRequest)
    case cleanAllSnapshots
    case appleScriptProbe
}

extension HeimdallBridgeRequest {
    public var operation: HeimdallBridgeOperation {
        switch self {
        case .handshake: .permissionsStatus
        case .permissionsStatus: .permissionsStatus
        case .requestPostEventPermission: .requestPostEventPermission
        case .daemonStatus: .daemonStatus
        case .daemonStop: .daemonStop
        case .daemonStopIf: .daemonStop
        case .browserStatus: .browserStatus
        case .browserConnect: .browserConnect
        case .browserDisconnect: .browserDisconnect
        case .browserExecute: .browserExecute
        case .captureScreen: .captureScreen
        case .captureWindow: .captureWindow
        case .captureFrontmost: .captureFrontmost
        case .captureArea: .captureArea
        case .detectElements: .detectElements
        case .inspectAccessibilityTree: .inspectAccessibilityTree
        case .desktopObservation: .desktopObservation
        case .click: .click
        case .type: .type
        case .typeActions: .typeActions
        case .targetedTypeActions: .targetedTypeActions
        case .setValue: .setValue
        case .performAction: .performAction
        case .scroll: .scroll
        case .hotkey: .hotkey
        case .targetedHotkey: .targetedHotkey
        case let .targetedClick(payload):
            payload.targetWindowID == nil ? .targetedClick : .exactWindowTargetedClick
        case .swipe: .swipe
        case .drag: .drag
        case .moveMouse: .moveMouse
        case .waitForElement: .waitForElement
        case .listWindows: .listWindows
        case .focusWindow: .focusWindow
        case .moveWindow: .moveWindow
        case .resizeWindow: .resizeWindow
        case .setWindowBounds: .setWindowBounds
        case .closeWindow: .closeWindow
        case .minimizeWindow: .minimizeWindow
        case .maximizeWindow: .maximizeWindow
        case .getFocusedWindow: .getFocusedWindow
        case .listApplications: .listApplications
        case .findApplication: .findApplication
        case .getFrontmostApplication: .getFrontmostApplication
        case .isApplicationRunning: .isApplicationRunning
        case .launchApplication: .launchApplication
        case .launchApplicationWithOptions: .launchApplicationWithOptions
        case .relaunchApplicationWithOptions: .relaunchApplicationWithOptions
        case .activateApplication: .activateApplication
        case .quitApplication: .quitApplication
        case .hideApplication: .hideApplication
        case .unhideApplication: .unhideApplication
        case .hideOtherApplications: .hideOtherApplications
        case .showAllApplications: .showAllApplications
        case .listMenus: .listMenus
        case .listFrontmostMenus: .listFrontmostMenus
        case .clickMenuItem: .clickMenuItem
        case .clickMenuItemByName: .clickMenuItemByName
        case .listMenuExtras: .listMenuExtras
        case .clickMenuExtra: .clickMenuExtra
        case .menuExtraOpenMenuFrame: .menuExtraOpenMenuFrame
        case .listMenuBarItems: .listMenuBarItems
        case .clickMenuBarItemNamed: .clickMenuBarItemNamed
        case .clickMenuBarItemIndex: .clickMenuBarItemIndex
        case .listDockItems: .listDockItems
        case .launchDockItem: .launchDockItem
        case .rightClickDockItem: .rightClickDockItem
        case .hideDock: .hideDock
        case .showDock: .showDock
        case .isDockHidden: .isDockHidden
        case .findDockItem: .findDockItem
        case .dialogFindActive: .dialogFindActive
        case .dialogClickButton: .dialogClickButton
        case .dialogEnterText: .dialogEnterText
        case .dialogHandleFile: .dialogHandleFile
        case .dialogDismiss: .dialogDismiss
        case .dialogListElements: .dialogListElements
        case .createSnapshot: .createSnapshot
        case .storeDetectionResult: .storeDetectionResult
        case .getDetectionResult: .getDetectionResult
        case .storeScreenshot: .storeScreenshot
        case .storeAnnotatedScreenshot: .storeAnnotatedScreenshot
        case .listSnapshots: .listSnapshots
        case .getMostRecentSnapshot: .getMostRecentSnapshot
        case .invalidateImplicitLatestSnapshot: .invalidateImplicitLatestSnapshot
        case .cleanSnapshot: .cleanSnapshot
        case .cleanSnapshotsOlderThan: .cleanSnapshotsOlderThan
        case .cleanAllSnapshots: .cleanAllSnapshots
        case .appleScriptProbe: ._appleScriptProbe
        }
    }
}

public enum HeimdallBridgeResponse: Codable, Sendable {
    case handshake(HeimdallBridgeHandshakeResponse)
    case permissionsStatus(PermissionsStatus)
    case daemonStatus(HeimdallDaemonStatus)
    case browserStatus(HeimdallBridgeBrowserStatus)
    case browserToolResponse(HeimdallBridgeBrowserToolResponse)
    case capture(CaptureResult)
    case elementDetection(ElementDetectionResult)
    case desktopObservation(DesktopObservationResult)
    case ok
    case waitResult(WaitForElementResult)
    case windows([ServiceWindowInfo])
    case window(ServiceWindowInfo?)
    case applications([ServiceApplicationInfo])
    case application(ServiceApplicationInfo)
    case bool(Bool)
    case typeResult(TypeResult)
    case elementActionResult(ElementActionResult)
    case clickResult(ClickResult)
    case menuStructure(MenuStructure)
    case menuExtras([MenuExtraInfo])
    case menuBarItems([MenuBarItemInfo])
    case dockItems([DockItem])
    case dockItem(DockItem?)
    case rect(CGRect?)
    case dialogInfo(DialogInfo)
    case dialogElements(DialogElements)
    case dialogResult(DialogActionResult)
    case snapshotId(String)
    case snapshots([SnapshotInfo])
    case detection(ElementDetectionResult)
    case int(Int)
    case error(HeimdallBridgeErrorEnvelope)
}

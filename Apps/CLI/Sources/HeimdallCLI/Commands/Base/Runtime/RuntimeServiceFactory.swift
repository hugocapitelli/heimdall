import HeimdallAutomation
import HeimdallCore

@MainActor
enum RuntimeServiceFactory {
    static func makeLocalServices(options: CommandRuntimeOptions) -> HeimdallServices {
        HeimdallServices(
            snapshotManager: SnapshotManager(
                desktopMutationWatermarkStore: DesktopMutationWatermarkStore()
            ),
            inputPolicy: HeimdallAutomation.ConfigurationManager.shared.getUIInputPolicy(
                cliStrategy: options.inputStrategy
            )
        )
    }
}

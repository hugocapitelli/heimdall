import Commander

/// Manage and request system permissions
struct PermissionCommand: ParsableCommand {
    static let commandDescription = CommandDescription(
        commandName: "permission",
        abstract: "Manage system permissions for Heimdall",
        discussion: """
        Request and check system permissions required by Heimdall.

        EXAMPLES:
          # Check current permission status
          heimdall agent permission status

          # Request screen recording permission
          heimdall agent permission request-screen-recording

          # Request accessibility permission
          heimdall agent permission request-accessibility

          # Request event-synthesizing permission for background input
          heimdall agent permission request-event-synthesizing
        """,
        subcommands: [
            StatusSubcommand.self,
            RequestScreenRecordingSubcommand.self,
            RequestAccessibilitySubcommand.self,
            RequestEventSynthesizingSubcommand.self
        ],
        defaultSubcommand: StatusSubcommand.self
    )
}

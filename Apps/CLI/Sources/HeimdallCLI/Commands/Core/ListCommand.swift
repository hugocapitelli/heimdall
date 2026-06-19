import Commander
import Foundation
import HeimdallCore

/// List running applications, windows, or check system permissions.
@MainActor
struct ListCommand: ParsableCommand {
    static let commandDescription = CommandDescription(
        commandName: "list",
        abstract: "List running applications, windows, or check permissions",
        discussion: """
        SYNOPSIS:
          heimdall list SUBCOMMAND [OPTIONS]

        EXAMPLES:
          heimdall list                                  # List all applications (default)
          heimdall list apps                             # List all running applications
          heimdall list apps --json                      # Output as JSON

          heimdall list windows --app Safari             # List Safari windows
          heimdall list windows --app "Visual Studio Code"
          heimdall list windows --app Chrome --include-details bounds,ids

          heimdall list menubar                          # List menu bar items
          heimdall list menubar --json                   # Output as JSON

          heimdall list permissions                      # Check permissions

          heimdall list screens                          # List all displays
          heimdall list screens --json                   # Output as JSON

        SUBCOMMANDS:
          apps          List all running applications with process IDs
          windows       List windows for a specific application
          permissions   Check permissions required for Heimdall
          menubar       List all menu bar items (status icons)
          screens       List all available displays/monitors
        """,
        subcommands: [
            AppsSubcommand.self,
            WindowsSubcommand.self,
            PermissionsSubcommand.self,
            MenuBarSubcommand.self,
            ScreensSubcommand.self,
        ],
        defaultSubcommand: AppsSubcommand.self
    )

    func run() async throws {
        // Root command doesn’t do anything; subcommands handle the work.
    }
}

extension ListCommand {
    // MARK: - Permissions

    @MainActor

    struct PermissionsSubcommand: OutputFormattable, RuntimeOptionsConfigurable {
        @RuntimeStorage private var runtime: CommandRuntime?
        var runtimeOptions = CommandRuntimeOptions()

        private var resolvedRuntime: CommandRuntime {
            guard let runtime else {
                preconditionFailure("CommandRuntime must be configured before accessing runtime resources")
            }
            return runtime
        }

        private var logger: Logger {
            self.resolvedRuntime.logger
        }

        var outputLogger: Logger {
            self.logger
        }

        var jsonOutput: Bool {
            self.runtime?.configuration.jsonOutput ?? self.runtimeOptions.jsonOutput
        }

        @MainActor
        mutating func run(using runtime: CommandRuntime) async throws {
            self.runtime = runtime
            self.logger.setJsonOutputMode(self.jsonOutput)

            let permissions = await PermissionHelpers.getCurrentPermissions(services: runtime.services)

            if self.jsonOutput {
                outputSuccessCodable(
                    data: PermissionsStatusPayload(permissions: permissions),
                    logger: self.outputLogger
                )
            } else {
                Swift.print("Heimdall Permissions:")
                Swift.print("---------------------")
                for permission in permissions {
                    Swift.print("• \(PermissionHelpers.formatPermissionStatus(permission))")
                    if !permission.isGranted {
                        Swift.print("    Grant via: \(permission.grantInstructions)")
                    }
                }
            }
        }
    }

    private struct PermissionsStatusPayload: Codable {
        let permissions: [PermissionHelpers.PermissionInfo]
    }

    // MARK: - Menu Bar

    @MainActor

    struct MenuBarSubcommand: ErrorHandlingCommand, OutputFormattable, RuntimeOptionsConfigurable {
        @RuntimeStorage private var runtime: CommandRuntime?
        var runtimeOptions = CommandRuntimeOptions()

        private var resolvedRuntime: CommandRuntime {
            guard let runtime else {
                preconditionFailure("CommandRuntime must be configured before accessing runtime resources")
            }
            return runtime
        }

        private var services: any HeimdallServiceProviding {
            self.resolvedRuntime.services
        }

        private var logger: Logger {
            self.resolvedRuntime.logger
        }

        var outputLogger: Logger {
            self.logger
        }

        var jsonOutput: Bool {
            self.runtime?.configuration.jsonOutput ?? self.runtimeOptions.jsonOutput
        }

        @MainActor
        mutating func run(using runtime: CommandRuntime) async throws {
            self.runtime = runtime
            self.logger.setJsonOutputMode(self.jsonOutput)

            do {
                let items = try await MenuServiceBridge.listMenuBarItems(menu: self.services.menu)
                if self.jsonOutput {
                    MenuBarItemListOutput.outputJSON(items: items, logger: self.outputLogger)
                } else {
                    MenuBarItemListOutput.display(items)
                }
            } catch {
                self.handleError(error)
                throw ExitCode(1)
            }
        }
    }
}

// MARK: - Subcommand Conformances

@MainActor
extension ListCommand.PermissionsSubcommand: ParsableCommand {
    nonisolated(unsafe) static var commandDescription: CommandDescription {
        MainActorCommandDescription.describe {
            CommandDescription(
                commandName: "permissions",
                abstract: "Check permissions required for Heimdall"
            )
        }
    }
}

extension ListCommand.PermissionsSubcommand: AsyncRuntimeCommand {}

@MainActor
extension ListCommand.MenuBarSubcommand: ParsableCommand {
    nonisolated(unsafe) static var commandDescription: CommandDescription {
        MainActorCommandDescription.describe {
            CommandDescription(
                commandName: "menubar",
                abstract: "List all menu bar items (status icons)"
            )
        }
    }
}

extension ListCommand.MenuBarSubcommand: AsyncRuntimeCommand {}

@MainActor
extension ListCommand.MenuBarSubcommand: CommanderBindableCommand {
    mutating func applyCommanderValues(_ values: CommanderBindableValues) throws {
        _ = values
    }
}

@MainActor
extension ListCommand.ScreensSubcommand: ParsableCommand {
    nonisolated(unsafe) static var commandDescription: CommandDescription {
        MainActorCommandDescription.describe {
            CommandDescription(
                commandName: "screens",
                abstract: "List all displays/monitors"
            )
        }
    }
}

extension ListCommand.ScreensSubcommand: AsyncRuntimeCommand {}

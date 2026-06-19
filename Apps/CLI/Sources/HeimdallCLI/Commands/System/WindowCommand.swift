import Commander

/// Manipulate application windows with various actions
@MainActor
struct WindowCommand: ParsableCommand {
    static let commandDescription = CommandDescription(
        commandName: "window",
        abstract: "Manipulate application windows",
        discussion: """
        SYNOPSIS:
          heimdall window SUBCOMMAND [OPTIONS]

        DESCRIPTION:
          Provides window manipulation capabilities including closing, minimizing,
          maximizing, moving, resizing, and focusing windows.

        EXAMPLES:
          # Close a window
          heimdall window close --app Safari
          heimdall window close --app Safari --window-title "GitHub"
          heimdall window close --window-id 12345

          # Minimize/maximize windows
          heimdall window minimize --app Finder
          heimdall window maximize --app Terminal

          # Move and resize windows
          heimdall window move --app TextEdit --x 100 --y 100
          heimdall window resize --app Safari --width 1200 --height 800
          heimdall window set-bounds --app Chrome --x 50 --y 50 --width 1024 --height 768

          # Focus a window
          heimdall window focus --app "Visual Studio Code"
          heimdall window focus --app Safari --window-title "Apple"
          heimdall window focus --window-id 12345

          # List windows (convenience shortcut)
          heimdall window list --app Safari

        SUBCOMMANDS:
          close         Close a window
          minimize      Minimize a window to the Dock
          maximize      Maximize a window (full screen)
          move          Move a window to a new position
          resize        Resize a window
          set-bounds    Set window position and size in one operation
          focus         Bring a window to the foreground
          list          List windows for an application

        OUTPUT FORMAT:
          Default output is human-readable text.
          Use --json for machine-readable JSON format.
        """,
        subcommands: [
            CloseSubcommand.self,
            MinimizeSubcommand.self,
            MaximizeSubcommand.self,
            MoveSubcommand.self,
            ResizeSubcommand.self,
            SetBoundsSubcommand.self,
            FocusSubcommand.self,
            WindowListSubcommand.self,
        ],
        showHelpOnEmptyInvocation: true
    )
}

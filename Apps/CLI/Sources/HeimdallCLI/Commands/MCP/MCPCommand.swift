//
//  MCPCommand.swift
//  HeimdallCLI
//

import Commander
import Foundation
import HeimdallCore

/// Entry point for Model Context Protocol related subcommands.
@MainActor
struct MCPCommand: ParsableCommand {
    static let commandDescription = CommandDescription(
        commandName: "mcp",
        abstract: "Model Context Protocol server operations",
        discussion: """
        The MCP command runs Heimdall as an MCP server, exposing its tools to AI clients
        like Codex, Claude Code, and Cursor.

        EXAMPLES:
          heimdall mcp                          # Start MCP server on stdio
          heimdall mcp serve                     # Explicitly start MCP server
          heimdall mcp serve --transport http    # HTTP transport (future)
        """,
        subcommands: [
            Serve.self,
        ],
        defaultSubcommand: Serve.self,
        showHelpOnEmptyInvocation: false
    )
}

class Heimdall < Formula
  desc "macOS automation that sees the screen and does the clicks"
  homepage "https://github.com/hugocapitelli/heimdall"
  url "https://github.com/hugocapitelli/heimdall/releases/download/v3.5.3/heimdall-macos-universal.tar.gz"
  sha256 "32e3c1d1ad6cc9ae3cf9441c62a8b0f66fc64d539cec211b9a72cdd156affa25"
  license "MIT"
  version "3.5.3"

  depends_on macos: :sequoia

  def install
    bin.install "heimdall"
  end

  def caveats
    <<~EOS
      Heimdall needs two macOS permissions, granted to the application that runs
      the command (your terminal, or your coding agent). Check them with:

        heimdall permissions status

      Grant what is missing:

        heimdall permissions request-screen-recording
        heimdall permissions request-event-synthesizing

      macOS only hands a new permission to a new process: restart the host
      application after granting.

      For AI analysis (image --analyze, agent), configure a provider:

        export HEIMDALL_AI_PROVIDERS="anthropic/claude-opus-4-8,openai/gpt-5.5"
        export ANTHROPIC_API_KEY="your-api-key"

      Or run: heimdall config init
    EOS
  end

  test do
    assert_match "Heimdall", shell_output("#{bin}/heimdall --version")
    assert_match "Usage", shell_output("#{bin}/heimdall --help")
  end
end

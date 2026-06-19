class Heimdall < Formula
  desc "Lightning-fast macOS screenshots & AI vision analysis"
  homepage "https://github.com/hugocapitelli/heimdall"
  url "https://github.com/hugocapitelli/heimdall/releases/download/v3.2.0/heimdall-macos-universal.tar.gz"
  sha256 "255ded65abdedfc61d0c2e9decfa0eb206c26ca916d1519f16d8f83dcc1af444"
  license "MIT"
  version "3.2.0"

  # macOS Sequoia (15.0) or later required
  depends_on macos: :sequoia

  def install
    bin.install "heimdall" => "heimdall"
  end

  def post_install
    # Ensure the binary is executable
    chmod 0755, "#{bin}/heimdall"
  end

  def caveats
    <<~EOS
      Heimdall requires Screen Recording permission to capture screenshots.
      
      To grant permission:
      1. Open System Settings > Privacy & Security > Screen & System Audio Recording
      2. Enable access for your Terminal application
      
      For AI analysis features, configure your AI providers:
        export HEIMDALL_AI_PROVIDERS="openai/gpt-5.1,anthropic/claude-sonnet-4.5"
        export OPENAI_API_KEY="your-api-key"
      
      Or create a config file:
        heimdall config init
    EOS
  end

  test do
    require "json"
    # Test that the binary runs and returns version
    assert_match "Heimdall", shell_output("#{bin}/heimdall --version")
    
    # Test help command
    assert_match "USAGE:", shell_output("#{bin}/heimdall --help")
  end
end

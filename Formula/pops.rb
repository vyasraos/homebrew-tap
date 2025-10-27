class Pops < Formula
  desc "Playbook Operations CLI - A tool for Jira management and project automation"
  homepage "https://github.com/vyasraos/pops"
  version "1.0.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/vyasraos/pops/releases/download/v#{version}/pops-macos"
      sha256 "PLACEHOLDER_SHA256_MACOS_INTEL"
    end
    if Hardware::CPU.arm?
      url "https://github.com/vyasraos/pops/releases/download/v#{version}/pops-macos"
      sha256 "PLACEHOLDER_SHA256_MACOS_ARM"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/vyasraos/pops/releases/download/v#{version}/pops-linux"
      sha256 "PLACEHOLDER_SHA256_LINUX_INTEL"
    end
  end

  def install
    if OS.mac?
      bin.install "pops-macos" => "pops"
    elsif OS.linux?
      bin.install "pops-linux" => "pops"
    end
  end

  test do
    # Test version command
    assert_match version.to_s, shell_output("#{bin}/pops --version")

    # Test help command
    help_output = shell_output("#{bin}/pops --help")
    assert_match "Playbook Operations CLI", help_output
    assert_match "Commands:", help_output

    # Test that essential commands are available
    assert_match "validate", help_output
    assert_match "fetch-issues", help_output
    assert_match "create-issue", help_output

    # Test validate command (should fail gracefully without config)
    validate_output = shell_output("#{bin}/pops validate", 1)
    assert_match(/config|configuration|pops\.toml/, validate_output.downcase)

    # Test that binary is executable and not corrupted
    system bin/"pops", "--version"
  end

  def caveats
    <<~EOS
      🎉 POPS CLI has been installed successfully!

      Get started:
        1. Set your Jira token:
           export JIRA_PERSONAL_TOKEN=your_token_here

        2. Create a pops.toml configuration file in your project root

        3. Validate your setup:
           pops validate

        4. Start using POPS:
           pops --help
           pops fetch-issues
           pops create-issue

      Configuration:
        Create a pops.toml file in your project root to configure your Jira connection.
        See the documentation for configuration examples.

      Documentation:
        https://github.com/vyasraos/pops/blob/main/README.md

      Need help?
        - Documentation: https://vyasraos.github.io/pops
        - Issues: https://github.com/vyasraos/pops/issues
        - Discussions: https://github.com/vyasraos/pops/discussions

      🚀 Happy project management with POPS!
    EOS
  end
end
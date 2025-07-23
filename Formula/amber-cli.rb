class AmberCli < Formula
  desc "Command-line tool for managing Crystal web applications built with Amber Framework"
  homepage "https://amberframework.org"
  url "https://github.com/crimsonknight/amber_cli/releases/download/v0.1.0/amber-cli-darwin-arm64.tar.gz"
  sha256 "YOUR_ARM64_SHA256_HASH_HERE"
  license "MIT"
  version "0.1.0"

  # Only support Apple Silicon Macs
  depends_on arch: :arm64
  depends_on :macos

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/crimsonknight/amber_cli/releases/download/v0.1.0/amber-cli-linux-x86_64.tar.gz"
      sha256 "LINUX_SHA256_HASH_HERE"
    else
      odie "This formula only supports x86_64 Linux and ARM64 macOS"
    end
  end

  def install
    bin.install "amber"
    
    # Install shell completions if they exist
    if File.exist?("completions/amber.bash")
      bash_completion.install "completions/amber.bash"
    end
    
    if File.exist?("completions/amber.zsh")
      zsh_completion.install "completions/amber.zsh"
    end
    
    if File.exist?("completions/amber.fish")
      fish_completion.install "completions/amber.fish"
    end
  end

  test do
    # Test that the binary runs and shows version
    system "#{bin}/amber", "--version"
    
    # Test that help command works
    system "#{bin}/amber", "--help"
  end

  def caveats
    on_intel do
      <<~EOS
        This formula only supports Apple Silicon Macs (M-series chips).
        
        For Intel Macs, you can:
        1. Use Rosetta 2 (may have performance impact)
        2. Install from source: brew install --build-from-source amber-cli
        3. Use the manual installation method from the project README
      EOS
    end
  end
end

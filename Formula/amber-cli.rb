class AmberCli < Formula
  desc "Standalone CLI for the Amber web framework (Crystal) — project generators, dev workflow, and an LSP server"
  homepage "https://amberframework.org"
  license "MIT"
  version "2.0.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/amberframework/amber_cli/releases/download/v2.0.0/amber_cli-darwin-arm64.tar.gz"
      sha256 "56a79eb91ecdb7945e2c4206fee936bc97aba91b98b313a31fbc98fc9840a147"
    else
      odie "Amber CLI does not provide a pre-built binary for Intel Macs. Build from source: https://github.com/amberframework/amber_cli"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/amberframework/amber_cli/releases/download/v2.0.0/amber_cli-linux-x86_64.tar.gz"
      sha256 "e49bfe355f89f588c270ca2b8edfc9604229bfee6fda896392cf354c7f585e10"
    else
      odie "Amber CLI does not provide a pre-built binary for this Linux architecture. Build from source: https://github.com/amberframework/amber_cli"
    end
  end

  def install
    bin.install "amber"
    bin.install "amber-lsp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/amber --version")
  end
end

class LoadOps < Formula
  desc "Load guard and menu bar status for macOS build machines"
  homepage "https://github.com/boot2load/load-ops"
  url "https://github.com/boot2load/load-ops/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "45b88eb980aafccb0bc0e5be5ca8533899c603d890945904ba775a666df1782f"
  license "MIT"

  depends_on :macos

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/load-ops"
    bin.install_symlink libexec/"load-guard/wait-for-capacity.sh" => "wait-for-capacity"
  end

  def caveats
    <<~EOS
      Start the load guard (and at every login):
        brew services start load-ops

      Menu bar plugins need SwiftBar (brew install --cask swiftbar). Point it at them with:
        defaults write com.ameba.SwiftBar PluginDirectory "#{opt_libexec}/swiftbar"

      Change the limits from the plugin's Settings menu, or with:
        load-ops set pause 70
      Settings are kept in ~/.config/load-ops/config.sh.
    EOS
  end

  service do
    run ["/bin/zsh", opt_libexec/"load-guard/guard.sh"]
    keep_alive true
    process_type :background
    error_log_path var/"log/load-guard.log"
  end

  test do
    assert_match "cores", shell_output("#{bin}/load-ops specs")
    assert_match "GUARD_PAUSE_AT", shell_output("#{bin}/load-ops config")
  end
end

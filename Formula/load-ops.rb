class LoadOps < Formula
  desc "Load guard and menu bar status for macOS build machines"
  homepage "https://github.com/boot2load/load-ops"
  url "https://github.com/boot2load/load-ops/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "dc2868fae45b40f84aab1488e497a2b87691b0e6b33aee05ae28f72b77c30e3a"
  license "MIT"
  head "https://github.com/boot2load/load-ops.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on :macos

  def install
    zsh_completion.install "completions/_load-ops"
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
    ENV["HOME"] = testpath
    assert_match "cores", shell_output("#{bin}/load-ops specs")

    # Settings: saved to the config file, checked, and reset.
    assert_match "GUARD_PAUSE_AT=70", shell_output("#{bin}/load-ops set pause 70")
    assert_match "GUARD_PAUSE_AT='70'", (testpath/".config/load-ops/config.sh").read
    assert_match(/GUARD_PAUSE_AT\s+70\s+config/, shell_output("#{bin}/load-ops config"))
    assert_match "must be a whole number", shell_output("#{bin}/load-ops set pause 500 2>&1", 1)
    shell_output("#{bin}/load-ops reset")
    assert_match(/GUARD_PAUSE_AT\s+75\s+default/, shell_output("#{bin}/load-ops config"))
    assert_match "not running", shell_output("#{bin}/load-ops status", 1)
  end
end

class Antigravity < Formula
  desc "Google Antigravity agentic coding CLI"
  homepage "https://antigravity.google/docs/cli"
  url "https://github.com/google-antigravity/antigravity-cli/releases/download/1.5.20/agy_cli_linux_arm64.tar.gz"
  sha256 "561694715657ff8d3e790fd723de0a5e8be624e95f8b839f171cbafdf334ab9b"
  version "1.5.20"

  bottle do
    root_url "https://github.com/nknkol/harmonybrew-cask/releases/download/bottles%2Fantigravity"
    sha256 cellar: :any_skip_relocation, arm64_ohos: "41f1f4c5db01237d0cb65dd87cbce8e952b986890ca53d83d9f69ebb3bb526ad"
  end

  depends_on "nknkol/cask/binary-sign-tool" => :build
  depends_on "nknkol/cask/glibc"

  def sign_tool
    Formula["nknkol/cask/binary-sign-tool"].opt_bin/"binary-sign-tool-fix"
  end

  def install
    tap_root = Pathname.new(__FILE__).dirname.parent
    system RbConfig.ruby, (tap_root/"patches/elf-patch-loader/install_loader.rb").to_s,
           "--binary", (buildpath/"antigravity").to_s,
           "--config", (tap_root/"patches/antigravity/agy.elfpatch").to_s,
           "--prefix", prefix.to_s,
           "--name", "agy",
           "--glibc-lib", Formula["nknkol/cask/glibc"].opt_lib.to_s,
           "--sign-tool", sign_tool.to_s
  end

  def caveats
    <<~EOS
      Antigravity runs via the HarmonyOS ELF in-memory patch loader against the
      keg-only glibc runtime (#{Formula["nknkol/cask/glibc"].opt_lib}) with
      auto-update disabled and a resident SIGSYS -> -ENOSYS trap guard active
      in memory before execution. The upstream ELF binary in
      #{opt_libexec}/antigravity remains unmodified on disk.

      Sandbox unavailable on HarmonyOS; Antigravity runs unconfined.
    EOS
  end

  test do
    verify_out = shell_output("ELFPATCH_VERIFY=1 #{bin}/agy 2>&1")
    assert_match "verification passed", verify_out
    assert_match "sigsys-guard hooked", verify_out
    assert_match version.to_s, shell_output("#{bin}/agy --version")
    assert_match "Usage of agy:", shell_output("#{bin}/agy --help 2>&1")
  end
end

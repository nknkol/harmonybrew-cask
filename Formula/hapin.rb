class Hapin < Formula
  desc "HarmonyOS PC HAP/.app signing, install/uninstall and multi-account CLI tool"
  homepage "https://gitcode.com/autoend/hapin"
  url "https://api.gitcode.com/api/v5/repos/autoend/hapin/raw/hapin-0.1.0-aarch64.tar.gz?ref=dist"
  version "0.1.0"
  sha256 "58850c94af6259a0d1015d2ddd61760feb69c5dd800f9c199d8c17af9d5a0fbe"
  license "Apache-2.0"

  skip_clean "libexec/hapin-cli-aarch64"

  def install
    libexec.install "hapin-cli-aarch64"
    bin.install "hapin"
    pkgshare.install "README.md", "LICENSE"
  end

  def caveats
    <<~EOS
      hapin CLI 与可选 GUI 共用数据目录：~/Documents/.hapin（可通过 HAPIN_HOME 覆盖）。

      常用命令：
        hapin account login --save-cred      # 登录并加密保存自动登录凭据
        hapin install <app.hap|app.app>      # 签名并安装到默认设备（默认本机）
        hapin uninstall <bundleName>         # 卸载应用
        hapin device list                    # 查看 / 切换多设备

      如需附带安装 GUI（双击安装器 + 账户与签名管理界面），运行：
        hapin gui install
    EOS
  end

  test do
    assert_match "hapin #{version}", shell_output("#{bin}/hapin version")
  end
end

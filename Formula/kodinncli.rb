class Kodinncli < Formula
  desc "Kodinn Agent: a terminal AI coding agent (cloud and local models, plan/build modes, git, MCP)."
  homepage "https://www.digitalsolutions.it"
  version "0.9.8"
  license "MIT"

  on_macos do
    on_arm do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.8/KodinnCli-0.9.8-osx-arm64.tar.gz"
      sha256 "a412484edee74f6d758faad00e69811f79562357ae595dc542425ff9051215c3"
    end
    on_intel do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.8/KodinnCli-0.9.8-osx-x64.tar.gz"
      sha256 "18f5ebb9c63358cdc25c5821b6a75ad809da5d018ca638e3a3acfbb31d64d3e9"
    end
  end

  on_linux do
    on_arm do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.8/KodinnCli-0.9.8-linux-arm64.tar.gz"
      sha256 "2c0fc9d884d8b2fb38fbf4c2c9a53008e7e9e19009694a7aac34a817e96b2b79"
    end
    on_intel do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.8/KodinnCli-0.9.8-linux-x64.tar.gz"
      sha256 "19e6d8cc0cb0a5e4e780dece3e9a8e39ea99e24fd2b8a4f2411f1770e4deab6e"
    end
  end

  def install
    libexec.install Dir["*"]
    chmod 0755, libexec/"KodinnCli"
    bin.install_symlink libexec/"KodinnCli" => "kodinn"
    bin.install_symlink libexec/"KodinnCli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/KodinnCli --version")
  end
end

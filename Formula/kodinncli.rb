class Kodinncli < Formula
  desc "Kodinn Agent: a terminal AI coding agent (cloud and local models, plan/build modes, git, MCP)."
  homepage "https://www.digitalsolutions.it"
  version "0.9.9"
  license "MIT"

  on_macos do
    on_arm do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.9/KodinnCli-0.9.9-osx-arm64.tar.gz"
      sha256 "6a23516c8f5eda5f83b9d4f962277013119ac2fd0ea743cc0650f9a5fff2efe8"
    end
    on_intel do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.9/KodinnCli-0.9.9-osx-x64.tar.gz"
      sha256 "8deaffb7f364e26b932a0eae5d055480380db003adb996a58fed11ddb1680dce"
    end
  end

  on_linux do
    on_arm do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.9/KodinnCli-0.9.9-linux-arm64.tar.gz"
      sha256 "f7a67c07c94d4b74a4cef3f7508aad1a275e60a5ede6c84a8d40e723df67a9c3"
    end
    on_intel do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.9/KodinnCli-0.9.9-linux-x64.tar.gz"
      sha256 "f16ba4ce7d09fea7e6ad20d11204006a5ad43c40390dbc720af39a7f5ba596be"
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

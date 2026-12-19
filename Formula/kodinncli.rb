class Kodinncli < Formula
  desc "Kodinn Agent: a terminal AI coding agent (cloud and local models, plan/build modes, git, MCP)."
  homepage "https://www.digitalsolutions.it"
  version "0.9.10"
  license "MIT"

  on_macos do
    on_arm do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.10/KodinnCli-0.9.10-osx-arm64.tar.gz"
      sha256 "4c3339e1ae352d284030b37471e2044e29aab35f57972b9ecef6b251a65933eb"
    end
    on_intel do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.10/KodinnCli-0.9.10-osx-x64.tar.gz"
      sha256 "dcef7cd2123cbea3a64fa967c84556ea8f9570f31f58804fca83e2a8a6cced34"
    end
  end

  on_linux do
    on_arm do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.10/KodinnCli-0.9.10-linux-arm64.tar.gz"
      sha256 "a759abc22e693a6f6f7837a3a0666a047b2b6aebe96ec80fe6a7b59c3ab6eb61"
    end
    on_intel do
      url "https://www.digitalsolutions.it/downloads/kodinncli/0.9.10/KodinnCli-0.9.10-linux-x64.tar.gz"
      sha256 "75a665d2ff230c25989cc98581e60ebf92612d5f9b72f29c4a4db650c1d0a353"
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

class AgentHub < Formula
  desc "One page in agterm for the tasks of Claude Code and Pi agents"
  homepage "https://github.com/alexei-led/agent-hub"
  # The tap updater requires an explicit version that the URL uses, even though brew style wants the URL first.
  version "0.2.0"
  url "https://github.com/alexei-led/agent-hub/archive/refs/tags/v#{version}.tar.gz"
  sha256 "b99286406da19ff7a61a622da22e6712bbbdd451ecc8eecae0b77683017491c6"
  license "MIT"

  depends_on :macos
  uses_from_macos "python"

  def install
    libexec.install "agent_hub", "bin", "pi", "skills"
    bin.install_symlink libexec/"bin/agent-hub"
  end

  def caveats
    <<~EOS
      Connect the hub to Claude Code and Pi, one time only:
        agent-hub install

      Then, and after each update:
        agent-hub open
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/agent-hub --version").strip

    ENV["AGENT_HUB_HOME"] = testpath/"hub"
    port = free_port
    pid = spawn bin/"agent-hub", "serve", "--port", port.to_s
    begin
      page = shell_output("curl --silent --retry 5 --retry-connrefused http://127.0.0.1:#{port}/")
      assert_match "agent-hub", page
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end

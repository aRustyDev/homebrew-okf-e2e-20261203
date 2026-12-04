class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf-release-e2e-20261203"
  url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.0/okf-0.1.0.tar.gz"
  sha256 "ea50871eadf497bac62e84c479c5588cb0f08813ec80e19471f40eceb20fd007"
  license "MIT"

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "openssl@3"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LBUG_BUILD_FROM_SOURCE"] = "1"
    ENV["OPENSSL_ROOT_DIR"] = Formula["openssl@3"].opt_prefix
    system "cargo", "install", *std_cargo_args(path: "crates/rust-okf")
  end

  test do
    system bin/"okf", "version"
    system bin/"okf", "init", testpath/"bundle"
    assert_predicate testpath/"bundle/index.md", :exist?
  end
end

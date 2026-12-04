class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf-release-e2e-20261203"
  # BEGIN OKF RELEASE
  url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.1/okf-0.1.1.tar.gz"
  sha256 "7a7d8f46978aa05d3a09341df8d36297812b1418a0a219a3e097d72e47550c51"
  license all_of: ["MIT", "Apache-2.0"]

  bottle do
    root_url "https://github.com/aRustyDev/homebrew-okf-e2e-20261203/releases/download/okf-0.1.1"
    sha256 cellar: :any, arm64_tahoe:  "6232dca9594105f96a5edee2968fd8cd902d7a8d6550a19e2765dc8a0693e576"
    sha256 cellar: :any, sequoia:      "d590f1b38849799e5c2625d89d8114353628f59a608f5e155a4e1c3834694bc0"
    sha256 cellar: :any, x86_64_linux: "a38f8f8b044662a5db0d1ed21fd2c493c0ce8d7fce4ff40c1bccfd2d638d893e"
  end

  on_macos do
    on_intel do
      resource "intel-binary" do
        url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.1/okf-0.1.1-macos-x86_64.tar.gz"
        sha256 "14eb64d61f3159fd986ef7b82fbc4b1ed9e3cca6275fbf98d79476185b642f4d"
      end
    end
    on_arm do
      depends_on "cmake" => :build
      depends_on "rust" => :build
      depends_on "openssl@3"
    end
  end

  on_linux do
    depends_on "cmake" => :build
    depends_on "rust" => :build
    depends_on "openssl@3"
  end
  # END OKF RELEASE

  deny_network_access!

  def fetch
    return if OS.mac? && Hardware::CPU.intel?

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    if OS.mac? && Hardware::CPU.intel?
      resource("intel-binary").stage do
        bin.install "bin/okf"
        lib.install Dir["lib/*.dylib"]
        pkgshare.install "licenses"
      end
    else
      ENV["LBUG_BUILD_FROM_SOURCE"] = "1"
      ENV["OPENSSL_ROOT_DIR"] = formula_opt_prefix("openssl@3")
      system "cargo", "install", *std_cargo_args(path: "crates/rust-okf")
    end
  end

  test do
    system bin/"okf", "version"
    system bin/"okf", "init", testpath/"bundle"
    assert_path_exists testpath/"bundle/index.md"
  end
end

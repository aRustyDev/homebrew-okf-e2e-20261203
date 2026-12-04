class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf-release-e2e-20261203"
  # BEGIN OKF RELEASE
  version "0.1.1"
  license all_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_intel do
      url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.1/okf-0.1.1-macos-x86_64.tar.gz"
      sha256 "14eb64d61f3159fd986ef7b82fbc4b1ed9e3cca6275fbf98d79476185b642f4d"
    end
    on_arm do
      url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.1/okf-0.1.1.tar.gz"
      sha256 "7a7d8f46978aa05d3a09341df8d36297812b1418a0a219a3e097d72e47550c51"
      depends_on "cmake" => :build
      depends_on "rust" => :build
      depends_on "openssl@3"
    end
  end

  on_linux do
    url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.1/okf-0.1.1.tar.gz"
    sha256 "7a7d8f46978aa05d3a09341df8d36297812b1418a0a219a3e097d72e47550c51"
    depends_on "cmake" => :build
    depends_on "rust" => :build
    depends_on "openssl@3"
  end
  # END OKF RELEASE

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args unless OS.mac? && Hardware::CPU.intel?
  end

  def install
    if OS.mac? && Hardware::CPU.intel?
      bin.install "bin/okf"
      lib.install Dir["lib/*.dylib"]
      pkgshare.install "licenses"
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

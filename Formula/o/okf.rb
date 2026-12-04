class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf-release-e2e-20261203"
  # BEGIN OKF RELEASE
  url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.3/okf-0.1.3.tar.gz"
  sha256 "ad14abad34c86aee1f5b7bf85fa1c75e390960586dd01573d9a4523478e6c980"
  license all_of: ["MIT", "Apache-2.0"]

  bottle do
    root_url "https://github.com/aRustyDev/homebrew-okf-e2e-20261203/releases/download/okf-0.1.3"
    sha256 cellar: :any, arm64_tahoe:  "0542c27ca5137ad802641d888ad453673f46d81bf8fdf2e9db910c23ccf884c7"
    sha256 cellar: :any, sequoia:      "e59a7e9e16304ffc0c16e00e12cb63f82b0107fa44be633cd1f11176aac9e6d3"
    sha256 cellar: :any, x86_64_linux: "02d2040b4dc7f23f46084409e5708b3726857c867ae369e9cfda0cda534d520f"
  end

  on_macos do
    on_intel do
      resource "intel-binary" do
        url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.3/okf-0.1.3-macos-x86_64.tar.gz"
        sha256 "491ea52897475e10c92c21f2e4e9f0cd889266b937898d71c56b2bff5486593c"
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

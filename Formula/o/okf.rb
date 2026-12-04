class Okf < Formula
  desc "Open Knowledge Format CLI and graph engine"
  homepage "https://github.com/aRustyDev/okf-release-e2e-20261203"
  # BEGIN OKF RELEASE
  url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.2/okf-0.1.2.tar.gz"
  sha256 "3ca2185ee5af9d38de43c8e386b53ff441c346b3cd08e6088c82ae4ab61abc6c"
  license all_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_intel do
      resource "intel-binary" do
        url "https://github.com/aRustyDev/okf-release-e2e-20261203/releases/download/v0.1.2/okf-0.1.2-macos-x86_64.tar.gz"
        sha256 "a4eab461a97c3bd8a9fc7f17db5a5ffc6e8545435e7a56673d87f99e23fa05dc"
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

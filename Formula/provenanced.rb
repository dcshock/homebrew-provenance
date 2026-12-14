# frozen_string_literal: true

class Provenanced < Formula
  desc "Provenance Blockchain CLI (provenanced)"
  homepage "https://github.com/provenance-io/provenance"
  url "https://github.com/provenance-io/provenance/archive/refs/tags/v1.32.1.tar.gz"
  sha256 "a49b69b750ecb3b06bafd834b2801f2c9c63992e2283e2ea66e7aeb7e914b252"
  license "Apache-2.0"
  head "https://github.com/provenance-io/provenance.git", branch: "main"

  depends_on "go@1.27" => :build

  def install
    ENV["VERSION"] = version.to_s
    ENV["WITH_LEDGER"] = "false"

    system "go", "mod", "vendor"
    system "make", "build"

    wasmvm = buildpath/"vendor/github.com/CosmWasm/wasmvm/v3/internal/api"
    # Upstream uses @loader_path on macOS and $ORIGIN on Linux.
    # Keep the shared library beside the executable, as in upstream releases.
    library = if OS.mac?
      "libwasmvm.dylib"
    elsif Hardware::CPU.arm?
      "libwasmvm.aarch64.so"
    else
      "libwasmvm.x86_64.so"
    end
    libexec.install "build/provenanced", wasmvm/library
    bin.install_symlink libexec/"provenanced"
  end

  test do
    output = shell_output("#{bin}/provenanced version").strip
    if build.head?
      refute_empty output
    else
      assert_equal version.to_s, output
    end
  end
end

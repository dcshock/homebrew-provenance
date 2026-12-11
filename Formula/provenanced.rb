# frozen_string_literal: true

class Provenanced < Formula
  desc "Provenance Blockchain CLI (provenanced)"
  homepage "https://github.com/provenance-io/provenance"
  url "https://github.com/provenance-io/provenance/archive/refs/tags/v1.31.0.tar.gz"
  sha256 "ad3772a09077fa2f2485b8e0939cd9c532a8657cb8b271f1ed8fcaf28d29d11b"
  license "Apache-2.0"
  head "https://github.com/provenance-io/provenance.git", branch: "main"

  depends_on "go@1.25" => :build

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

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
    if OS.mac?
      lib.install wasmvm/"libwasmvm.dylib"
      system "install_name_tool", "-id", lib/"libwasmvm.dylib", lib/"libwasmvm.dylib"

      bin.install "build/provenanced"
      system "install_name_tool", "-add_rpath", lib, bin/"provenanced"
    else
      # Upstream links with $ORIGIN, so the shared library lives beside the executable.
      arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
      libexec.install "build/provenanced", wasmvm/"libwasmvm.#{arch}.so"
      bin.install_symlink libexec/"provenanced"
    end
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

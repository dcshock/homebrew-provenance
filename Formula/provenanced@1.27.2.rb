# frozen_string_literal: true

class ProvenancedAT1272 < Formula
  desc "Provenance Blockchain CLI (provenanced)"
  homepage "https://github.com/provenance-io/provenance"
  url "https://github.com/provenance-io/provenance/archive/refs/tags/v1.27.2.tar.gz"
  sha256 "2a33f75e91911f836e1b5f8b3730979578b83133342668abc1d689c51d2e53d5"
  license "Apache-2.0"
  head "https://github.com/provenance-io/provenance.git", branch: "main"

  depends_on "go@1.23" => :build

  def install
    ENV["VERSION"] = "1.27.2"
    ENV["WITH_LEDGER"] = "false"

    system "go", "mod", "vendor"
    system "make", "build"

    libwasmvm = "vendor/github.com/CosmWasm/wasmvm/v2/internal/api/libwasmvm.dylib"
    lib.install libwasmvm
    system "install_name_tool", "-id", (lib/"libwasmvm.dylib"), (lib/"libwasmvm.dylib")

    bin.install "build/provenanced"
    system "install_name_tool", "-add_rpath", lib, (bin/"provenanced")
  end

  test do
    assert_match "provenanced version",
      shell_output("#{bin}/provenanced version 2>&1")
  end
end

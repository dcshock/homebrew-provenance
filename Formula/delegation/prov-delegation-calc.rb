# frozen_string_literal: true

class ProvDelegationCalc < Formula
  desc "Provenance Foundation Delegation Calc"
  homepage "https://github.com/provenance-io/validator-delegation-program"
  url "https://github.com/provenance-io/validator-delegation/archive/refs/tags/v0.1.tar.gz"
  sha256 "2a33f75e91911f836e1b5f8b3730979578b83133342668abc1d689c51d2e53d5"
  license "Apache-2.0"
  head "https://github.com/provenance-io/validator-delegation.git", branch: "main"

  depends_on "go" => :build

  def install
    system "make", "build"

    bin.install "build/prov-delegation-calc"
  end
end

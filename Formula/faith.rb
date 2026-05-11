class Faith < Formula
  desc "Agent-first Bible CLI — 7 languages, deterministic, offline"
  homepage "https://github.com/V-Gutierrez/faith"
  url "https://static.crates.io/crates/faith/faith-0.3.0.crate"
  sha256 "6acfe6d233eaf32b8d5d0783eda3c97cd123bf1fdc28706d2def6046da22354c"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.3.0"
  head "https://github.com/V-Gutierrez/faith.git", branch: "main"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Manifest works without any installed translations
    output = shell_output("#{bin}/faith manifest")
    assert_match "faith.v1", output
    assert_match "tools", output

    # Version flag
    assert_match version.to_s, shell_output("#{bin}/faith --version")
  end
end

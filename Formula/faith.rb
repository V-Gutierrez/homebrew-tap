class Faith < Formula
  desc "Agent-first Bible CLI — multi-locale, deterministic, offline"
  homepage "https://github.com/V-Gutierrez/faith"
  url "https://static.crates.io/crates/faith/faith-0.2.0.crate"
  sha256 "1dbef66d432a1cb469d69bf8acd52367a18c73d783584b5a351c49811629a975"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.2.0"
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

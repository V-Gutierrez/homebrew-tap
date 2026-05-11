#!/bin/bash
# Automatically update Homebrew tap when pushing a new version

set -e

# Extract version from Cargo.toml
VERSION=$(grep '^version = ' Cargo.toml | head -1 | sed 's/version = "\(.*\)"/\1/')

# Check if we're on main branch
BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$BRANCH" != "main" ]; then
    echo "Not on main branch, skipping tap update"
    exit 0
fi

# Check if this is a version tag push
if git log -1 --pretty=%B | grep -q "^Release v${VERSION}"; then
    echo "📦 Detected release v${VERSION}, updating Homebrew tap..."
    
    # Download and calculate SHA256
    CRATE_URL="https://static.crates.io/crates/faith/faith-${VERSION}.crate"
    SHA256=$(curl -sL "$CRATE_URL" | shasum -a 256 | awk '{print $1}')
    
    if [ -z "$SHA256" ]; then
        echo "⚠️  Failed to download crate or calculate SHA256, skipping tap update"
        exit 0
    fi
    
    # Clone tap repository
    TAP_DIR="/tmp/homebrew-tap-$$"
    git clone https://github.com/V-Gutierrez/homebrew-tap.git "$TAP_DIR" 2>/dev/null || {
        echo "⚠️  Failed to clone tap repository, skipping"
        exit 0
    }
    
    # Update formula
    cat > "$TAP_DIR/Formula/faith.rb" <<FORMULA
class Faith < Formula
  desc "Agent-first Bible CLI — 7 languages, deterministic, offline"
  homepage "https://github.com/V-Gutierrez/faith"
  url "https://static.crates.io/crates/faith/faith-${VERSION}.crate"
  sha256 "${SHA256}"
  license any_of: ["MIT", "Apache-2.0"]
  version "${VERSION}"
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
FORMULA
    
    # Commit and push
    cd "$TAP_DIR"
    git add Formula/faith.rb
    git commit -m "faith: update to ${VERSION}" -m "Auto-updated by release script"
    git push origin main
    
    # Cleanup
    rm -rf "$TAP_DIR"
    
    echo "✅ Homebrew tap updated to v${VERSION}"
else
    echo "Not a release commit, skipping tap update"
fi

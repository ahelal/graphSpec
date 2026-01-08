#!/bin/bash
# Tebako packaging script for graphSpec
# This script packages graphSpec into a standalone binary

set -e

# Add Homebrew GNU sed to PATH (required for Tebako build on macOS)
if [[ "$(uname -s)" == "Darwin" ]] && [[ -d "/opt/homebrew/opt/gnu-sed/libexec/gnubin" ]]; then
    export PATH="/opt/homebrew/opt/gnu-sed/libexec/gnubin:$PATH"
fi

VERSION=$(ruby -r ./lib/graph_spec/version.rb -e "puts GraphSpec::VERSION")
PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

echo "📦 Packaging graphSpec v${VERSION} for ${PLATFORM}-${ARCH}"
echo "=================================================="

# Check if tebako is installed
if ! command -v tebako &> /dev/null; then
    echo "❌ Tebako not found. Installing..."
    if gem install tebako 2>/dev/null; then
        echo "✅ Tebako installed successfully"
        
        # Reload gem bin path after installation
        GEM_BIN_DIR=$(gem environment | grep "EXECUTABLE DIRECTORY" | awk -F': ' '{print $2}')
        export PATH="$GEM_BIN_DIR:$PATH"
        
        # Verify tebako is now available
        if ! command -v tebako &> /dev/null; then
            echo "⚠️  Tebako installed but not found in PATH"
            echo "   Gem bin directory: $GEM_BIN_DIR"
            echo ""
            echo "Please add to your shell profile (~/.zshrc or ~/.bashrc):"
            echo "  export PATH=\"$GEM_BIN_DIR:\$PATH\""
            echo ""
            echo "Then restart your terminal or run: source ~/.zshrc"
            exit 1
        fi
    else
        echo ""
        echo "⚠️  Cannot install tebako (permission denied or incompatible Ruby version)"
        echo ""
        echo "Please install tebako manually using ONE of these methods:"
        echo ""
        echo "  Option 1 (User install):"
        echo "    gem install --user-install tebako"
        echo "    export PATH=\"\$HOME/.gem/ruby/\$(ruby -e 'puts RUBY_VERSION')/bin:\$PATH\""
        echo ""
        echo "  Option 2 (Homebrew Ruby - Recommended for macOS):"
        echo "    brew install ruby"
        echo "    export PATH=\"/opt/homebrew/opt/ruby/bin:\$PATH\""
        echo "    gem install tebako"
        echo ""
        echo "  Option 3 (System install with sudo - Not recommended):"
        echo "    sudo gem install tebako"
        echo ""
        exit 1
    fi
fi

# Create output directory
mkdir -p dist

# Ensure entry point is executable
chmod +x bin/graph_spec

# Package with Tebako
echo "🔨 Building binary (this may take 10-20 minutes on first run)..."
tebako press \
  --root=. \
  --entry-point=bin/graph_spec \
  --output="dist/graph_spec-${VERSION}-${PLATFORM}-${ARCH}" \
  --Ruby=3.2.7

echo ""
echo "✅ Build complete!"
echo "   Binary: dist/graph_spec-${VERSION}-${PLATFORM}-${ARCH}"
echo ""
echo "Test with:"
echo "  ./dist/graph_spec-${VERSION}-${PLATFORM}-${ARCH} --version"

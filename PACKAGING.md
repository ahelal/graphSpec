# Packaging graphSpec with Tebako

> ⚠️ **Note**: Tebako packaging can be complex and may fail on some systems due to compilation issues. 
> For most users, we recommend using **RubyGems distribution** (see [README.md](README.md)) or **Docker** instead.
> Only attempt Tebako packaging if you have specific requirements for standalone binaries.
>
> **Known Issues on macOS**: Tebako may fail with Error 104 due to CMake compatibility issues with newer Xcode versions.
> If builds fail repeatedly, consider using RubyGems distribution or Docker as alternatives.

This document explains how to package graphSpec as standalone binaries for Linux, macOS, and Windows using Tebako.

## Overview

Tebako packages Ruby applications into self-contained executables that include:
- The Ruby interpreter
- All gem dependencies
- Your application code

Users don't need Ruby installed to run the binary.

## Prerequisites

### All Platforms

- **Ruby 3.2+** (user-managed, not system Ruby)
- **Tebako gem**
- Development tools (see platform-specific requirements below)

### Platform-Specific Setup

#### macOS

```bash
# 1. Install Homebrew Ruby (recommended - avoids permission issues)
brew install ruby

# 2. Add Homebrew Ruby to PATH
echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# 3. Install Xcode Command Line Tools
xcode-select --install

# 4. Install GNU sed (required for Tebako)
brew install gnu-sed

# 5. Install Tebako
gem install tebako
```

**Alternative (User Install):**
```bash
# If you prefer to use system Ruby
gem install --user-install tebako
export PATH="$HOME/.gem/ruby/$(ruby -e 'puts RUBY_VERSION')/bin:$PATH"
```

#### Linux

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install -y build-essential cmake ruby ruby-dev
gem install tebako

# Fedora/RHEL
sudo dnf install -y gcc gcc-c++ make cmake ruby ruby-devel
gem install tebako
```

#### Windows

```powershell
# Install Ruby via RubyInstaller: https://rubyinstaller.org/
# Install Visual Studio Build Tools
# Then:
gem install tebako
```

## Quick Start

### Local Build

Build for your current platform:

```bash
chmod +x tebako-package.sh
./tebako-package.sh
```

The binary will be created in `dist/` directory.

### Test the Binary

```bash
# Check version
./dist/graph_spec-* --version

# Run tests (requires Azure CLI and authentication)
./dist/graph_spec-* test
```

## Manual Build

If you prefer to build manually:

```bash
# Install Tebako
gem install tebako

# Build binary
tebako press \
  --root=. \
  --entry-point=bin/graph_spec \
  --output=graph_spec \
  --Ruby=3.2.2

# Test
./graph_spec --version
```

## Automated Builds with GitHub Actions

The repository includes a GitHub Actions workflow that automatically builds binaries for all platforms when you push a tag.

### Creating a Release

1. Update version in `lib/graph_spec/version.rb`
2. Commit changes
3. Create and push a tag:
   ```bash
   git tag v0.1.0
   git push origin v0.1.0
   ```
4. GitHub Actions will:
   - Build binaries for Linux, macOS, and Windows
   - Create a GitHub release
   - Attach all binaries to the release

### Manual Workflow Trigger

You can also trigger builds manually from GitHub Actions tab without creating a tag.

## Platform-Specific Notes

### Linux (x86_64)

- Builds on Ubuntu (glibc-based)
- Binary works on most modern Linux distributions
- Size: ~30-50 MB

### macOS (ARM64/Apple Silicon)

- Built for Apple Silicon (M1/M2/M3)
- May work on Intel Macs via Rosetta 2
- Size: ~30-50 MB

### Windows (x86_64)

- Requires Visual Studio redistributables (usually pre-installed)
- .exe extension added automatically
- Size: ~30-50 MB

## Distribution

### Direct Download

Users can download pre-built binaries from GitHub Releases:

```bash
# Linux
curl -L -o graph_spec https://github.com/ahelal/graphSpec/releases/latest/download/graph_spec-linux-x86_64
chmod +x graph_spec
./graph_spec --version

# macOS
curl -L -o graph_spec https://github.com/ahelal/graphSpec/releases/latest/download/graph_spec-darwin-arm64
chmod +x graph_spec
./graph_spec --version

# Windows (PowerShell)
Invoke-WebRequest -Uri "https://github.com/ahelal/graphSpec/releases/latest/download/graph_spec-windows-x86_64.exe" -OutFile "graph_spec.exe"
.\graph_spec.exe --version
```

### Installation Script

You could create an install script:

```bash
#!/bin/bash
# install.sh
PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)
URL="https://github.com/ahelal/graphSpec/releases/latest/download/graph_spec-${PLATFORM}-${ARCH}"

curl -L -o graph_spec "$URL"
chmod +x graph_spec
sudo mv graph_spec /usr/local/bin/
```

## Troubleshooting

### Build Fails

1. **CMake errors**: Install cmake (`brew install cmake` or `apt install cmake`)
2. **Compiler errors**: Install build tools for your platform
3. **Ruby version**: Ensure Ruby 2.7+ is installed and in PATH
4. **Compilation errors (Error 104)**: Tebako has complex native dependencies that may not build on all systems
   - Try cleaning cache: `rm -rf ~/.tebako` and rebuild
   - Try a different Ruby version (--Ruby=3.3.6 or 3.2.7)
   - Consider using Docker or RubyGems distribution instead
5. **macOS specific**: Ensure Xcode Command Line Tools are up to date: `xcode-select --install`

### Binary Issues

1. **"Cannot execute"**: Make sure file is executable (`chmod +x`)
2. **"Library not found"**: Some Linux distros may need additional libs
3. **Large binary size**: Normal for Tebako (includes full Ruby runtime)

### Azure CLI Requirement

The binary still requires Azure CLI to be installed separately:
- Tebako packages the Ruby app, not external dependencies
- Users must install: https://aka.ms/azure-cli

## Alternative: Docker Distribution

If binary distribution is problematic, consider Docker:

```dockerfile
FROM ruby:3.2-alpine
RUN apk add --no-cache azure-cli
COPY . /app
WORKDIR /app
RUN bundle install
ENTRYPOINT ["ruby", "bin/graph_spec"]
```

## Comparison: Tebako vs Alternatives

| Feature | Tebako | Omnibus | Docker | Gem |
|---------|--------|---------|--------|-----|
| Size | ~40MB | ~100MB+ | ~200MB+ | <1MB |
| Setup | Simple | Complex | Medium | Simple |
| Cross-platform | ✅ | ✅ | ✅ | Requires Ruby |
| Build time | Fast | Slow | Medium | Instant |
| Distribution | Binary | Binary | Image | RubyGems |

## Next Steps

- Add checksums to releases for security
- Create Homebrew formula for macOS
- Create APT/RPM packages for Linux
- Add code signing for macOS/Windows

## Resources

- [Tebako Documentation](https://github.com/tamatebako/tebako)
- [GitHub Actions](https://docs.github.com/en/actions)
- [graphSpec Repository](https://github.com/ahelal/graphSpec)

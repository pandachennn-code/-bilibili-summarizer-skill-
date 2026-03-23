#!/bin/bash
# Install dependencies for Bilibili Summarizer skill

set -euo pipefail

echo "🐼 Installing Bilibili Summarizer dependencies..."

# Detect package manager
if command -v apt-get &> /dev/null; then
  PKG_MGR="apt-get"
  INSTALL_CMD="apt-get install -y"
  UPDATE_CMD="apt-get update -qq"
elif command -v yum &> /dev/null; then
  PKG_MGR="yum"
  INSTALL_CMD="yum install -y"
  UPDATE_CMD="yum check-update"
elif command -v dnf &> /dev/null; then
  PKG_MGR="dnf"
  INSTALL_CMD="dnf install -y"
  UPDATE_CMD="dnf check-update"
else
  echo "⚠️  No supported package manager found (apt/yum/dnf)"
  echo "   Please install manually: curl, jq, ffmpeg, python3-pip"
  PKG_MGR="none"
fi

# Check if running as root
if [ "$EUID" -ne 0 ] && [ "$PKG_MGR" != "none" ]; then
  INSTALL_CMD="sudo $INSTALL_CMD"
  UPDATE_CMD="sudo $UPDATE_CMD"
fi

PIP_CMD="pip3"

# Update package list
if [ "$PKG_MGR" != "none" ]; then
  echo "📦 Updating package list..."
  $UPDATE_CMD 2>&1 | grep -v "Last metadata" | head -5 || true

  # Install system dependencies
  echo "🔧 Installing system packages..."
  $INSTALL_CMD curl jq ffmpeg python3-pip 2>&1 | grep -v "already" | head -10 || true
fi

# Install yt-dlp
echo "🎬 Installing yt-dlp..."
$PIP_CMD install -U yt-dlp --break-system-packages 2>/dev/null || $PIP_CMD install -U yt-dlp

# Verify installations
echo ""
echo "✅ Checking installations..."

check_command() {
  if command -v "$1" &> /dev/null; then
    VERSION=$($1 --version 2>&1 | head -1)
    echo "  ✓ $1: $VERSION"
  else
    echo "  ✗ $1: NOT FOUND"
    return 1
  fi
}

FAILED=0
check_command yt-dlp || FAILED=1
check_command jq || FAILED=1
check_command curl || FAILED=1
check_command ffmpeg || FAILED=1

echo ""

if [ $FAILED -eq 0 ]; then
  echo "🎉 All dependencies installed successfully!"
  echo ""
  echo "📚 Next steps:"
  echo "  1. Try: ./scripts/bilibili_summarizer.sh '<bilibili_url>'"
  echo "  2. Or just send a Bilibili link in chat!"
else
  echo "❌ Some dependencies failed to install"
  echo "   Please check the errors above and install manually"
  exit 1
fi

# Optional: Install Whisper for audio transcription
read -p "📝 Install Whisper for audio transcription? (optional, ~1GB) [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  echo "Installing OpenAI Whisper..."
  $PIP_CMD install -U openai-whisper --break-system-packages 2>/dev/null || $PIP_CMD install -U openai-whisper
  echo "✅ Whisper installed"
else
  echo "⏭️  Skipped Whisper installation"
fi

echo ""
echo "🚀 Setup complete! You can now use the Bilibili Summarizer skill."

#!/bin/bash
# One-line remote installer for Bilibili Summarizer Skill
# Usage: curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/bilibili-summarizer-skill/main/install_remote.sh | bash

set -e

REPO_URL="https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git"
SKILL_NAME="bilibili-summarizer"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Bilibili Summarizer Skill - Remote Installer"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Detect OpenClaw skills directory
if [ -d "$HOME/.openclaw/skills" ]; then
  SKILLS_DIR="$HOME/.openclaw/skills"
  echo "✓ Found user-level skills directory"
elif [ -d "/projects/.openclaw/skills" ]; then
  SKILLS_DIR="/projects/.openclaw/skills"
  echo "✓ Found project-level skills directory"
else
  echo "⚠️  No existing skills directory found"
  echo "   Creating at: $HOME/.openclaw/skills"
  SKILLS_DIR="$HOME/.openclaw/skills"
  mkdir -p "$SKILLS_DIR"
fi

INSTALL_PATH="$SKILLS_DIR/$SKILL_NAME"

# Check if already installed
if [ -d "$INSTALL_PATH" ]; then
  echo ""
  echo "⚠️  Skill already exists at: $INSTALL_PATH"
  read -p "   Overwrite? [y/N]: " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$INSTALL_PATH"
    echo "✓ Removed existing installation"
  else
    echo "❌ Installation cancelled"
    exit 0
  fi
fi

# Clone repository
echo ""
echo "📦 Downloading skill..."
if command -v git &> /dev/null; then
  git clone --quiet "$REPO_URL" "$INSTALL_PATH"
  echo "✓ Downloaded via git"
else
  echo "⚠️  Git not found, downloading ZIP..."
  TEMP_ZIP="/tmp/${SKILL_NAME}.zip"
  curl -fsSL "${REPO_URL}/archive/refs/heads/main.zip" -o "$TEMP_ZIP"
  unzip -q "$TEMP_ZIP" -d /tmp/
  mv "/tmp/${SKILL_NAME}-main" "$INSTALL_PATH"
  rm "$TEMP_ZIP"
  echo "✓ Downloaded via ZIP"
fi

# Install dependencies
echo ""
echo "🔧 Installing dependencies..."
cd "$INSTALL_PATH"
if bash install.sh > /tmp/bilibili-install.log 2>&1; then
  echo "✓ Dependencies installed"
else
  echo "⚠️  Some dependencies may have failed (check /tmp/bilibili-install.log)"
fi

# Run tests
echo ""
echo "🧪 Running tests..."
if bash test.sh > /tmp/bilibili-test.log 2>&1; then
  echo "✓ All tests passed"
else
  echo "⚠️  Some tests failed (check /tmp/bilibili-test.log)"
  echo "   Installation may still work, but verification recommended"
fi

# Summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Installation complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📁 Installed to: $INSTALL_PATH"
echo ""
echo "🚀 Ready to use! Try:"
echo "   Send a Bilibili URL to your OpenClaw agent"
echo ""
echo "   Example:"
echo "   > 总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD"
echo ""
echo "📖 Documentation:"
echo "   - Quick ref: cat $INSTALL_PATH/QUICKREF.txt"
echo "   - Full docs: cat $INSTALL_PATH/SKILL.md"
echo ""
echo "🧪 Test again: cd $INSTALL_PATH && bash test.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

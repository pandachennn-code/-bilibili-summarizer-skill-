#!/bin/bash
# Prepare for GitHub release

set -e

echo "🚀 Preparing Bilibili Summarizer for GitHub release..."
echo ""

# 1. Check if we're in the right directory
if [ ! -f "SKILL.md" ]; then
  echo "❌ Error: SKILL.md not found. Run this script from the skill root directory."
  exit 1
fi

# 2. Verify all required files exist
echo "📋 Checking required files..."
REQUIRED_FILES=(
  "SKILL.md"
  "README.md"
  "LICENSE"
  "CONTRIBUTING.md"
  "install.sh"
  "test.sh"
  "scripts/bilibili_summarizer.sh"
  "scripts/save_summary.sh"
)

for file in "${REQUIRED_FILES[@]}"; do
  if [ -f "$file" ]; then
    echo "  ✓ $file"
  else
    echo "  ✗ $file (missing)"
    exit 1
  fi
done

# 3. Run tests
echo ""
echo "🧪 Running test suite..."
if bash test.sh > /tmp/test-output.txt 2>&1; then
  echo "  ✅ All tests passed"
else
  echo "  ❌ Tests failed. Output:"
  cat /tmp/test-output.txt
  exit 1
fi

# 4. Check for uncommitted changes
echo ""
echo "🔍 Checking git status..."
if [ -d ".git" ]; then
  git add -A
  if git diff --cached --quiet; then
    echo "  ✓ No changes to commit"
  else
    echo "  📝 You have uncommitted changes:"
    git diff --cached --name-only
    echo ""
    read -p "Commit these changes? [y/N]: " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      read -p "Commit message: " commit_msg
      git commit -m "$commit_msg"
      echo "  ✅ Changes committed"
    fi
  fi
else
  echo "  ⚠️  Not a git repository (run 'git init' first)"
fi

# 5. Create GitHub-ready README
echo ""
echo "📝 Preparing GitHub README..."
if [ -f "README_GITHUB.md" ]; then
  # Use the GitHub version as main README
  cp README.md README_ORIGINAL.md
  cp README_GITHUB.md README.md
  echo "  ✅ README.md updated for GitHub"
  echo "  📄 Original saved as README_ORIGINAL.md"
fi

# 6. Generate version info
echo ""
echo "📊 Generating version info..."
VERSION="1.0.0"
DATE=$(date +%Y-%m-%d)
cat > VERSION <<EOF
Version: $VERSION
Released: $DATE
Status: Production Ready
Lines of Code: $(find scripts -name "*.sh" -exec wc -l {} + | tail -1 | awk '{print $1}')
Documentation: $(find . -name "*.md" -exec wc -l {} + | tail -1 | awk '{print $1}')
EOF
echo "  ✅ VERSION file created"

# 7. Create release notes template
echo ""
echo "📋 Creating release notes template..."
cat > RELEASE_NOTES.md <<EOF
# Release v$VERSION - $DATE

## ✨ Features

- Auto-extract Bilibili video metadata (title, uploader, stats)
- Retrieve subtitles/captions (Chinese priority)
- AI-powered intelligent summarization
- Auto-save to memory system (daily + long-term)
- Support short URLs (b23.tv)
- Anti-bot measures with custom headers
- Graceful fallback for missing subtitles
- Complete test suite (5 tests)

## 📦 Installation

\`\`\`bash
git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git
cd bilibili-summarizer-skill
bash install.sh
bash test.sh
\`\`\`

## 🧪 Testing

All 5 tests passing:
- ✅ Dependencies validation
- ✅ URL pattern matching
- ✅ JSON structure validation
- ✅ File permissions
- ✅ Memory write operations

## 📚 Documentation

- [SKILL.md](SKILL.md) - Technical reference
- [HOWTO.md](HOWTO.md) - Integration guide
- [EXAMPLES.md](examples/EXAMPLES.md) - Usage examples
- [ARCHITECTURE.md](ARCHITECTURE.md) - System design

## 🙏 Acknowledgments

Built with yt-dlp, OpenClaw, and 🐼 vibes.

## 📝 Full Changelog

- Initial release
- Complete documentation suite
- Production-ready implementation
- Automated test coverage
EOF
echo "  ✅ RELEASE_NOTES.md created"

# 8. Summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Ready for GitHub!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Next steps:"
echo ""
echo "1. Create GitHub repository:"
echo "   - Go to: https://github.com/new"
echo "   - Name: bilibili-summarizer-skill"
echo "   - Description: OpenClaw skill for auto-extracting and memorizing Bilibili videos"
echo "   - Public/Private: Your choice"
echo "   - DON'T initialize with README (we have ours)"
echo ""
echo "2. Push to GitHub:"
echo "   git remote add origin https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "3. Create release:"
echo "   - Go to: https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/releases/new"
echo "   - Tag: v$VERSION"
echo "   - Title: Bilibili Summarizer v$VERSION"
echo "   - Description: Copy from RELEASE_NOTES.md"
echo "   - Publish!"
echo ""
echo "4. Share:"
echo "   - Add topics: openclaw, skill, bilibili, ai, video-summarization"
echo "   - Share link in OpenClaw community"
echo "   - Add to skills.sh registry (if available)"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📦 Files ready for commit:"
git ls-files 2>/dev/null | grep -v ".git" | head -20 || find . -type f -not -path "./.git/*" | grep -v "/\." | head -20
echo ""
echo "🎉 Happy releasing!"

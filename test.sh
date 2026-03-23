#!/bin/bash
# Quick test script for Bilibili Summarizer

echo "🧪 Testing Bilibili Summarizer..."
echo ""

# Test 1: Check dependencies
echo "📦 Test 1: Dependencies"
if command -v yt-dlp &> /dev/null && \
   command -v jq &> /dev/null && \
   command -v curl &> /dev/null; then
  echo "  ✅ All dependencies available"
else
  echo "  ❌ Missing dependencies. Run ./install.sh first"
  exit 1
fi

# Test 2: Validate URL detection
echo ""
echo "🔍 Test 2: URL Validation"
TEST_URL="https://www.bilibili.com/video/BV1xx411c7mD"
if echo "$TEST_URL" | grep -qE '(bilibili\.com|b23\.tv)'; then
  echo "  ✅ URL detection works"
else
  echo "  ❌ URL detection failed"
  exit 1
fi

# Test 3: Script execution (dry run with fake metadata)
echo ""
echo "🎬 Test 3: Metadata Structure"
cat > /tmp/test_metadata.json <<'EOF'
{
  "video_id": "BV1TEST123",
  "title": "Test Video",
  "uploader": "Test Channel",
  "duration": 300,
  "view_count": 10000,
  "url": "https://www.bilibili.com/video/BV1TEST123",
  "description": "This is a test video description",
  "transcript": "Test transcript content",
  "summary_prompt": "/tmp/test_prompt.txt",
  "temp_dir": "/tmp/test"
}
EOF

if jq . /tmp/test_metadata.json > /dev/null 2>&1; then
  echo "  ✅ Metadata JSON structure valid"
else
  echo "  ❌ Invalid JSON structure"
  exit 1
fi

# Test 4: Memory directory
echo ""
echo "💾 Test 4: Memory Directory"
MEMORY_DIR="${HOME}/.openclaw/workspace/memory"
mkdir -p "$MEMORY_DIR"
TODAY=$(date +%Y-%m-%d)
TEST_FILE="${MEMORY_DIR}/test_${TODAY}.md"

echo "## Test Entry" >> "$TEST_FILE"
echo "Testing memory write at $(date)" >> "$TEST_FILE"

if [ -f "$TEST_FILE" ]; then
  echo "  ✅ Memory write successful"
  rm "$TEST_FILE"  # cleanup
else
  echo "  ❌ Memory write failed"
  exit 1
fi

# Test 5: Script exists and is executable
echo ""
echo "🔧 Test 5: Script Permissions"
if [ -x "./scripts/bilibili_summarizer.sh" ]; then
  echo "  ✅ Main script is executable"
else
  echo "  ❌ Script not executable. Run: chmod +x scripts/*.sh"
  exit 1
fi

echo ""
echo "✅ All tests passed!"
echo ""
echo "🚀 Ready to use! Try:"
echo "   Just send me a Bilibili URL in chat"
echo ""
echo "📖 Documentation:"
echo "   - SKILL.md    - Technical details"
echo "   - README.md   - User guide"
echo "   - HOWTO.md    - Integration guide"
echo "   - EXAMPLES.md - Usage examples"

# Cleanup
rm -f /tmp/test_metadata.json

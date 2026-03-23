#!/bin/bash
# Save Bilibili summary to memory files
# Usage: ./save_summary.sh <metadata_json> <summary_text> [--agents]

set -euo pipefail

WORKSPACE="${HOME}/.openclaw/workspace"
MEMORY_DIR="${WORKSPACE}/memory"

if [ $# -lt 2 ]; then
  echo "Usage: $0 <metadata_json> <summary_text> [--agents]"
  exit 1
fi

METADATA_FILE="$1"
SUMMARY_TEXT="$2"
SAVE_TO_AGENTS="${3:-}"

# Read metadata
VIDEO_ID=$(jq -r '.video_id' "$METADATA_FILE")
TITLE=$(jq -r '.title' "$METADATA_FILE")
UPLOADER=$(jq -r '.uploader' "$METADATA_FILE")
DURATION=$(jq -r '.duration' "$METADATA_FILE")
VIEW_COUNT=$(jq -r '.view_count' "$METADATA_FILE")
BILIBILI_URL=$(jq -r '.url' "$METADATA_FILE")

# Save to daily memory
TODAY=$(date +%Y-%m-%d)
TIMESTAMP=$(date '+%Y-%m-%d %H:%M')
MEMORY_FILE="${MEMORY_DIR}/${TODAY}.md"

mkdir -p "$MEMORY_DIR"

cat >> "$MEMORY_FILE" <<EOF

## 📺 Bilibili Learning: $TITLE

- **链接**: $BILIBILI_URL
- **UP主**: $UPLOADER
- **时长**: ${DURATION}s ($(printf '%d:%02d' $((DURATION/60)) $((DURATION%60))))
- **播放量**: $(printf "%'d" $VIEW_COUNT)
- **学习时间**: $TIMESTAMP

$SUMMARY_TEXT

---

EOF

echo "✅ Saved to daily memory: $MEMORY_FILE"

# Optionally save to AGENTS.md
if [ "$SAVE_TO_AGENTS" = "--agents" ]; then
  AGENTS_FILE="${WORKSPACE}/AGENTS.md"
  
  cat >> "$AGENTS_FILE" <<EOF

### 🎓 Learned from: $TITLE (Bilibili)

**Source**: $BILIBILI_URL | **Date**: $TODAY | **UP主**: $UPLOADER

$SUMMARY_TEXT

---

EOF
  
  echo "✅ Added to AGENTS.md"
fi

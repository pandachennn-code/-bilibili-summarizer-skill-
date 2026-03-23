#!/bin/bash
# Bilibili Video Summarizer - Main Script
# Usage: ./bilibili_summarizer.sh <bilibili_url>

set -euo pipefail

# Configuration
WORKSPACE="${HOME}/.openclaw/workspace"
MEMORY_DIR="${WORKSPACE}/memory"
TEMP_DIR="/tmp/bilibili_$(date +%s)"
mkdir -p "$MEMORY_DIR" "$TEMP_DIR"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# Validate dependencies
check_dependencies() {
  local missing=()
  for cmd in yt-dlp jq curl; do
    if ! command -v "$cmd" &> /dev/null; then
      missing+=("$cmd")
    fi
  done
  
  if [ ${#missing[@]} -gt 0 ]; then
    log_error "Missing dependencies: ${missing[*]}"
    log_info "Install with: pip install yt-dlp && apt-get install jq curl"
    exit 1
  fi
}

# Validate Bilibili URL
validate_url() {
  local url="$1"
  if echo "$url" | grep -qE '(bilibili\.com|b23\.tv)'; then
    log_info "Valid Bilibili URL detected"
    return 0
  else
    log_error "Invalid Bilibili URL: $url"
    exit 1
  fi
}

# Expand short URLs
expand_url() {
  local url="$1"
  if echo "$url" | grep -q 'b23.tv'; then
    log_info "Expanding short URL..."
    url=$(curl -sL -o /dev/null -w '%{url_effective}' "$url")
    log_info "Expanded to: $url"
  fi
  echo "$url"
}

# Extract video metadata
extract_metadata() {
  local url="$1"
  log_info "Extracting video metadata..."
  
  # Download metadata only (no video)
  # Add user-agent and referer to bypass anti-bot measures
  yt-dlp --skip-download \
         --write-info-json \
         --write-sub \
         --sub-lang zh-Hans,zh-CN,zh \
         --sub-format vtt \
         --user-agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" \
         --referer "https://www.bilibili.com/" \
         --output "${TEMP_DIR}/video" \
         "$url" 2>&1 | grep -v "WARNING" || true
  
  # Find the generated JSON file
  local json_file=$(find "$TEMP_DIR" -name "*.info.json" | head -1)
  
  if [ ! -f "$json_file" ]; then
    log_error "Failed to extract metadata (possible anti-bot block)"
    log_warn "Trying alternative method..."
    
    # Fallback: Create minimal metadata from URL
    local video_id=$(echo "$url" | grep -oP 'BV[a-zA-Z0-9]+')
    cat > "${TEMP_DIR}/video.info.json" <<EOF
{
  "id": "$video_id",
  "title": "Bilibili Video $video_id",
  "description": "Unable to extract full metadata due to access restrictions. Please provide video description manually or try again later.",
  "uploader": "Unknown",
  "duration": 0,
  "view_count": 0,
  "upload_date": "$(date +%Y%m%d)"
}
EOF
    json_file="${TEMP_DIR}/video.info.json"
    log_warn "Using fallback metadata - summary will be limited"
  fi
  
  echo "$json_file"
}

# Parse metadata
parse_metadata() {
  local json_file="$1"
  
  VIDEO_ID=$(jq -r '.id // "unknown"' "$json_file")
  TITLE=$(jq -r '.title // "Untitled"' "$json_file")
  DESCRIPTION=$(jq -r '.description // ""' "$json_file")
  UPLOADER=$(jq -r '.uploader // "Unknown"' "$json_file")
  DURATION=$(jq -r '.duration // 0' "$json_file")
  VIEW_COUNT=$(jq -r '.view_count // 0' "$json_file")
  UPLOAD_DATE=$(jq -r '.upload_date // ""' "$json_file")
  
  log_info "Video: $TITLE"
  log_info "Uploader: $UPLOADER"
  log_info "Duration: ${DURATION}s | Views: $VIEW_COUNT"
}

# Extract transcript from subtitles
extract_transcript() {
  log_info "Looking for subtitles..."
  
  local subtitle_file=$(find "$TEMP_DIR" -name "*.vtt" -o -name "*.srt" | head -1)
  
  if [ -f "$subtitle_file" ]; then
    log_info "Subtitle found: $(basename "$subtitle_file")"
    
    # Convert VTT/SRT to plain text
    sed -E '/^[0-9]+$/d; /^[0-9]{2}:[0-9]{2}.*-->.*$/d; /^WEBVTT/d; /^Kind:/d; /^Language:/d; /^$/d' \
      "$subtitle_file" > "${TEMP_DIR}/transcript.txt"
    
    TRANSCRIPT=$(cat "${TEMP_DIR}/transcript.txt")
    TRANSCRIPT_LENGTH=$(wc -w <<< "$TRANSCRIPT")
    
    log_info "Transcript extracted: $TRANSCRIPT_LENGTH words"
    return 0
  else
    log_warn "No subtitles found, using description only"
    echo "$DESCRIPTION" > "${TEMP_DIR}/transcript.txt"
    TRANSCRIPT="$DESCRIPTION"
    return 1
  fi
}

# Generate summary (to be called by AI)
generate_summary_prompt() {
  cat > "${TEMP_DIR}/summary_prompt.txt" <<EOF
请总结以下 Bilibili 视频内容:

**标题**: $TITLE
**UP主**: $UPLOADER
**时长**: ${DURATION}秒
**播放量**: $VIEW_COUNT

**描述**:
$DESCRIPTION

**字幕/转写内容**:
$TRANSCRIPT

---

请按以下格式输出总结:

### 📌 核心主题
(一句话概括视频主题)

### 🎯 关键要点
- 要点1
- 要点2
- 要点3
(3-5个核心观点)

### 💡 可操作建议
(如果有实用建议或最佳实践,列出来)

### 🏷️ 相关技术/概念
(提到的技术栈、框架、术语等)

### 🤔 个人评价
(这个视频的价值如何?是否值得加入长期记忆?)
EOF

  echo "${TEMP_DIR}/summary_prompt.txt"
}

# Save to memory
save_to_memory() {
  local summary="$1"
  local today=$(date +%Y-%m-%d)
  local timestamp=$(date '+%Y-%m-%d %H:%M')
  local memory_file="${MEMORY_DIR}/${today}.md"
  
  log_info "Saving to daily memory: $memory_file"
  
  cat >> "$memory_file" <<EOF

## 📺 Bilibili Learning: $TITLE

- **链接**: $BILIBILI_URL
- **UP主**: $UPLOADER
- **时长**: ${DURATION}s ($(printf '%d:%02d' $((DURATION/60)) $((DURATION%60))))
- **播放量**: $(printf "%'d" $VIEW_COUNT)
- **学习时间**: $timestamp

$summary

---

EOF

  log_info "✅ Saved to $memory_file"
}

# Save to AGENTS.md (for significant learning)
save_to_agents() {
  local key_insights="$1"
  local agents_file="${WORKSPACE}/AGENTS.md"
  local timestamp=$(date '+%Y-%m-%d')
  
  log_info "Adding to AGENTS.md..."
  
  cat >> "$agents_file" <<EOF

### 🎓 Learned from: $TITLE (Bilibili)

**Source**: $BILIBILI_URL | **Date**: $timestamp | **UP主**: $UPLOADER

$key_insights

---

EOF

  log_info "✅ Added to AGENTS.md"
}

# Main execution
main() {
  if [ $# -eq 0 ]; then
    log_error "Usage: $0 <bilibili_url>"
    exit 1
  fi
  
  BILIBILI_URL="$1"
  
  log_info "Starting Bilibili Summarizer..."
  
  # Checks
  check_dependencies
  validate_url "$BILIBILI_URL"
  BILIBILI_URL=$(expand_url "$BILIBILI_URL")
  
  # Extract
  JSON_FILE=$(extract_metadata "$BILIBILI_URL")
  parse_metadata "$JSON_FILE"
  extract_transcript || log_warn "Proceeding with description only"
  
  # Generate prompt for AI
  SUMMARY_PROMPT=$(generate_summary_prompt)
  
  log_info "✅ Extraction complete"
  log_info "📝 Summary prompt saved to: $SUMMARY_PROMPT"
  echo ""
  echo "---"
  echo ""
  cat "$SUMMARY_PROMPT"
  echo ""
  echo "---"
  echo ""
  log_info "Next step: AI should read this prompt and generate summary"
  log_info "Then call save_to_memory() and optionally save_to_agents()"
  
  # Output metadata for AI to use
  cat > "${TEMP_DIR}/metadata.json" <<EOF
{
  "video_id": "$VIDEO_ID",
  "title": "$TITLE",
  "uploader": "$UPLOADER",
  "duration": $DURATION,
  "view_count": $VIEW_COUNT,
  "url": "$BILIBILI_URL",
  "description": $(echo "$DESCRIPTION" | jq -Rs .),
  "transcript": $(echo "$TRANSCRIPT" | jq -Rs .),
  "summary_prompt": "$SUMMARY_PROMPT",
  "temp_dir": "$TEMP_DIR"
}
EOF
  
  echo "${TEMP_DIR}/metadata.json"
}

main "$@"

# Cleanup is optional - comment out to keep temp files for debugging
# trap 'log_info "Cleaning up..."; rm -rf "$TEMP_DIR"' EXIT
log_info "Temp files kept at: $TEMP_DIR (for debugging)"

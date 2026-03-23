#!/bin/bash
# Bilibili Video Summarizer - Main Script with Full Fallback Support
# Usage: ./bilibili_summarizer.sh <bilibili_url>

set -euo pipefail

# Configuration
WORKSPACE="${HOME}/.openclaw/workspace"
MEMORY_DIR="${WORKSPACE}/memory"
TEMP_DIR="/tmp/bilibili_$(date +%s)"
mkdir -p "$MEMORY_DIR" "$TEMP_DIR"

# EdgeBrowser skill path (auto-detect)
EDGEBROWSER_PATH="/usr/local/lib/.nvm/versions/node/v22.17.0/lib/node_modules/openclaw/skills/tencent/edgebrowser"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }
log_debug() { echo -e "${BLUE}[DEBUG]${NC} $*"; }

# Validate dependencies
check_dependencies() {
  local missing=()
  for cmd in jq curl python3; do
    if ! command -v "$cmd" &> /dev/null; then
      missing+=("$cmd")
    fi
  done
  
  # yt-dlp is optional (will use fallback if missing)
  if ! command -v yt-dlp &> /dev/null; then
    log_warn "yt-dlp not found, will use fallback method"
  fi
  
  if [ ${#missing[@]} -gt 0 ]; then
    log_error "Missing required dependencies: ${missing[*]}"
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
    url=$(curl -sL -o /dev/null -w '%{url_effective}' "$url" 2>/dev/null || echo "$url")
    log_info "Expanded to: $url"
  fi
  echo "$url"
}

# Method 1: Extract with yt-dlp (primary)
extract_with_ytdlp() {
  local url="$1"
  
  if ! command -v yt-dlp &> /dev/null; then
    log_debug "yt-dlp not available, skipping"
    return 1
  fi
  
  log_info "Method 1: Trying yt-dlp..."
  
  # Download metadata with anti-bot headers
  if yt-dlp --skip-download \
         --write-info-json \
         --write-sub \
         --sub-lang zh-Hans,zh-CN,zh \
         --sub-format vtt \
         --user-agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
         --referer "https://www.bilibili.com/" \
         --output "${TEMP_DIR}/video" \
         "$url" &>/dev/null; then
    
    local json_file=$(find "$TEMP_DIR" -name "*.info.json" | head -1)
    if [ -f "$json_file" ]; then
      log_info "✓ yt-dlp extraction successful"
      echo "$json_file"
      return 0
    fi
  fi
  
  log_warn "✗ yt-dlp extraction failed"
  return 1
}

# Method 2: Extract with EdgeBrowser (fallback)
extract_with_edgebrowser() {
  local url="$1"
  
  if [ ! -f "$EDGEBROWSER_PATH/scripts/tba_markdown.py" ]; then
    log_debug "EdgeBrowser skill not found at $EDGEBROWSER_PATH"
    return 1
  fi
  
  log_info "Method 2: Trying EdgeBrowser skill..."
  
  # Call EdgeBrowser to fetch page content
  local output=$(cd "$EDGEBROWSER_PATH" && python3 scripts/tba_markdown.py "$url" 2>&1)
  
  if echo "$output" | grep -q '"success": true'; then
    log_info "✓ EdgeBrowser extraction successful"
    
    # Extract markdown content from JSON
    local markdown=$(echo "$output" | jq -r '.result' 2>/dev/null || echo "")
    
    if [ -z "$markdown" ]; then
      log_warn "✗ Failed to parse EdgeBrowser response"
      return 1
    fi
    
    # Parse title and description from markdown
    local title=$(echo "$markdown" | grep -m1 "^#" | sed 's/^#* *//' | head -1)
    local uploader=$(echo "$markdown" | grep -oP '(?<=space\.bilibili\.com/)\d+' | head -1)
    local view_count=$(echo "$markdown" | grep -oP '\d+\.\d+万' | head -1 | sed 's/万/0000/' | sed 's/\.//')
    
    # Extract video BV id
    local video_id=$(echo "$url" | grep -oP 'BV[a-zA-Z0-9]+')
    
    # Create metadata JSON
    cat > "${TEMP_DIR}/edgebrowser.info.json" <<EOF
{
  "id": "$video_id",
  "title": "$title",
  "description": $(echo "$markdown" | head -500 | jq -Rs .),
  "uploader": "UP${uploader:-Unknown}",
  "duration": 0,
  "view_count": ${view_count:-0},
  "upload_date": "$(date +%Y%m%d)",
  "webpage_url": "$url",
  "extractor": "edgebrowser"
}
EOF
    
    echo "${TEMP_DIR}/edgebrowser.info.json"
    return 0
  fi
  
  log_warn "✗ EdgeBrowser extraction failed"
  return 1
}

# Method 3: Minimal fallback (last resort)
create_minimal_metadata() {
  local url="$1"
  log_info "Method 3: Creating minimal metadata..."
  
  local video_id=$(echo "$url" | grep -oP 'BV[a-zA-Z0-9]+')
  
  cat > "${TEMP_DIR}/minimal.info.json" <<EOF
{
  "id": "$video_id",
  "title": "Bilibili Video $video_id",
  "description": "Unable to extract full metadata. Please manually provide video description or try again later. URL: $url",
  "uploader": "Unknown",
  "duration": 0,
  "view_count": 0,
  "upload_date": "$(date +%Y%m%d)",
  "webpage_url": "$url",
  "extractor": "minimal_fallback"
}
EOF
  
  log_warn "Using minimal metadata - AI summary will be limited"
  echo "${TEMP_DIR}/minimal.info.json"
  return 0
}

# Extract video metadata with automatic fallback
extract_metadata() {
  local url="$1"
  log_info "Starting metadata extraction with automatic fallback..."
  
  # Try methods in order: yt-dlp → EdgeBrowser → minimal
  local json_file=""
  
  if json_file=$(extract_with_ytdlp "$url"); then
    log_info "Using yt-dlp metadata"
  elif json_file=$(extract_with_edgebrowser "$url"); then
    log_info "Using EdgeBrowser metadata"
  else
    json_file=$(create_minimal_metadata "$url")
    log_info "Using minimal fallback metadata"
  fi
  
  echo "$json_file"
}

# Extract subtitle content
extract_subtitle() {
  local temp_dir="$1"
  
  # Find subtitle files
  local subtitle_file=$(find "$temp_dir" -name "*.vtt" -o -name "*.srt" 2>/dev/null | head -1)
  
  if [ -f "$subtitle_file" ]; then
    log_info "Found subtitle file: $(basename "$subtitle_file")"
    # Convert VTT/SRT to plain text
    sed -E '/^[0-9]+$/d; /^[0-9]{2}:[0-9]{2}.*-->.*$/d; /^$/d; /^WEBVTT$/d' "$subtitle_file" > "${temp_dir}/transcript.txt"
    echo "${temp_dir}/transcript.txt"
    return 0
  else
    log_warn "No subtitle found"
    return 1
  fi
}

# Generate AI summary prompt
generate_summary_prompt() {
  local json_file="$1"
  local transcript_file="${2:-}"
  
  local title=$(jq -r '.title // "Unknown"' "$json_file")
  local description=$(jq -r '.description // "No description"' "$json_file" | head -c 2000)
  local uploader=$(jq -r '.uploader // "Unknown"' "$json_file")
  local duration=$(jq -r '.duration // 0' "$json_file")
  local view_count=$(jq -r '.view_count // 0' "$json_file")
  local url=$(jq -r '.webpage_url // "Unknown"' "$json_file")
  
  local transcript_content=""
  if [ -n "$transcript_file" ] && [ -f "$transcript_file" ]; then
    transcript_content=$(head -c 10000 "$transcript_file")
  fi
  
  cat <<EOF
请总结以下 Bilibili 视频的内容：

【视频信息】
- 标题: $title
- UP主: $uploader
- 时长: $duration 秒
- 播放量: $view_count
- 链接: $url

【视频描述】
$description

${transcript_content:+【字幕内容】
$transcript_content}

请按以下格式生成结构化总结：

## 📌 核心主题
（一句话概括视频的核心内容）

## 🎯 关键要点
（3-5个核心观点，每个用一句话说明）

## 💡 可操作建议
（实用技巧或建议）

## 🏷️ 相关技术/概念
（提到的技术名词、概念等）

请确保总结简洁、准确、有价值。
EOF
}

# Save summary to memory
save_to_memory() {
  local json_file="$1"
  local summary="$2"
  
  local today=$(date +%Y-%m-%d)
  local timestamp=$(date '+%Y-%m-%d %H:%M')
  local memory_file="${MEMORY_DIR}/${today}.md"
  
  local title=$(jq -r '.title // "Unknown"' "$json_file")
  local uploader=$(jq -r '.uploader // "Unknown"' "$json_file")
  local url=$(jq -r '.webpage_url // "Unknown"' "$json_file")
  local duration=$(jq -r '.duration // 0' "$json_file")
  local view_count=$(jq -r '.view_count // 0' "$json_file")
  
  # Format duration (seconds to MM:SS)
  local duration_fmt="Unknown"
  if [ "$duration" != "0" ]; then
    duration_fmt=$(printf "%d:%02d" $((duration/60)) $((duration%60)))
  fi
  
  cat >> "$memory_file" <<EOF

## 📺 Bilibili Learning: $title

- **链接**: $url
- **UP主**: $uploader
- **时长**: $duration_fmt | **播放量**: $view_count
- **学习时间**: $timestamp

$summary

---

**标签**: #bilibili #learning #video-summary

EOF
  
  log_info "Summary saved to: $memory_file"
}

# Main function
main() {
  local url="${1:-}"
  
  if [ -z "$url" ]; then
    log_error "Usage: $0 <bilibili_url>"
    exit 1
  fi
  
  log_info "Starting Bilibili Summarizer..."
  
  # Step 1: Check dependencies
  check_dependencies
  
  # Step 2: Validate and expand URL
  validate_url "$url"
  BILIBILI_URL=$(expand_url "$url")
  
  # Step 3: Extract metadata (with automatic fallback)
  METADATA_JSON=$(extract_metadata "$BILIBILI_URL")
  
  if [ ! -f "$METADATA_JSON" ]; then
    log_error "Failed to extract any metadata"
    exit 1
  fi
  
  # Step 4: Extract subtitle (optional)
  TRANSCRIPT_FILE=""
  if TRANSCRIPT_FILE=$(extract_subtitle "$TEMP_DIR"); then
    log_info "Subtitle extracted successfully"
  else
    log_info "No subtitle available, will use description only"
  fi
  
  # Step 5: Generate summary prompt
  log_info "Generating AI summary prompt..."
  PROMPT=$(generate_summary_prompt "$METADATA_JSON" "$TRANSCRIPT_FILE")
  
  # Output prompt for AI to process
  cat <<EOF

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 AI SUMMARY PROMPT (请AI助手处理以下内容)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$PROMPT

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📊 METADATA FILE: $METADATA_JSON
📝 TRANSCRIPT FILE: ${TRANSCRIPT_FILE:-None}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

请AI助手：
1. 阅读上述提示词
2. 生成结构化总结
3. 调用 save_summary.sh 保存到记忆系统

EOF
  
  log_info "Extraction complete! Waiting for AI to generate summary..."
}

# Cleanup on exit
trap 'log_info "Cleaning up..."; rm -rf "$TEMP_DIR"' EXIT

# Run main
main "$@"

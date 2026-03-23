# Bilibili Summarizer Skill

## 📋 Description

Automatically extract, summarize, and memorize Bilibili video content. When users provide a Bilibili URL, this skill:

1. **Extracts** video metadata (title, description, duration, uploader)
2. **Retrieves** subtitles/captions or transcribes audio if available
3. **Summarizes** key insights using AI
4. **Persists** knowledge to memory files and AGENTS.md for long-term learning

## 🎯 Trigger Conditions

Use this skill when:
- User provides a Bilibili URL (e.g., `bilibili.com/video/BV...`, `b23.tv/...`)
- User says "总结这个B站视频", "学习这个视频", "看看这个讲什么"
- User wants to extract knowledge from Bilibili content for future reference

## 🛠️ Tools & Dependencies

### Required Tools
- **yt-dlp** - video metadata & subtitle extraction
- **ffmpeg** - audio processing (optional, for transcription)
- **jq** - JSON parsing
- **curl** - HTTP requests

### Optional Enhancements
- **Whisper** (OpenAI) - for videos without subtitles
- **you-get** - alternative downloader

### Installation Check

```bash
# Check dependencies
which yt-dlp jq curl || echo "Missing dependencies"

# Install yt-dlp if needed
pip install -U yt-dlp
```

## 📖 Usage Workflow

### Step 1: Validate URL

```bash
# Extract video ID from various Bilibili URL formats
BILIBILI_URL="https://www.bilibili.com/video/BV1xx411c7mD"
VIDEO_ID=$(echo "$BILIBILI_URL" | grep -oP 'BV[a-zA-Z0-9]+')
```

### Step 2: Extract Metadata & Subtitles

```bash
# Get video info as JSON
yt-dlp --skip-download --write-info-json --write-sub --sub-lang zh-Hans \
  --output "/tmp/bilibili_%(id)s" "$BILIBILI_URL"

# Parse metadata
VIDEO_JSON="/tmp/bilibili_${VIDEO_ID}.info.json"
TITLE=$(jq -r '.title' "$VIDEO_JSON")
DESCRIPTION=$(jq -r '.description' "$VIDEO_JSON")
UPLOADER=$(jq -r '.uploader' "$VIDEO_JSON")
DURATION=$(jq -r '.duration' "$VIDEO_JSON")
VIEW_COUNT=$(jq -r '.view_count' "$VIDEO_JSON")

# Check for subtitle files
SUBTITLE_FILE=$(ls /tmp/bilibili_${VIDEO_ID}.*.vtt 2>/dev/null | head -1)
```

### Step 3: Extract Text Content

**If subtitles exist:**
```bash
# Convert VTT to plain text
sed -E '/^[0-9]+$/d; /^[0-9]{2}:[0-9]{2}.*-->.*$/d; /^$/d' "$SUBTITLE_FILE" > /tmp/transcript.txt
```

**If no subtitles (fallback):**
```bash
# Option A: Use video description only
echo "$DESCRIPTION" > /tmp/transcript.txt

# Option B: Download audio and transcribe (advanced, requires Whisper)
# yt-dlp -x --audio-format mp3 -o "/tmp/audio.mp3" "$BILIBILI_URL"
# whisper /tmp/audio.mp3 --language Chinese --model medium
```

### Step 4: AI Summarization

The agent should:
1. Read the extracted transcript/description
2. Identify key topics, insights, and actionable knowledge
3. Generate a structured summary with:
   - **核心主题** (main topic)
   - **关键要点** (key points, 3-5 bullet points)
   - **可操作建议** (actionable insights)
   - **相关技术/概念** (related tech/concepts mentioned)

### Step 5: Persist to Memory

**Write to daily memory:**
```bash
TODAY=$(date +%Y-%m-%d)
MEMORY_DIR="$HOME/.openclaw/workspace/memory"
mkdir -p "$MEMORY_DIR"

cat >> "$MEMORY_DIR/$TODAY.md" <<EOF

## 📺 Bilibili Learning: $TITLE

- **链接**: $BILIBILI_URL
- **UP主**: $UPLOADER
- **时长**: ${DURATION}s | **播放量**: $VIEW_COUNT
- **学习时间**: $(date '+%Y-%m-%d %H:%M')

### 核心内容
$SUMMARY

### 标签
#bilibili #learning $(echo "$TITLE" | grep -oE '#[a-zA-Z0-9_]+')

EOF
```

**Update AGENTS.md (if significant learning):**

If the video contains important technical knowledge, coding patterns, or workflows:

```bash
cat >> "$HOME/.openclaw/workspace/AGENTS.md" <<EOF

### 🎓 Learned from: $TITLE (Bilibili)

**Source**: $BILIBILI_URL | **Date**: $(date +%Y-%m-%d)

**Key Insights**:
$KEY_INSIGHTS

**How to apply**: 
$APPLICATION_NOTES

---

EOF
```

## 🧠 Memory Strategy

### When to write to MEMORY.md vs daily notes

- **Daily notes** (`memory/YYYY-MM-DD.md`): 
  - All Bilibili summaries (raw log)
  - Quick reference for "what did I watch today?"

- **AGENTS.md**: 
  - Only significant learning (technical knowledge, new frameworks, best practices)
  - Skills/tools/workflows worth remembering long-term
  - Ask user: "这个内容值得加入长期记忆吗?" if uncertain

- **MEMORY.md**:
  - User preferences discovered (e.g., "喜欢看技术分享视频")
  - Patterns (e.g., "经常在晚上看B站学习")

## 🎨 Response Format

After processing, present to user:

```
✅ **已总结**: [$TITLE]($BILIBILI_URL)

📊 **元数据**
- UP主: $UPLOADER | 时长: ${DURATION}s | 播放: $VIEW_COUNT

🎯 **核心内容**
$SUMMARY

💾 **已保存到**:
- 日常记忆: `memory/$(date +%Y-%m-%d).md`
- 长期知识库: `AGENTS.md` (如果包含重要知识)

🏷️ **标签**: #bilibili #learning ...
```

## 🔧 Error Handling

### Common Issues

1. **Region-restricted video**:
   - Try using `--proxy` with yt-dlp
   - Fallback to description-only summary

2. **No subtitles available**:
   - Use description + comments (via Bilibili API)
   - Ask user if they want audio transcription (time-consuming)

3. **Video unavailable**:
   - Check if URL is valid
   - Try alternative URL formats (b23.tv short links)

### Validation Script

```bash
validate_bilibili_url() {
  local url="$1"
  if echo "$url" | grep -qE '(bilibili\.com|b23\.tv)'; then
    return 0
  else
    echo "❌ 不是有效的 Bilibili URL"
    return 1
  fi
}
```

## 📚 Examples

### Example 1: Technical Tutorial

**Input**: `https://www.bilibili.com/video/BV1xx411c7mD`

**Output**:
```
✅ **已总结**: [Python装饰器深入讲解]

🎯 **核心内容**
- 装饰器本质是闭包函数,用于增强函数功能
- @语法糖等价于 func = decorator(func)
- 实现原理: 高阶函数 + 闭包 + 函数作为一等公民
- 常见场景: 日志记录、权限校验、性能监控

💡 **可操作建议**
- 使用 functools.wraps 保留原函数元数据
- 带参数的装饰器需要三层嵌套

💾 **已保存到**: memory/2026-03-23.md + AGENTS.md
```

### Example 2: Conference Talk

**Input**: "总结这个 https://b23.tv/abc123"

**Processing**:
1. Expand short URL → get full BV link
2. Extract subtitles (conference talks usually have them)
3. Identify main arguments and conclusions
4. Save to daily memory only (unless groundbreaking)

## 🚀 Advanced Features (Future)

- **Batch processing**: summarize entire playlists
- **Auto-tagging**: use LLM to generate semantic tags
- **Cross-reference**: link related videos in memory
- **Spaced repetition**: remind user to review key learnings

## 📝 Notes

- **Rate limiting**: Be respectful to Bilibili's servers
- **Copyright**: Only extract for personal learning, not redistribution
- **Language**: Prioritize Chinese subtitles, fallback to auto-generated if needed

---

**Version**: 1.0  
**Created**: 2026-03-23  
**Maintainer**: 33 (🐼)

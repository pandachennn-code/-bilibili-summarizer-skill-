# Bilibili Summarizer - Architecture Overview

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         USER INPUT                          │
│  "总结这个视频: https://www.bilibili.com/video/BV..."      │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│                    OPENCLAW AGENT (AI)                      │
│  - Detects Bilibili URL                                     │
│  - Loads bilibili-summarizer skill                          │
│  - Orchestrates extraction → summarization → memory         │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│              EXTRACTION LAYER (bash script)                 │
│  scripts/bilibili_summarizer.sh                             │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   yt-dlp     │  │   curl       │  │     jq       │     │
│  │ (metadata)   │  │ (HTTP)       │  │ (JSON parse) │     │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘     │
│         │                  │                  │              │
│         └──────────────────┴──────────────────┘              │
│                            │                                 │
│                            ▼                                 │
│  ┌──────────────────────────────────────────────┐          │
│  │  TEMP FILES                                  │          │
│  │  - video.info.json (metadata)                │          │
│  │  - transcript.txt (subtitles/description)    │          │
│  │  - summary_prompt.txt (AI input)             │          │
│  │  - metadata.json (structured output)         │          │
│  └──────────────────────────────────────────────┘          │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│               SUMMARIZATION LAYER (AI)                      │
│  - Reads summary_prompt.txt                                 │
│  - Generates structured summary:                            │
│    • 核心主题 (main topic)                                  │
│    • 关键要点 (key points)                                  │
│    • 可操作建议 (actionable insights)                       │
│    • 相关技术 (related tech/concepts)                       │
│  - Evaluates importance (AGENTS.md worthy?)                 │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│                PERSISTENCE LAYER (bash script)              │
│  scripts/save_summary.sh                                    │
│                                                              │
│  ┌─────────────────┐         ┌─────────────────┐          │
│  │ Daily Memory    │         │ Long-term KB    │          │
│  │ memory/         │         │ AGENTS.md       │          │
│  │ YYYY-MM-DD.md   │         │ (selective)     │          │
│  └────────┬────────┘         └────────┬────────┘          │
│           │                           │                     │
│           └───────────┬───────────────┘                     │
│                       ▼                                     │
│         ┌──────────────────────────┐                       │
│         │  User Preferences         │                       │
│         │  MEMORY.md                │                       │
│         │  (viewing patterns)       │                       │
│         └──────────────────────────┘                       │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│                       USER OUTPUT                           │
│  ✅ Summary presented with:                                 │
│     - Metadata (title, uploader, stats)                     │
│     - Structured content                                    │
│     - Memory save confirmation                              │
│     - Tags and references                                   │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow

### 1. Input Phase
```
User Message → URL Detection → Skill Trigger
```

### 2. Extraction Phase
```
Bilibili URL
    ↓
yt-dlp --write-info-json --write-sub
    ↓
video.info.json + transcript.txt
    ↓
summary_prompt.txt (structured for AI)
```

### 3. Processing Phase
```
AI reads summary_prompt.txt
    ↓
Analyzes content structure
    ↓
Generates summary (核心主题 + 关键要点 + 建议 + 标签)
    ↓
Evaluates importance (AGENTS.md worthy?)
```

### 4. Persistence Phase
```
Summary Text + Metadata
    ↓
save_summary.sh
    ├─→ memory/YYYY-MM-DD.md (always)
    ├─→ AGENTS.md (if important)
    └─→ MEMORY.md (user patterns)
```

### 5. Output Phase
```
Formatted Response
    ├─ Metadata (📊)
    ├─ Core Content (🎯)
    ├─ Save Confirmation (💾)
    └─ Tags (🏷️)
```

---

## 🧩 Component Responsibilities

### bilibili_summarizer.sh
**Role**: Extraction & Preprocessing
- Validate URL format
- Expand short URLs (b23.tv)
- Call yt-dlp with anti-bot headers
- Extract subtitles or fallback to description
- Generate structured JSON for AI

**Input**: Bilibili URL  
**Output**: JSON metadata + summary prompt

---

### AI Agent (OpenClaw)
**Role**: Orchestration & Intelligence
- Detect Bilibili URLs in messages
- Load and follow SKILL.md instructions
- Execute extraction script
- Read and understand content
- Generate intelligent summary
- Make persistence decisions

**Input**: User message with URL  
**Output**: Structured summary + memory saves

---

### save_summary.sh
**Role**: Memory Persistence
- Write to daily memory file
- Optionally append to AGENTS.md
- Format consistently with timestamps
- Add relevant tags and metadata

**Input**: Metadata JSON + Summary text  
**Output**: Updated memory files

---

## 🛡️ Error Handling Layers

### Layer 1: Network Issues
```
Bilibili API Error
    ↓
Retry with custom headers
    ↓
Fallback to description-only mode
    ↓
Ask user for manual context
```

### Layer 2: Content Extraction
```
No subtitles found
    ↓
Use video description
    ↓
(Optional) Offer audio transcription
    ↓
Proceed with available text
```

### Layer 3: AI Summarization
```
Insufficient content
    ↓
Generate summary from metadata
    ↓
Mark as "基于描述"
    ↓
Still save to memory
```

---

## 📊 Memory Strategy

### Decision Tree: Where to Save?

```
Video Summary Generated
    │
    ├─→ ALWAYS: memory/YYYY-MM-DD.md
    │   (All videos logged for reference)
    │
    ├─→ CONDITIONAL: AGENTS.md
    │   └─ IF: Contains technical knowledge
    │      AND: User confirms importance
    │      AND: Not already covered
    │
    └─→ AGGREGATE: MEMORY.md
        └─ IF: Reveals user patterns
           (e.g., "喜欢看技术教程")
```

---

## 🔧 Configuration Points

### 1. Anti-bot Headers (bilibili_summarizer.sh)
```bash
--user-agent "Mozilla/5.0..."
--referer "https://www.bilibili.com/"
```

### 2. Subtitle Languages (bilibili_summarizer.sh)
```bash
--sub-lang zh-Hans,zh-CN,zh
```

### 3. Memory Paths (save_summary.sh)
```bash
WORKSPACE="${HOME}/.openclaw/workspace"
MEMORY_DIR="${WORKSPACE}/memory"
```

### 4. Temp File Retention (bilibili_summarizer.sh)
```bash
# Comment out trap to keep temp files for debugging
# trap 'rm -rf "$TEMP_DIR"' EXIT
```

---

## 🚀 Performance Characteristics

### Time Complexity
- URL validation: O(1) - regex match
- Metadata extraction: O(n) - network I/O
- Subtitle parsing: O(n) - file read
- AI summarization: O(tokens) - LLM call
- Memory write: O(1) - append operation

### Space Complexity
- Temp files: ~1-5 MB (auto-cleaned)
- Memory entry: ~500 bytes per video
- JSON metadata: <1 KB per video

### Bottlenecks
1. **Network I/O**: yt-dlp fetches from Bilibili (5-10s)
2. **AI Processing**: LLM summarization (3-5s)
3. **File I/O**: Minimal (<1s)

---

## 🔮 Extension Points

### Future Enhancements

#### 1. Batch Processing
```
User provides playlist URL
    ↓
Extract all video IDs
    ↓
Process sequentially
    ↓
Generate master summary
```

#### 2. Audio Transcription
```
No subtitles available
    ↓
Download audio with yt-dlp
    ↓
Transcribe with Whisper
    ↓
Proceed with transcript
```

#### 3. Cross-referencing
```
New video summary generated
    ↓
Search existing memories for related topics
    ↓
Add "See also:" links
    ↓
Build knowledge graph
```

#### 4. Spaced Repetition
```
Important content saved to AGENTS.md
    ↓
Schedule review reminder (1d, 3d, 7d, 30d)
    ↓
Prompt user to revisit concept
    ↓
Track retention
```

---

## 📝 Code Quality Metrics

### Documentation
- ✅ Complete SKILL.md (technical reference)
- ✅ User-facing README.md
- ✅ Integration guide (HOWTO.md)
- ✅ Usage examples (EXAMPLES.md)
- ✅ Inline comments in scripts

### Testing
- ✅ Automated test suite (test.sh)
- ✅ Dependency validation
- ✅ URL pattern matching
- ✅ JSON structure validation
- ✅ Memory write verification

### Maintainability
- ✅ Modular scripts (extraction ↔ persistence)
- ✅ Clear error messages
- ✅ Configurable paths
- ✅ Graceful degradation
- ✅ Version tracking

---

**Version**: 1.0  
**Last Updated**: 2026-03-23  
**Maintainer**: 33 (🐼)

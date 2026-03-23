# Bilibili Summarizer - Skill Integration Guide

## ✅ Skill Status: READY

**Location**: `/projects/.openclaw/skills/bilibili-summarizer/`

**Dependencies**: ✅ Installed (yt-dlp, jq, curl, python3)

---

## 🎯 What This Skill Does

Automatically extracts and summarizes Bilibili video content, then saves it to your memory for long-term learning.

### Workflow

```
User provides Bilibili URL
    ↓
Extract metadata (title, uploader, duration, views)
    ↓
Get subtitles/captions (if available)
    ↓
AI generates intelligent summary
    ↓
Save to daily memory (memory/YYYY-MM-DD.md)
    ↓
Optionally add to long-term knowledge base (AGENTS.md)
```

---

## 🚀 How to Use

Just send me a Bilibili link! I'll handle the rest.

### Example 1: Direct URL
```
总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD
```

### Example 2: Short Link
```
https://b23.tv/abc123 学习一下
```

### Example 3: Natural Language
```
看看这个B站视频讲了什么: https://www.bilibili.com/video/BV...
```

---

## 📊 Output Format

After processing, you'll get:

```
✅ **已总结**: [Video Title](URL)

📊 **元数据**
- UP主: Channel Name
- 时长: 15:30
- 播放: 128,456

🎯 **核心内容**
### 📌 核心主题
(一句话概括)

### 🎯 关键要点
- Point 1
- Point 2
- Point 3

### 💡 可操作建议
(实用建议)

### 🏷️ 相关技术/概念
(涉及的技术、框架等)

💾 **已保存到**:
- 日常记忆: memory/2026-03-23.md
- 长期知识库: AGENTS.md (如包含重要知识)

🏷️ **标签**: #bilibili #learning #python #ai
```

---

## 🧠 Memory Strategy

### Where Summaries Go

1. **Daily Memory** (`memory/YYYY-MM-DD.md`)
   - All video summaries are logged here
   - Quick reference for "what did I watch today?"

2. **AGENTS.md** (selective)
   - Only important technical knowledge goes here
   - Skills, frameworks, best practices worth remembering
   - I'll ask you: "这个内容值得加入长期记忆吗?"

3. **MEMORY.md** (patterns)
   - User preferences (e.g., "喜欢看技术教程")
   - Viewing habits (e.g., "通常晚上学习")

---

## 🛠️ Technical Details

### Scripts

- **`scripts/bilibili_summarizer.sh`**: Main extraction script
  - Extracts metadata + subtitles
  - Generates AI summarization prompt
  - Outputs structured JSON

- **`scripts/save_summary.sh`**: Save summaries to memory
  - Writes to daily memory
  - Optionally adds to AGENTS.md

### Dependencies

- **yt-dlp**: Video metadata & subtitle extraction
- **jq**: JSON parsing
- **curl**: HTTP requests
- **ffmpeg** (optional): Audio transcription

### Error Handling

1. **412 Error (Anti-bot)**:
   - Uses fallback metadata
   - Relies on user-provided context

2. **No Subtitles**:
   - Uses video description instead
   - Can optionally transcribe audio (with Whisper)

3. **Region-restricted**:
   - Can use proxy if configured
   - Falls back to description-only mode

---

## 📝 Integration Points

### When This Skill Triggers

The skill activates when:
- Message contains Bilibili URL (bilibili.com, b23.tv)
- User says "总结B站视频", "学习这个视频"
- User explicitly requests Bilibili content extraction

### Agent Behavior

When I receive a Bilibili URL, I will:

1. **Validate** the URL format
2. **Extract** metadata and content using the script
3. **Read** the generated summary prompt
4. **Generate** an intelligent summary
5. **Save** to appropriate memory files
6. **Present** the results to you
7. **Ask** if significant content should go to AGENTS.md

---

## 🔍 Example Session

**You**: https://www.bilibili.com/video/BV1xx411c7mD 总结一下

**Me**: 
```
正在提取视频信息...

[执行 bilibili_summarizer.sh]

[读取提取的内容]

✅ **已总结**: [Python装饰器深入讲解]

📊 **元数据**
- UP主: 编程教学频道
- 时长: 15:30
- 播放: 128,456

🎯 **核心内容**
### 📌 核心主题
深入讲解 Python 装饰器的实现原理和应用场景

### 🎯 关键要点
- 装饰器本质是高阶函数,接受函数作为参数并返回新函数
- @语法糖等价于 func = decorator(func)
- 闭包机制使装饰器能够访问外部作用域变量
- 常见应用: 日志、缓存、权限验证、性能监控

### 💡 可操作建议
- 编写装饰器时始终使用 @functools.wraps
- 需要参数的装饰器要实现三层嵌套结构

### 🏷️ 相关技术/概念
Python, 高阶函数, 闭包, functools, 元编程

💾 **已保存到**: memory/2026-03-23.md

🤔 **值得加入长期记忆吗?** 这个内容讲解得很系统,建议加入 AGENTS.md 作为 Python 知识参考。是否添加? [y/N]
```

**You**: y

**Me**:
```
✅ 已添加到 AGENTS.md!

你现在可以:
- 查看完整记录: `cat memory/2026-03-23.md`
- 查看长期知识: `cat AGENTS.md | grep -A 20 "Python装饰器"`
```

---

## 🎨 Customization

### Add Custom Tags

Edit `save_summary.sh` to automatically tag specific topics:

```bash
# Auto-detect tags from content
if echo "$SUMMARY_TEXT" | grep -qi "python"; then
  TAGS="$TAGS #python"
fi
if echo "$SUMMARY_TEXT" | grep -qi "机器学习\|AI\|深度学习"; then
  TAGS="$TAGS #ai #ml"
fi
```

### Enable Audio Transcription

Install Whisper:
```bash
python3 -m pip install openai-whisper
```

Then uncomment the Whisper section in `bilibili_summarizer.sh`.

---

## 🚨 Known Limitations

1. **Anti-bot measures**: Bilibili may block automated requests
   - **Solution**: Use fallback mode with user context

2. **No subtitles**: Some videos lack captions
   - **Solution**: Auto-use description or ask for manual transcription

3. **Rate limiting**: Too many requests may trigger blocks
   - **Solution**: Add delays between requests

4. **Region restrictions**: Some content may be geo-blocked
   - **Solution**: Use proxy or VPN if needed

---

## 🔮 Future Enhancements

- [ ] Batch processing for playlists
- [ ] Auto-tagging with semantic analysis
- [ ] Cross-reference related videos
- [ ] Spaced repetition reminders
- [ ] Integration with note-taking systems (Notion, Obsidian)

---

## 📚 File Structure

```
bilibili-summarizer/
├── SKILL.md              # Full technical documentation
├── README.md             # User-facing guide
├── HOWTO.md              # This file
├── install.sh            # Dependency installer
├── scripts/
│   ├── bilibili_summarizer.sh    # Main extraction
│   └── save_summary.sh            # Memory writer
└── examples/
    └── EXAMPLES.md       # Usage examples
```

---

**Version**: 1.0  
**Status**: Production Ready ✅  
**Last Updated**: 2026-03-23  
**Maintainer**: 33 (🐼)

---

## Quick Reference Commands

```bash
# Test extraction
./scripts/bilibili_summarizer.sh "<bilibili_url>"

# Manual save
./scripts/save_summary.sh <metadata_json> <summary_file> --agents

# Check dependencies
yt-dlp --version && jq --version && curl --version

# View recent memories
cat memory/$(date +%Y-%m-%d).md
```

---

🎉 **Ready to learn from Bilibili!** Just send me any video link and I'll take care of the rest.

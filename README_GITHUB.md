# Bilibili Summarizer - OpenClaw Skill

<div align="center">

![Version](https://img.shields.io/badge/version-1.0-blue.svg)
![Status](https://img.shields.io/badge/status-production-brightgreen.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![OpenClaw](https://img.shields.io/badge/OpenClaw-skill-orange.svg)

**🎬 Auto-extract and memorize Bilibili video content for AI learning**

[Quick Start](#-quick-start) • [Features](#-features) • [Documentation](#-documentation) • [Examples](#-examples)

</div>

---

## 🎯 What is this?

A production-ready OpenClaw skill that automatically:
- 📺 Extracts Bilibili video metadata (title, uploader, stats)
- 📝 Retrieves subtitles/captions (Chinese priority)
- 🧠 Generates AI-powered summaries
- 💾 Saves to memory for long-term knowledge building
- 🏷️ Auto-tags and categorizes content

**Perfect for**: Learning from tech talks, tutorials, conference videos, or any Bilibili content you want to remember.

---

## ✨ Features

- ✅ **Zero-config usage** - Just send a Bilibili URL
- ✅ **Smart extraction** - Metadata + subtitles + descriptions
- ✅ **AI summarization** - Structured summaries with key points
- ✅ **Memory integration** - Auto-save to daily logs & knowledge base
- ✅ **Short URL support** - Works with b23.tv links
- ✅ **Anti-bot measures** - Custom headers to bypass restrictions
- ✅ **Graceful fallback** - Works even without subtitles
- ✅ **Fully tested** - 5 automated tests included

---

## 🚀 Quick Start

### Installation

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git
cd bilibili-summarizer-skill

# Install to OpenClaw skills directory
cp -r . ~/.openclaw/skills/bilibili-summarizer/
# OR for project-level skills
cp -r . /projects/.openclaw/skills/bilibili-summarizer/

# Install dependencies
bash install.sh

# Run tests
bash test.sh
```

### Usage

Simply send a Bilibili URL to your OpenClaw agent:

```
总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD
```

Or use short links:

```
https://b23.tv/abc123 学习一下
```

The agent will automatically extract, summarize, and save to memory!

---

## 📊 Output Example

```
✅ **已总结**: [Python装饰器深入讲解](https://www.bilibili.com/video/BV1xx411c7mD)

📊 **元数据**
- UP主: 编程教学频道 | 时长: 15:30 | 播放: 128,456

🎯 **核心内容**
### 📌 核心主题
深入讲解 Python 装饰器的实现原理和应用场景

### 🎯 关键要点
- 装饰器本质是高阶函数,接受函数作为参数并返回新函数
- @语法糖等价于 func = decorator(func)
- 常见应用: 日志、缓存、权限验证、性能监控

### 💡 可操作建议
- 编写装饰器时始终使用 @functools.wraps
- 需要参数的装饰器要实现三层嵌套结构

### 🏷️ 相关技术/概念
Python, 高阶函数, 闭包, functools, 元编程

💾 **已保存到**:
- 日常记忆: memory/2026-03-23.md
- 长期知识库: AGENTS.md ✅
```

---

## 🧠 Memory Strategy

### Where Summaries Are Saved

| Location | When | Purpose |
|----------|------|---------|
| `memory/YYYY-MM-DD.md` | Always | Daily activity log |
| `AGENTS.md` | Selective | Long-term knowledge (tech insights) |
| `MEMORY.md` | Patterns | User preferences & habits |

### Memory Flow

```
Video URL → Extract → Summarize → Save
                                    ├─ Daily memory (all videos)
                                    ├─ Long-term KB (important only)
                                    └─ User patterns (aggregated)
```

---

## 📚 Documentation

- **[SKILL.md](SKILL.md)** - Complete technical reference for developers
- **[HOWTO.md](HOWTO.md)** - Integration guide for OpenClaw
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System design & data flow
- **[EXAMPLES.md](examples/EXAMPLES.md)** - Usage examples & patterns
- **[QUICKREF.txt](QUICKREF.txt)** - Quick reference card

---

## 🔧 Dependencies

All automatically installed via `install.sh`:

- **yt-dlp** - Video metadata & subtitle extraction
- **jq** - JSON parsing
- **curl** - HTTP requests
- **python3** - Runtime
- **ffmpeg** (optional) - Audio processing

Supports Debian/Ubuntu (apt), RHEL/CentOS (yum), Fedora/TencentOS (dnf).

---

## 🧪 Testing

Run the test suite:

```bash
bash test.sh
```

**Expected output**:
```
✅ Test 1: Dependencies          PASS
✅ Test 2: URL Validation        PASS
✅ Test 3: JSON Structure        PASS
✅ Test 4: Memory Write          PASS
✅ Test 5: Script Permissions    PASS

Result: 5/5 tests passed (100%)
```

---

## 🎨 Customization

### Change Memory Format

Edit `scripts/save_summary.sh` to customize how summaries are saved.

### Add Custom Tags

Modify auto-tagging logic:

```bash
if echo "$SUMMARY_TEXT" | grep -qi "python"; then
  TAGS="$TAGS #python"
fi
```

### Configure Anti-bot Headers

Edit `scripts/bilibili_summarizer.sh` to adjust User-Agent or Referer headers.

---

## 🛡️ Error Handling

The skill handles:

- **Anti-bot blocks (412)** → Custom headers → Fallback mode
- **No subtitles** → Use description → Manual context
- **Region restrictions** → Proxy support → User guidance
- **Network failures** → Retry logic → Clear error messages

---

## 🔮 Roadmap

### Phase 2 (Planned)
- [ ] Batch playlist processing
- [ ] Audio transcription with Whisper
- [ ] Semantic auto-tagging
- [ ] Cross-reference related videos

### Phase 3 (Future)
- [ ] Spaced repetition reminders
- [ ] Notion/Obsidian integration
- [ ] Video timestamp extraction
- [ ] Comment sentiment analysis

---

## 📦 Installation Methods

### Method 1: Direct Install (Recommended)

```bash
# For user-level skills
mkdir -p ~/.openclaw/skills
cd ~/.openclaw/skills
git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git bilibili-summarizer
cd bilibili-summarizer
bash install.sh
```

### Method 2: Project-level Install

```bash
# For project-specific skills
mkdir -p /projects/.openclaw/skills
cd /projects/.openclaw/skills
git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git bilibili-summarizer
cd bilibili-summarizer
bash install.sh
```

### Method 3: Submodule (for existing repos)

```bash
cd your-openclaw-workspace
git submodule add https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git .openclaw/skills/bilibili-summarizer
```

---

## 🤝 Contributing

Contributions welcome! Please:

1. Fork the repo
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📝 License

MIT License - see [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- **yt-dlp** - Powerful video downloader
- **OpenClaw** - AI agent framework
- Built with 🐼 during a vibe coding session

---

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/issues)
- **Discussions**: [GitHub Discussions](https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/discussions)
- **Documentation**: See [SKILL.md](SKILL.md) for technical details

---

## 📈 Stats

- **Lines of Code**: 561
- **Documentation**: 1,484 lines
- **Test Coverage**: 5 automated tests
- **Size**: 72 KB
- **Status**: Production Ready ✅

---

<div align="center">

**⭐ If this skill helps you, please star the repo!**

Made with ❤️ by [33](https://github.com/YOUR_USERNAME)

</div>

# 🚀 Installation Guide for Other OpenClaw Instances

This guide shows how to install the Bilibili Summarizer skill on any OpenClaw instance.

---

## Method 1: One-Line Install (Easiest) 🎯

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/bilibili-summarizer-skill/main/install_remote.sh | bash
```

This will:
1. Clone the repository
2. Install to the correct skills directory
3. Install dependencies
4. Run tests
5. Confirm success

---

## Method 2: Manual Install (Recommended)

### Step 1: Clone the Repository

```bash
# For user-level skills (recommended)
cd ~/.openclaw/skills
git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git bilibili-summarizer

# OR for project-level skills
cd /projects/.openclaw/skills
git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git bilibili-summarizer
```

### Step 2: Install Dependencies

```bash
cd bilibili-summarizer
bash install.sh
```

This installs:
- yt-dlp (video metadata extractor)
- jq (JSON parser)
- curl (HTTP client)
- python3 (runtime)
- ffmpeg (optional, for audio transcription)

### Step 3: Verify Installation

```bash
bash test.sh
```

You should see:
```
✅ All tests passed!
```

### Step 4: Test with OpenClaw

Start your OpenClaw agent and send:
```
总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD
```

---

## Method 3: Docker / Container Environments

If running OpenClaw in a container:

```dockerfile
# Add to your Dockerfile
RUN cd /root/.openclaw/skills && \
    git clone https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git bilibili-summarizer && \
    cd bilibili-summarizer && \
    bash install.sh
```

Or in docker-compose:

```yaml
services:
  openclaw:
    image: your-openclaw-image
    volumes:
      - ./bilibili-summarizer:/root/.openclaw/skills/bilibili-summarizer:ro
```

---

## Method 4: Git Submodule (For Existing Repos)

If you manage your OpenClaw workspace in git:

```bash
cd your-openclaw-workspace
git submodule add https://github.com/YOUR_USERNAME/bilibili-summarizer-skill.git .openclaw/skills/bilibili-summarizer
git submodule update --init --recursive
cd .openclaw/skills/bilibili-summarizer
bash install.sh
```

To update later:
```bash
git submodule update --remote
```

---

## Method 5: Manual Download (No Git)

```bash
# Download as ZIP
curl -L https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/archive/refs/heads/main.zip -o bilibili-summarizer.zip

# Extract
unzip bilibili-summarizer.zip
mv bilibili-summarizer-skill-main ~/.openclaw/skills/bilibili-summarizer

# Install
cd ~/.openclaw/skills/bilibili-summarizer
bash install.sh
```

---

## 🔧 Platform-Specific Notes

### Linux (Debian/Ubuntu)
```bash
# Dependencies installed via apt-get automatically
sudo apt-get update
```

### Linux (RHEL/CentOS/TencentOS)
```bash
# Dependencies installed via yum/dnf automatically
sudo yum update
```

### macOS
```bash
# Install Homebrew if needed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install dependencies
brew install python3 jq curl ffmpeg
pip3 install yt-dlp
```

### Windows (WSL)
```bash
# Use WSL2 Ubuntu
# Then follow Linux (Debian/Ubuntu) instructions
```

---

## 🧪 Verification Checklist

After installation, verify:

- [ ] `yt-dlp --version` works
- [ ] `jq --version` works
- [ ] `bash test.sh` passes all tests
- [ ] Skill appears in OpenClaw agent (check SKILL.md loaded)
- [ ] Test with a real Bilibili URL

---

## 🔄 Updating

### Method 1: Git Pull (if cloned)
```bash
cd ~/.openclaw/skills/bilibili-summarizer
git pull origin main
bash install.sh  # Re-install dependencies if needed
```

### Method 2: Re-download (if manual)
```bash
cd ~/.openclaw/skills
rm -rf bilibili-summarizer
# Then follow installation steps again
```

---

## 🐛 Troubleshooting

### Issue: "yt-dlp: command not found"
```bash
# Install manually
pip3 install -U yt-dlp
# OR
python3 -m pip install -U yt-dlp
```

### Issue: "Permission denied"
```bash
# Make scripts executable
chmod +x scripts/*.sh
chmod +x install.sh test.sh
```

### Issue: "Bilibili returns 412 error"
- This is expected for some videos (anti-bot)
- The skill automatically falls back to description-only mode
- Try a different video or check if proxy is needed

### Issue: "No subtitles found"
- Many videos lack subtitles
- Skill automatically uses video description instead
- This is normal behavior

### Issue: "Memory file not created"
```bash
# Check workspace directory exists
mkdir -p ~/.openclaw/workspace/memory

# Verify write permissions
touch ~/.openclaw/workspace/memory/test.txt
```

---

## 📦 What Gets Installed

**Files**:
- `scripts/bilibili_summarizer.sh` - Main extraction script
- `scripts/save_summary.sh` - Memory writer
- `SKILL.md` - Technical documentation
- `README.md` - User guide
- `examples/EXAMPLES.md` - Usage examples

**Dependencies**:
- yt-dlp (~3 MB)
- jq (~1 MB)
- ffmpeg (optional, ~50 MB)

**Total size**: ~5-10 MB (excluding optional ffmpeg)

---

## 🎯 Usage After Installation

Just send a Bilibili URL to your OpenClaw agent:

```
# Full URL
总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD

# Short URL
https://b23.tv/abc123 学习一下

# Natural language
看看这个讲了什么: https://www.bilibili.com/video/BV...
```

The agent will:
1. Extract video metadata
2. Get subtitles (if available)
3. Generate AI summary
4. Save to memory files
5. Present formatted results

---

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/issues)
- **Documentation**: See [SKILL.md](SKILL.md)
- **Examples**: See [EXAMPLES.md](examples/EXAMPLES.md)

---

## ✅ Success Indicators

Installation successful if:

✅ All tests pass (`bash test.sh`)  
✅ Agent responds to Bilibili URLs  
✅ Summaries appear in memory files  
✅ No error messages during extraction  

---

**Ready to learn from Bilibili!** 🎬✨

Questions? Open an issue or check the [documentation](SKILL.md).

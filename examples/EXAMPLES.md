# Bilibili Summarizer - Examples

## Example 1: Technical Tutorial

**User Input**:
```
总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD
```

**Agent Workflow**:

1. **Extract metadata & transcript**:
```bash
./scripts/bilibili_summarizer.sh "https://www.bilibili.com/video/BV1xx411c7mD"
```

2. **AI reads the generated prompt** from `/tmp/bilibili_*/summary_prompt.txt`

3. **AI generates summary**:
```markdown
### 📌 核心主题
深入讲解 Python 装饰器的实现原理和应用场景

### 🎯 关键要点
- 装饰器本质是高阶函数,接受函数作为参数并返回新函数
- @语法糖 等价于 `func = decorator(func)`
- 闭包机制使装饰器能够访问外部作用域变量
- 常见应用: 日志、缓存、权限验证、性能监控
- 使用 functools.wraps 保留被装饰函数的元数据

### 💡 可操作建议
- 编写装饰器时始终使用 @functools.wraps 装饰内层函数
- 需要参数的装饰器要实现三层嵌套结构
- 使用类作为装饰器时实现 __call__ 方法

### 🏷️ 相关技术/概念
Python, 高阶函数, 闭包, functools, 元编程, AOP(面向切面编程)

### 🤔 个人评价
⭐⭐⭐⭐⭐ 非常系统的讲解,适合进阶学习。建议加入长期记忆。
```

4. **AI saves to memory**:
```bash
# Read metadata
METADATA_JSON="/tmp/bilibili_*/metadata.json"

# Save summary (auto-saves to daily memory)
echo "$SUMMARY" | ./scripts/save_summary.sh "$METADATA_JSON" /dev/stdin --agents
```

5. **User receives**:
```
✅ **已总结**: [Python装饰器深入讲解](https://www.bilibili.com/video/BV1xx411c7mD)

📊 **元数据**
- UP主: 编程教学频道 | 时长: 15:30 | 播放: 128,456

🎯 **核心内容**
深入讲解 Python 装饰器的实现原理...
(显示上述总结内容)

💾 **已保存到**:
- 日常记忆: `memory/2026-03-23.md`
- 长期知识库: `AGENTS.md` ✅

🏷️ **标签**: #bilibili #python #decorator #learning
```

---

## Example 2: Conference Talk (No Subtitles)

**User Input**:
```
https://b23.tv/abc123 总结一下
```

**Workflow**:

1. Expand short URL → `https://www.bilibili.com/video/BV1abc123`
2. Extract metadata (no subtitles available)
3. Use description + comments as context
4. Generate summary from available text
5. Mark as "基于描述总结,可能不完整"

**Output**:
```
⚠️ **注意**: 该视频无字幕,以下总结基于视频描述

✅ **已总结**: [2024 AI 大会主题演讲]

🎯 **核心内容**
(基于描述的总结)
- 讨论了 LLM 在企业级应用的挑战
- 提出三个关键问题: 成本、准确性、隐私
- ...

💡 **建议**: 如需完整内容,可以:
1. 等待UP主上传字幕
2. 使用语音转写工具 (需下载音频,耗时较长)

💾 **已保存到**: memory/2026-03-23.md
```

---

## Example 3: Batch Processing (Future Feature)

**User Input**:
```
总结这个收藏夹的所有视频: https://space.bilibili.com/xxx/favlist?fid=123
```

**Workflow** (not yet implemented):
1. Extract all video URLs from playlist
2. Process each video sequentially
3. Generate individual summaries
4. Create a master summary document
5. Identify common themes across videos

---

## Testing

To test the skill manually:

```bash
# Test with a known video
./scripts/bilibili_summarizer.sh "https://www.bilibili.com/video/BV1xx411c7mD"

# Check output files
ls -lh /tmp/bilibili_*/
cat /tmp/bilibili_*/summary_prompt.txt
cat /tmp/bilibili_*/metadata.json
```

Expected files:
- `/tmp/bilibili_*/video.info.json` - raw metadata
- `/tmp/bilibili_*/transcript.txt` - extracted text
- `/tmp/bilibili_*/summary_prompt.txt` - prompt for AI
- `/tmp/bilibili_*/metadata.json` - structured metadata for saving

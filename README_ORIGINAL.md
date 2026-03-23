# Bilibili Summarizer Skill

> 🎯 快速总结 Bilibili 视频并写入记忆,提升 AI 学习能力

## 功能特性

✅ 自动提取视频元数据 (标题、UP主、播放量等)  
✅ 获取字幕/描述文本  
✅ AI 智能总结核心内容  
✅ 自动保存到日常记忆和长期知识库  
✅ 支持短链接 (b23.tv) 自动展开  
✅ 错误处理和降级方案 (无字幕时使用描述)

## 快速开始

### 1. 安装依赖

```bash
./install.sh
```

### 2. 使用示例

只需提供 Bilibili 链接:

```
总结这个视频: https://www.bilibili.com/video/BV1xx411c7mD
```

或者简短形式:

```
https://b23.tv/abc123 学习一下
```

## 工作流程

```
用户提供URL → 提取元数据 → 获取字幕 → AI总结 → 保存到记忆
```

详细流程见 [SKILL.md](./SKILL.md)

## 文件结构

```
bilibili-summarizer/
├── SKILL.md              # 完整技能文档
├── README.md             # 本文件
├── install.sh            # 依赖安装脚本
├── scripts/
│   ├── bilibili_summarizer.sh   # 主提取脚本
│   └── save_summary.sh           # 保存脚本
└── examples/
    └── EXAMPLES.md       # 使用示例
```

## 依赖项

- **yt-dlp**: 视频元数据和字幕提取
- **jq**: JSON 解析
- **curl**: HTTP 请求
- **ffmpeg** (可选): 音频转写

## 触发条件

该 skill 会在以下情况下激活:

- 消息中包含 Bilibili URL (`bilibili.com/video/*`, `b23.tv/*`)
- 用户说 "总结这个B站视频", "学习这个视频"
- 用户明确要求提取 Bilibili 内容

## 记忆策略

### 日常记忆 (`memory/YYYY-MM-DD.md`)
所有视频总结都会记录到当天的日常记忆中

### 长期记忆 (`AGENTS.md`)
只有包含重要技术知识的内容才会加入 AGENTS.md,AI 会判断并询问用户

### 用户偏好 (`MEMORY.md`)
观看模式和偏好会被记录,如:
- "喜欢看技术教程视频"
- "通常在晚上学习"

## 输出示例

```
✅ **已总结**: [Python装饰器深入讲解](https://www.bilibili.com/video/BV1xx411c7mD)

📊 **元数据**
- UP主: 编程教学频道 | 时长: 15:30 | 播放: 128,456

🎯 **核心内容**
- 装饰器本质是高阶函数
- @语法糖的实现原理
- 常见应用场景: 日志、缓存、权限验证
...

💾 **已保存到**:
- 日常记忆: memory/2026-03-23.md
- 长期知识库: AGENTS.md ✅
```

## 故障排除

### 问题: 提取失败 "ERROR: Unable to download"

**原因**: 视频可能有地区限制或需要登录

**解决**: 
- 使用代理: `export HTTP_PROXY=http://proxy:port`
- 或使用描述模式 (降级方案自动触发)

### 问题: 无字幕可用

**原因**: UP主未上传字幕

**解决**: 
- Skill 会自动使用视频描述作为总结依据
- 可选: 使用音频转写 (Whisper,需手动配置)

## 高级功能 (计划中)

- [ ] 批量处理收藏夹
- [ ] 音频自动转写 (Whisper 集成)
- [ ] 标签自动分类
- [ ] 相关视频推荐
- [ ] 定期复习提醒

## 许可

MIT License

---

**Created by**: 33 (🐼)  
**Version**: 1.0  
**Last Updated**: 2026-03-23

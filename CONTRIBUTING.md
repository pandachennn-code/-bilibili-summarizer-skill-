# Contributing to Bilibili Summarizer Skill

Thank you for considering contributing! 🎉

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/issues)
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - Your environment (OS, OpenClaw version, yt-dlp version)
   - Relevant logs or error messages

### Suggesting Features

1. Open an issue with the `enhancement` label
2. Describe the feature and why it would be useful
3. Provide examples if possible

### Pull Requests

1. Fork the repo
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Make your changes
4. Test thoroughly: `bash test.sh`
5. Update documentation if needed
6. Commit with clear messages: `git commit -m "Add: feature description"`
7. Push: `git push origin feature/my-feature`
8. Open a Pull Request with:
   - Description of changes
   - Related issue numbers
   - Screenshots/examples if applicable

## Development Guidelines

### Code Style

- **Bash scripts**: Follow [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- **Documentation**: Use clear, concise Markdown
- **Comments**: Explain *why*, not *what*

### Testing

- Run `bash test.sh` before committing
- Add tests for new features
- Ensure all existing tests pass

### Documentation

- Update SKILL.md for technical changes
- Update README.md for user-facing changes
- Add examples to EXAMPLES.md when relevant

## Project Structure

```
bilibili-summarizer/
├── SKILL.md              # Technical reference (for AI agents)
├── README.md             # User guide (keep this simple)
├── scripts/              # Executable scripts
│   ├── bilibili_summarizer.sh
│   └── save_summary.sh
├── examples/             # Usage examples
└── test.sh              # Test suite
```

## Commit Message Format

```
Type: Short description

Longer explanation if needed.

Fixes #issue-number
```

**Types**: Add, Fix, Update, Refactor, Docs, Test

**Examples**:
- `Add: Whisper audio transcription support`
- `Fix: Handle empty subtitle files gracefully`
- `Update: Improve anti-bot header detection`
- `Docs: Clarify installation steps for macOS`

## Community

- Be respectful and constructive
- Help others in discussions
- Share your use cases and examples

## Questions?

Open a [Discussion](https://github.com/YOUR_USERNAME/bilibili-summarizer-skill/discussions) or reach out via Issues.

---

**Thank you for making this skill better!** 🙏

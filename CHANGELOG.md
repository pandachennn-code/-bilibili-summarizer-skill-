# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2026-03-23

### Added
- **Automatic Fallback System**: 3-tier extraction strategy
  - Primary: yt-dlp (fast, full metadata + subtitles)
  - Secondary: EdgeBrowser skill (bypasses anti-bot via web scraping)
  - Tertiary: Minimal metadata (guaranteed fallback)
- EdgeBrowser skill integration for robust anti-bot handling
- Detailed debug logging for each extraction method
- Markdown parsing from EdgeBrowser responses

### Changed
- Improved error handling with graceful degradation
- Enhanced logging with color-coded status messages
- Better metadata extraction from web pages

### Fixed
- **Critical**: 412 errors from Bilibili anti-bot now handled gracefully
- Extraction no longer fails completely when yt-dlp is blocked
- Missing metadata fields now have sensible defaults

### Technical Details
- Auto-detects EdgeBrowser skill at runtime
- Parses HTML/Markdown to extract: title, uploader, view count
- Falls back through methods automatically without user intervention

## [1.0.0] - 2026-03-23

### Added
- Initial release
- yt-dlp based video metadata extraction
- Subtitle extraction (Chinese priority)
- AI summary generation
- Memory system integration
- Multi-platform installation support
- Comprehensive documentation

---

**Repository**: https://github.com/pandachennn-code/-bilibili-summarizer-skill-
**License**: MIT

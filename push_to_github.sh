#!/bin/bash
# GitHub Push Script for pandachennn-code
# Generated on 2026-03-23

set -e

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🚀 Pushing Bilibili Summarizer to GitHub"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

cd /projects/.openclaw/skills/bilibili-summarizer

# Remove any existing remote
git remote remove origin 2>/dev/null || true

# Add your GitHub repo as remote
echo "📡 Adding remote repository..."
git remote add origin https://github.com/pandachennn-code/bilibili-summarizer-skill.git

# Rename branch to main (GitHub standard)
echo "🔀 Renaming branch to main..."
git branch -M main

# Push to GitHub
echo "⬆️  Pushing to GitHub..."
echo ""
echo "Note: You may be asked for your GitHub username and password/token"
echo ""

git push -u origin main

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Successfully pushed to GitHub!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🌐 Your repository:"
echo "   https://github.com/pandachennn-code/bilibili-summarizer-skill"
echo ""
echo "📋 Next steps:"
echo "   1. Visit your repo to verify files"
echo "   2. Create a release (v1.0.0)"
echo "   3. Share with the community!"
echo ""

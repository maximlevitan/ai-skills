[🏠 Home](../README.md) &nbsp;|&nbsp; [📋 Features](features.md) &nbsp;|&nbsp; [📐 Concepts](concepts.md) &nbsp;|&nbsp; [🚀 Publishing](publishing.md)

---

# Publishing & Sharing Skills for Claude Code & Gemini CLI

This guide explains how you can publish, distribute, and share your portmanteau skills repository for general public use in **Claude Code** and **Gemini CLI**.

## 🌐 1. Public GitHub Repository Distribution (Recommended)
The cleanest and most robust way to share skills publicly is hosting them in a public GitHub repository (e.g., `maximlevitan/ai-skills`).

### How Users Install From Your Public Repo:
Users can clone your repository and run the cross-platform installer script:

**Linux / macOS:**
```bash
git clone https://github.com/maximlevitan/ai-skills.git ~/ai-skills
cd ~/ai-skills
chmod +x install.sh
./install.sh
```

**Windows (PowerShell):**
```powershell
git clone https://github.com/maximlevitan/ai-skills.git ~\ai-skills
cd ~\ai-skills
.\install.ps1
```

The installer interactively prompts users to target either **Claude Code** (`~/.claude/skills`) or **Gemini CLI** (`~/.gemini/skills`).

## 📦 2. Project-Level Embedding (Team Sharing)
If you want your entire engineering team to automatically share and use these skills within a specific codebase repository:
1. Copy the skill folders into the project's `.claude/skills/` or `.gemini/skills/` directory.
2. Commit the skills into your project repository git history.
3. Every developer working on the project will instantly have access to `/invequest`, `/revjudge`, etc., as soon as they clone the project.

## 🚀 3. Future Distribution Channels
- **Community Plugin Registries**: As AI CLI ecosystems evolve, repositories structured with `SKILL.md` files in subdirectories are easily packable as plugins or npm modules.
- **Dotfile Managers**: Users can include your repository in their dotfile managers (like Chezmoi or GNU Stow) to automatically symlink skills into their user home directories.

---

<div align="left">
  <a href="concepts.md">← Core Concepts & Architecture (Previous)</a>
</div>
<div align="right">
  <a href="../README.md">Home (Top) ↑</a>
</div>

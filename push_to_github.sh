#!/bin/bash

# GitHub 推送脚本 - openclaw-claude-code skill

REPO_NAME="openclaw-claude-code"
DESCRIPTION="Claude Code CLI skill for OpenClaw - Comprehensive guide for AI-powered coding assistance in terminal, IDE, and CI/CD workflows"
USERNAME="turkeymz"

SKILL_DIR="$HOME/.openclaw/workspace/skills/claude-code"

cd "$SKILL_DIR"

# 检查是否已初始化git
if [ ! -d .git ]; then
    echo "Git仓库未初始化，正在初始化..."
    git init
    git add .
    git commit -m "Initial commit: Claude Code skill"
fi

# 确保main分支
git branch -M main

echo "================================"
echo "GitHub 推送脚本"
echo "================================"
echo ""
echo "仓库名称: $REPO_NAME"
echo "用户名: $USERNAME"
echo ""

# 提示用户手动创建仓库
echo "请在GitHub上创建仓库："
echo "  https://github.com/new"
echo ""
echo "仓库配置："
echo "  仓库名: $REPO_NAME"
echo "  描述: $DESCRIPTION"
echo "  可见性: Public"
echo ""
echo "创建完成后，运行以下命令推送："
echo ""
echo "  git remote add origin https://github.com/$USERNAME/$REPO_NAME.git"
echo "  git push -u origin main"
echo ""
echo "================================"

# 尝试添加远程仓库（如果已存在会跳过错误）
git remote add origin https://github.com/$USERNAME/$REPO_NAME.git 2>/dev/null || true

# 询问是否立即推送
read -p "GitHub仓库创建完成后，是否立即推送？(y/n): " -n 1 -r

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "正在推送到GitHub..."
    git push -u origin main
    echo "✅ 推送完成！"
    echo ""
    echo "仓库地址: https://github.com/$USERNAME/$REPO_NAME"
fi

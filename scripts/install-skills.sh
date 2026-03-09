#!/bin/bash
# OpenClaw 全局技能批量安装脚本
# 用法: bash install-skills.sh
#
# 注意：
# 1. 需要先安装 OpenClaw: npm install -g openclaw
# 2. 技能安装到 ~/.openclaw/skills/（全局目录），所有 agent 共享
# 3. clawhub install 默认安装到当前目录的 skills/，需要 cd 到正确位置
# 4. 安装后需要重启 gateway: openclaw daemon restart

set -e

echo "=== OpenClaw 技能批量安装 ==="
echo ""

# 确保在全局技能目录的父目录
cd ~/.openclaw
echo "工作目录: $(pwd)"
echo ""

# ============================================================
# 基础工具类
# ============================================================
echo "--- 基础工具类 ---"
BASIC_SKILLS=(
  web-search-pro
  cctv-news-fetcher
  news-summary
)
for skill in "${BASIC_SKILLS[@]}"; do
  echo "安装: $skill"
  clawhub install "$skill" 2>/dev/null || echo "  ⚠️ $skill 安装失败，跳过"
done

# ============================================================
# 情感/心理类（绵绵专用）
# ============================================================
echo ""
echo "--- 情感/心理类 ---"
EMOTION_SKILLS=(
  psychology
  emotion-state
  love
  mood-diary
  companion
  empathy
  self-love-confidence
)
for skill in "${EMOTION_SKILLS[@]}"; do
  echo "安装: $skill"
  clawhub install "$skill" 2>/dev/null || echo "  ⚠️ $skill 安装失败，跳过"
done

# ============================================================
# 其他推荐技能
# ============================================================
echo ""
echo "--- 其他推荐技能 ---"
OTHER_SKILLS=(
  ai-news-zh
  deep-research
  memory-enhanced
  smart-summarizer
)
for skill in "${OTHER_SKILLS[@]}"; do
  echo "安装: $skill"
  clawhub install "$skill" 2>/dev/null || echo "  ⚠️ $skill 安装失败，跳过"
done

echo ""
echo "=== 安装完成 ==="
echo ""

# 验证
SKILL_COUNT=$(ls -d ~/.openclaw/skills/*/ 2>/dev/null | wc -l | tr -d ' ')
echo "已安装技能总数: $SKILL_COUNT"
echo ""
echo "下一步: 运行 'openclaw daemon restart' 重启网关使技能生效"

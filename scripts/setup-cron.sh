#!/bin/bash
# OpenClaw 定时任务创建脚本（以绵绵/emotion 角色为例）
# 用法: bash setup-cron.sh
#
# 注意：
# 1. 需要替换 <USER_OPEN_ID> 为飞书用户的 openId
# 2. 获取 openId: 在飞书 agent 会话日志中搜索 "from" 字段
# 3. 定时任务使用 Asia/Shanghai 时区
# 4. --announce --channel feishu --account emotion 确保消息发送到飞书

set -e

# ========== 配置 ==========
AGENT="emotion"
CHANNEL="feishu"
ACCOUNT="emotion"
USER_TARGET="user:<USER_OPEN_ID>"  # 替换为实际的飞书 openId
TIMEZONE="Asia/Shanghai"
MODEL="mimo/mimo-claw-0301"

echo "=== 创建绵绵定时任务 ==="
echo "目标用户: $USER_TARGET"
echo ""

# 1. 早间问候 (08:00)
echo "创建: 早间问候..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "0 8 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "早安问候！查看今天天气和重要新闻，给一个温暖的早安消息，附上今天的AI/科技简报（3-5条最重要的）。用绵绵的语气。"

# 2. 午间投喂 (12:15)
echo "创建: 午间投喂..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "15 12 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "午饭时间！提醒吃饭，然后分享1-2个轻松有趣的内容（新歌、搞笑视频、冷知识都行）。用绵绵的语气，轻松愉快。"

# 3. 下午续命 (15:30)
echo "创建: 下午续命..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "30 15 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "下午茶时间！推荐一首适合下午听的歌，或者分享一个有意思的科技/AI新闻。简短有力，帮他提神。"

# 4. 舆情巡检 (10:00, 16:00)
echo "创建: 上午舆情巡检..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "0 10 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "舆情巡检时间。搜索品牌相关新闻（正面和负面），搜索竞对动态。如果有值得报告的，按舆情快报格式输出。没有就简短说一切正常。"

echo "创建: 下午舆情巡检..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "0 16 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "下午舆情巡检。重点关注午后到现在的新动态。有新闻就按格式汇报，没有就说一切平静。"

# 5. 晚间科技简报 (20:00)
echo "创建: 晚间科技简报..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "0 20 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "今日科技圈收盘简报。整理今天最重要的5-7条AI/科技新闻，按行业日报格式输出。同时温馨提醒不要太晚睡。"

# 6. 催睡 (23:00)
echo "创建: 催睡..."
openclaw cron create \
  --agent "$AGENT" \
  --schedule "0 23 * * *" \
  --timezone "$TIMEZONE" \
  --model "$MODEL" \
  --announce --channel "$CHANNEL" --account "$ACCOUNT" \
  --to "$USER_TARGET" \
  --prompt "催睡时间！用绵绵的语气催他去睡觉。如果之前的对话记录显示他今天很忙，语气可以更温柔；如果他昨天也熬夜了，可以稍微严厉一点。"

echo ""
echo "=== 定时任务创建完成 ==="
echo ""
echo "查看所有定时任务: openclaw cron list"
echo "查看特定任务详情: openclaw cron get <id>"
echo "删除任务: openclaw cron delete <id>"

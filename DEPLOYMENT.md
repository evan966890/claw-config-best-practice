# 完整部署步骤

> 从零在新机器上搭建 OpenClaw 四角色助理系统。

## 前置要求

- macOS 或 Linux
- Node.js ≥ 22 (推荐 nvm 管理)
- 代理服务（用于访问海外 API，可选）
- 飞书开放平台账号 + 4 个应用

## Step 1: 安装 OpenClaw

```bash
npm install -g openclaw
openclaw onboard
```

## Step 2: 配置代理（可选）

如果需要代理访问海外服务，在 `~/.zshrc` 中添加：

```bash
export HTTPS_PROXY=http://127.0.0.1:10808
export HTTP_PROXY=http://127.0.0.1:10808
# 国内 API 直连，不走代理
export NO_PROXY=localhost,127.0.0.1,open.feishu.cn,.feishu.cn,api.xiaomimimo.com,dashscope.aliyuncs.com
```

## Step 3: 主配置文件

```bash
# 复制模板
cp config/openclaw.json.template ~/.openclaw/openclaw.json
```

编辑 `~/.openclaw/openclaw.json`，替换所有 `<PLACEHOLDER>`：
- `<MIMO_API_KEY>` — MiMo API 密钥
- `<QWEN_API_KEY>` — 通义千问 API 密钥
- `<FEISHU_*_APP_ID>` / `<FEISHU_*_APP_SECRET>` — 4 个飞书应用的凭据
- `<GATEWAY_AUTH_TOKEN>` — 自定义 token（`openssl rand -hex 24` 生成）
- `<HOME>` — 替换为实际 home 目录路径

### 关键配置说明

| 配置项 | 说明 | 必须 |
|--------|------|------|
| `tools.profile: "full"` | 非 Claude 模型必须设为 full，否则工具调用会用 XML 格式 | ✅ |
| `compaction.mode: "safeguard"` | 上下文压缩模式，safeguard 最稳定 | 推荐 |
| `contextTokens: 1048576` | 上下文窗口大小 | 按模型调整 |
| `messages.queue.mode: "collect"` | 消息收集模式，合并碎片消息 | 推荐 |

## Step 4: 创建 Workspace

```bash
# 创建 4 个 workspace 目录
mkdir -p ~/.openclaw/workspace
mkdir -p ~/.openclaw/workspace-life
mkdir -p ~/.openclaw/workspace-work
mkdir -p ~/.openclaw/workspace-emotion

# 复制角色文件
cp roles/main/*.md ~/.openclaw/workspace/
cp roles/life/*.md ~/.openclaw/workspace-life/
cp roles/work/*.md ~/.openclaw/workspace-work/
cp roles/emotion/*.md ~/.openclaw/workspace-emotion/

# 复制绵绵自定义技能
cp -r roles/emotion/skills/* ~/.openclaw/workspace-emotion/skills/

# 创建 memory 目录
for ws in workspace workspace-life workspace-work workspace-emotion; do
  mkdir -p ~/.openclaw/$ws/memory
done

# 重命名模板文件
mv ~/.openclaw/workspace/USER.md.template ~/.openclaw/workspace/USER.md
mv ~/.openclaw/workspace-emotion/USER.md.template ~/.openclaw/workspace-emotion/USER.md
# 编辑 USER.md 填入用户信息
```

## Step 5: 安装技能

```bash
bash scripts/install-skills.sh
```

验证：
```bash
ls ~/.openclaw/skills/ | wc -l
# 应该有 10+ 个技能目录
```

## Step 6: 启动 Gateway

```bash
openclaw daemon restart
```

检查状态：
```bash
# 查看日志
tail -50 ~/.openclaw/logs/gateway.log

# 确认无报错
grep -i "error\|fail" ~/.openclaw/logs/gateway.log | tail -10
```

## Step 7: 配置飞书应用

每个飞书应用需要：

1. **创建应用**：[飞书开放平台](https://open.feishu.cn) → 创建企业自建应用
2. **添加机器人能力**：应用功能 → 机器人
3. **配置权限**：
   - `im:message` (收发消息)
   - `im:message.group_at_msg` (群聊消息)
   - `im:resource` (文件上传下载)
4. **开启长连接**：事件与回调 → 长连接
5. **发布应用**：版本管理 → 创建版本 → 发布

## Step 8: 创建定时任务

```bash
# 编辑 setup-cron.sh，替换 <USER_OPEN_ID>
vim scripts/setup-cron.sh

# 运行
bash scripts/setup-cron.sh
```

验证：
```bash
openclaw cron list
```

## Step 9: 验证

### 基本连通性
- [ ] 在飞书给每个 bot 发消息，确认收到回复
- [ ] 回复内容符合角色设定（总管直接、生活管家贴心、工作参谋专业、绵绵甜系）

### 功能验证
- [ ] 工具调用正常（让 bot 搜索一个新闻）
- [ ] 记忆文件正常创建（检查 `~/.openclaw/workspace*/memory/`）
- [ ] 定时任务按时触发（等一个 cron 周期后检查）

### 常见问题
- 消息重复 → 见 `troubleshooting/feishu-setup.md`
- 工具调用异常 → 见 `troubleshooting/mimo-tool-calls.md`
- 升级后崩溃 → 见 `troubleshooting/upgrade-notes.md`

## 目录结构总览

```
~/.openclaw/
├── openclaw.json              # 主配置
├── skills/                    # 全局技能（所有 agent 共享）
├── workspace/                 # 🦀 总管 Claw
│   ├── SOUL.md
│   ├── IDENTITY.md
│   ├── USER.md
│   ├── HEARTBEAT.md
│   ├── AGENTS.md
│   ├── TOOLS.md
│   ├── MEMORY.md
│   └── memory/
├── workspace-life/            # 🏠 生活管家
│   └── (同上)
├── workspace-work/            # 💼 工作参谋
│   └── (同上)
├── workspace-emotion/         # 🍡 绵绵
│   ├── (同上)
│   └── skills/                # 绵绵专属技能
│       ├── ai-it-radar/
│       ├── care-companion/
│       ├── fun-feed/
│       ├── music-scout/
│       └── xiaomi-sentinel/
├── extensions/                # 插件（通常不需要手动管理）
├── sessions/                  # 会话数据
└── logs/                      # 日志
```

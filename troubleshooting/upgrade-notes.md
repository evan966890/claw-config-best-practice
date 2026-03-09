# 版本升级注意事项

## 通用升级步骤

```bash
# 1. 备份配置
cp ~/.openclaw/openclaw.json ~/.openclaw/openclaw.json.bak

# 2. 升级
npm update -g openclaw

# 3. 检查版本
openclaw --version

# 4. 重启
openclaw daemon restart

# 5. 检查日志
tail -50 ~/.openclaw/logs/gateway.log
```

## 2026.3.2 → 2026.3.7 升级记录

### 破坏性变更：飞书 SDK 依赖丢失

**现象**：升级后所有机器人无法启动，日志报错：
```
Cannot find module '@larksuiteoapi/node-sdk'
```

**原因**：3.7 版本的插件 SDK 迁移到 scoped subpath imports，导致 `@larksuiteoapi/node-sdk` 不再被自动安装。

**修复**：
```bash
# 找到 openclaw 安装目录
OPENCLAW_DIR=$(dirname $(which openclaw))/../lib/node_modules/openclaw

# 手动安装缺失的依赖
cd "$OPENCLAW_DIR"
npm install @larksuiteoapi/node-sdk

# 重启
openclaw daemon restart
```

### 插件重复问题

**现象**：升级后消息重复发送（2-3次）。

**原因**：旧版本可能在 `~/.openclaw/extensions/feishu/` 安装了用户级飞书插件，新版本内置了飞书插件，导致两个插件同时加载。

**修复**：
```bash
mv ~/.openclaw/extensions/feishu ~/.openclaw/extensions/feishu.bak
openclaw daemon restart
```

### Cron 任务 delivery 配置

**现象**：定时任务执行成功但消息未送达。

**原因**：3.7 要求 cron 任务显式配置 delivery 信息。

**修复**：编辑每个 cron 任务，添加 delivery 配置：
```bash
openclaw cron edit <id> \
  --announce \
  --channel feishu \
  --account emotion \
  --to "user:<openId>"
```

## 升级前检查清单

- [ ] 备份 `openclaw.json`
- [ ] 记录当前 cron 任务列表 (`openclaw cron list`)
- [ ] 记录当前技能列表 (`ls ~/.openclaw/skills/`)
- [ ] 确认 Node.js 版本 ≥ 22

## 升级后检查清单

- [ ] `openclaw --version` 显示新版本
- [ ] Gateway 日志无报错
- [ ] 所有 4 个 agent 可以收发消息
- [ ] Cron 任务状态正常 (`openclaw cron list`)
- [ ] 技能目录完整 (`ls ~/.openclaw/skills/ | wc -l`)
- [ ] 没有重复的 extensions (`ls ~/.openclaw/extensions/`)

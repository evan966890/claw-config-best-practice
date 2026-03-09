# 飞书配置常见问题

## 前置条件

1. 在[飞书开放平台](https://open.feishu.cn)创建应用
2. 每个 agent 对应一个飞书应用（4个角色 = 4个应用）
3. 开启 WebSocket 长连接模式（不需要公网域名）

## 应用权限

每个飞书应用需要开启以下权限：
- `im:message` — 发送和接收消息
- `im:message.group_at_msg` — 群聊 @ 消息
- `im:resource` — 上传/下载文件和图片
- `contact:user.id:readonly` — 读取用户 ID

## openclaw.json 飞书配置

```json
{
  "channels": {
    "feishu": {
      "enabled": true,
      "connectionMode": "websocket",
      "domain": "feishu",
      "replyToMode": "first",
      "defaultAccount": "main",
      "accounts": {
        "main": {
          "appId": "<APP_ID>",
          "appSecret": "<APP_SECRET>",
          "name": "总管"
        }
      }
    }
  }
}
```

## 常见问题

### 1. 消息发了3次

**原因**：同时存在内置飞书插件和用户安装的飞书插件。

**检查**：
```bash
ls ~/.openclaw/extensions/feishu/
```

如果这个目录存在，说明有重复插件。

**修复**：
```bash
mv ~/.openclaw/extensions/feishu ~/.openclaw/extensions/feishu.bak
openclaw daemon restart
```

### 2. 收不到消息

**检查清单**：
1. 飞书应用是否已发布（不是草稿状态）
2. WebSocket 连接模式是否开启
3. 事件订阅是否配置了 `im.message.receive_v1`
4. gateway 日志是否有连接错误

```bash
grep -i "feishu\|lark" ~/.openclaw/logs/gateway.log | tail -20
```

### 3. 定时消息发送失败

**原因**：cron 任务缺少 delivery 配置。

**必需参数**：
```bash
openclaw cron create \
  --agent emotion \
  --announce \
  --channel feishu \
  --account emotion \
  --to "user:<openId>" \
  --schedule "0 8 * * *" \
  --prompt "..."
```

**获取 openId**：
```bash
# 在 agent 会话日志中搜索
grep -r "openId\|open_id" ~/.openclaw/sessions/ | head -5
```

### 4. 国内 API 走代理导致超时

**解决**：在 `NO_PROXY` 中添加国内 API 域名：

```json
{
  "env": {
    "NO_PROXY": "localhost,127.0.0.1,open.feishu.cn,.feishu.cn,api.xiaomimimo.com,dashscope.aliyuncs.com"
  }
}
```

### 5. 飞书不支持 Markdown 表格

飞书消息不渲染标准 Markdown 表格。在 AGENTS.md 中加入：

```markdown
## Feishu 平台注意
- 飞书不支持标准 Markdown tables — 用 bullet list 代替
- 长消息分段发，单条不超过 4000 字符
- 回复锚定到触发消息的第一条 (replyToMode: first)
```

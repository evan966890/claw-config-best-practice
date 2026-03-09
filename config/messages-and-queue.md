# 消息防抖和队列策略

## 问题背景

用户经常连续发多条消息（碎片化输入），如果每条都触发一次 LLM 调用，会导致：
- 多次重复回复
- token 浪费
- 上下文碎片化

## 推荐配置

```json
{
  "messages": {
    "queue": {
      "mode": "collect",
      "debounceMs": 2000,
      "cap": 20,
      "drop": "old"
    },
    "inbound": {
      "debounceMs": 3000,
      "byChannel": {
        "feishu": 3000
      }
    },
    "ackReactionScope": "group-mentions"
  }
}
```

## 参数说明

| 参数 | 说明 | 推荐值 |
|------|------|--------|
| `queue.mode` | `collect` = 收集多条消息合并处理 | `collect` |
| `queue.debounceMs` | 收到消息后等待多久再处理（等待更多消息） | 2000-3000 |
| `queue.cap` | 队列最大消息数 | 20 |
| `queue.drop` | 队列满时丢弃策略 | `old` |
| `inbound.debounceMs` | 入站消息全局防抖 | 3000 |
| `inbound.byChannel.feishu` | 飞书频道专属防抖 | 3000 |
| `ackReactionScope` | 已读回执范围 | `group-mentions` |

## 调优建议

- **用户习惯碎片发消息**：`debounceMs` 调到 3000-5000
- **用户倾向一次发完**：`debounceMs` 可降到 1000-2000
- **群聊多人说话**：`ackReactionScope: "group-mentions"` 只回复 @ 自己的

## 常见问题

### 消息重复发送
检查是否存在重复的 channel 插件。`~/.openclaw/extensions/` 下不应该有和内置插件同名的目录（如 `feishu/`）。

### 消息丢失
`cap: 20` 在绝大多数场景够用。如果确实有超过 20 条消息积压，考虑是否 LLM 响应太慢。

### 回复太慢
`debounceMs` 是"等待时间"，不是"延迟时间"。如果用户只发一条消息，最多等 debounceMs 毫秒就会开始处理。

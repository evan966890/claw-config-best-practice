# MiMo/非Claude模型工具调用修复

## 问题现象

使用 MiMo、Qwen、Kimi 等 OpenAI 兼容模型时，agent 输出 XML 格式的工具调用而非原生 `tool_calls`：

```xml
<tool_call>
{"name": "web_search", "arguments": {"query": "..."}}
</tool_call>
```

而不是正常的 function calling。

## 根因

`openclaw.json` 中的 `tools.profile` 默认值为 `"messaging"`，该模式下 encoding tools 不会放入原生 API 的 tools 参数，导致模型无法使用 native tool calling。

## 解决方案

在 `openclaw.json` 中设置：

```json
{
  "tools": {
    "profile": "full"
  }
}
```

## 完整 MiMo Provider 配置

```json
{
  "models": {
    "providers": {
      "mimo": {
        "baseUrl": "https://api.xiaomimimo.com/v1",
        "apiKey": "<YOUR_API_KEY>",
        "api": "openai-completions",
        "models": [
          {
            "id": "mimo-claw-0301",
            "name": "MiMo Claw 0301",
            "reasoning": true,
            "input": ["text"],
            "cost": { "input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0 },
            "contextWindow": 128000,
            "maxTokens": 16384
          }
        ]
      }
    }
  }
}
```

## 诊断方法

1. **检查 gateway 日志**：
   ```bash
   tail -f ~/.openclaw/logs/gateway.log
   ```
   看发送给模型的请求中是否包含 `tools` 字段。

2. **检查模型回复**：
   如果回复中出现 `<tool_call>` XML 标签，说明模型没有使用 native function calling。

3. **检查 context window**：
   如果设置了 `contextWindow` 但仍然截断，确认 `maxTokens` 不超过模型支持的上限。

## 适用模型

此配置适用于所有 OpenAI 兼容的非 Claude 模型：
- MiMo（小米）
- Qwen（通义千问）
- Kimi / Moonshot
- GLM（智谱）
- DeepSeek
- 其他使用 `openai-completions` API 的模型

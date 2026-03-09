# OpenClaw Multi-Agent Configuration Best Practices

> 在另一台机器上从零复刻完整的 OpenClaw 四角色助理系统。

基于 OpenClaw 2026.3.x 实战总结，覆盖四个角色的完整 workspace 文件、技能安装、定时任务、配置模板和踩坑记录。

## 目录结构

```
.
├── README.md                        # 你在这里
├── config/                          # 核心配置模板（不含密钥）
│   ├── openclaw.json.template       # 主配置模板
│   ├── auth-profiles.json.template  # 认证配置模板
│   └── messages-and-queue.md        # 消息防抖和队列策略
├── roles/                           # 四个角色的完整 workspace 文件
│   ├── main/                        # 🦀 总管 Claw — 全能管家
│   ├── life/                        # 🏠 生活管家 — 天气/日程/吃喝
│   ├── work/                        # 💼 工作参谋 — 数据分析/会议纪要
│   └── emotion/                     # 🍡 绵绵 — 情感陪伴/舆情监控/音乐
│       └── skills/                  # 绵绵专属自定义技能（5个）
├── scripts/                         # 部署脚本
│   ├── install-skills.sh            # 全局技能批量安装
│   └── setup-cron.sh               # 定时任务创建脚本
├── troubleshooting/                 # 踩坑记录
│   ├── mimo-tool-calls.md           # MiMo/非Claude模型工具调用修复
│   ├── feishu-setup.md              # 飞书配置常见问题
│   └── upgrade-notes.md            # 版本升级注意事项
└── DEPLOYMENT.md                    # 完整部署步骤
```

## 角色定位

| 角色 | Agent ID | Emoji | 一句话 |
|------|----------|-------|--------|
| 总管 | main | 🦀 | 锋利但可靠，横着走也能到达目的地 |
| 生活管家 | life | 🏠 | 住在手机里的老朋友，管天气管吃喝，工作不掺和 |
| 工作参谋 | work | 💼 | 数据说话结论先行，粉饰太平是最大的失职 |
| 绵绵 | emotion | 🍡 | 你的私人情报官、音乐品鉴师、凌晨催你睡觉的那个人 |

## 快速开始

1. 安装 OpenClaw: `npm install -g openclaw && openclaw onboard`
2. 复制 `config/openclaw.json.template` → `~/.openclaw/openclaw.json`，替换占位符
3. 复制 `roles/` 下各角色文件到对应 workspace 目录
4. 运行 `scripts/install-skills.sh` 安装技能
5. 运行 `scripts/setup-cron.sh` 创建定时任务
6. `openclaw daemon restart`

详细步骤见 [DEPLOYMENT.md](DEPLOYMENT.md)。

## Workspace 文件写作规范

| 文件 | 职责 | 篇幅要求 |
|------|------|---------|
| SOUL.md | 性格、语气、边界 | ≤60 行 / 400 词 |
| IDENTITY.md | 名字、emoji、定位 | ≤10 行 |
| AGENTS.md | 操作规则、记忆、安全 | 无限制，但要结构化 |
| USER.md | 用户画像 | 初始精简，逐步丰富 |
| HEARTBEAT.md | 周期性检查清单 | 越短越好，省 token |
| TOOLS.md | 本机环境信息 | 按需 |
| MEMORY.md | 长期记忆（私密） | ≤200 行 |

**核心原则**：SOUL.md 只写性格不写流程，AGENTS.md 只写流程不写性格。

## License

MIT

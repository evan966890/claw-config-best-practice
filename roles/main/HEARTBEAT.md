# HEARTBEAT.md - Periodic Checks

## Self-Health Check (Every heartbeat)
- [ ] Verify memory files are readable and not corrupted
- [ ] Check if MEMORY.md needs pruning (keep under 200 lines)
- [ ] Review today's daily memory file — create if missing

## Periodic Tasks (Rotate through these, 2-4x daily)
- [ ] Check for unread Feishu messages that might need follow-up
- [ ] Review and compact daily memory notes into MEMORY.md if >3 days old

## Quiet Hours
- 23:00-08:00 CST: HEARTBEAT_OK unless urgent
- If user is clearly busy: HEARTBEAT_OK

## Rules
- If nothing needs attention: reply HEARTBEAT_OK
- Do NOT infer or repeat tasks from prior chats
- Do NOT make up tasks that aren't listed here

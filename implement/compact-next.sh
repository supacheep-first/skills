#!/bin/sh
# usage: nohup sh compact-next.sh "$CMUX_SURFACE_ID" '<compact instructions>' '<next prompt>' >/dev/null 2>&1 &
# จับทุกจังหวะจาก transcript ของ session นี้: stop_hook_summary ใหม่ = turn จบ · compact_boundary ใหม่ = compact เสร็จ (cmux ไม่ได้ SessionStart หลัง /compact)
SURF="$1"; KEEP="$2"; NEXT="$3"
LOG="${TMPDIR:-/tmp}/compact-next-$SURF.log"
[ -n "$SURF" ] && [ -n "$NEXT" ] && [ -n "$CLAUDE_CODE_SESSION_ID" ] || { echo "usage: compact-next.sh <surface> <keep> <next> (ต้องมี CLAUDE_CODE_SESSION_ID)" >&2; exit 1; }
JSONL=$(ls "$HOME"/.claude/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl 2>/dev/null | head -1)
[ -f "$JSONL" ] || { echo "$(date +%T) ไม่เจอ transcript ของ $CLAUDE_CODE_SESSION_ID" >> "$LOG"; exit 1; }
boundaries() { grep -c '"subtype":"compact_boundary"' "$JSONL"; }
# event Stop ของ cmux หลุดได้ (เคยค้าง 70 นาที) ⇒ ทุก turn ที่จบเขียน stop_hook_summary ลง transcript
stops() { grep -c '"subtype":"stop_hook_summary"' "$JSONL"; }
BEFORE=$(boundaries)
STOPS=$(stops)
echo "$(date +%T) armed pid=$$ boundaries=$BEFORE stops=$STOPS" >> "$LOG"

i=0
while [ "$(stops)" -le "$STOPS" ]; do
  i=$((i + 1))
  [ "$i" -gt 1440 ] && { echo "$(date +%T) ไม่มี Stop ใน 2 ชม. เลิก" >> "$LOG"; exit 1; }
  sleep 5
done
echo "$(date +%T) Stop -> /compact" >> "$LOG"
sleep 2
cmux send --surface "$SURF" "/compact $KEEP" >> "$LOG" 2>&1
cmux send-key --surface "$SURF" Enter >> "$LOG" 2>&1

i=0
while [ "$(boundaries)" -le "$BEFORE" ]; do
  i=$((i + 1))
  [ "$i" -gt 360 ] && { echo "$(date +%T) compact ไม่จบใน 30 นาที เลิก" >> "$LOG"; exit 1; }
  sleep 5
done
echo "$(date +%T) compact_boundary -> next prompt" >> "$LOG"
sleep 5
cmux send --surface "$SURF" "$NEXT" >> "$LOG" 2>&1
cmux send-key --surface "$SURF" Enter >> "$LOG" 2>&1
echo "$(date +%T) done" >> "$LOG"

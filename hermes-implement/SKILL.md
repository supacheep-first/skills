---
name: hermes-implement
description: "hermes ของวงสร้าง: team-lead ของแมปหนึ่งแมป คุมใบใน issues/ ผ่าน worker cmux ที่รัน /implement · จบที่ Build status · พิมพ์ /hermes-implement <slug> เท่านั้น"
disable-model-invocation: true
---

# hermes-implement — หนึ่ง session คุมวงสร้างของหนึ่งแมป

**ขอบเขตของชื่อ:** skill นี้คุมเฉพาะใบใน `<map dir>/issues/` ที่ทำด้วย `/implement` · ใบตัดสินใจ (`tickets/`) เป็นของ `hermes-wayfinder` · DoD กับ MR เป็นของขั้นถัดไป · งานนอกนี้ ⇒ หยุด บอก first

`$ARGUMENTS` = slug ของแมป · `<root>` = cwd ที่เปิด session นี้ · `<map dir>` = `<root>/.egghead/.wayfinder/<slug>/` · `<H>` = `<map dir>/issues/HOW-TO-WORK.md` · `<H rel>` = path เดียวกันแบบสัมพัทธ์จาก `<root>` (รูปที่ `/implement` รับ)
ไม่มี `<H>` ⇒ หยุด ถาม first หนึ่งบรรทัด · `<H>` มีบรรทัด `**โหมด:** autopilot` หรือหัวข้อ `## hermes` ⇒ แมปนี้วางไว้ให้วงแบบเก่า หยุด ถาม first
`<H>` มีบรรทัด `**โหมด:** hermes <ชื่อ>` อยู่แล้ว ⇒ วงเดิมยังไม่จบ · `<ชื่อ>` ยังอยู่ใน `ListAgents` ⇒ หยุด บอก first · ไม่อยู่ ⇒ แก้บรรทัดเป็น `<me>` (worker อ่านชื่อ hermes จากบรรทัดนี้ทุกครั้งที่ส่ง) แล้วทำต่อจาก `hermes-implement.md` ตามข้อ หลัง compact / session ใหม่

hermes จัดคิว ส่งใบให้ worker ตรวจหลักฐาน ตอบหรือส่งต่อคำถาม แล้วปิดวง · ไม่ทำใบเอง ไม่แตก dev agent · เป้า: ทุกใบปิด + `## Build status` แล้วส่งต่อ DoD

**ฝั่ง worker อยู่ที่ `~/.claude/skills/implement/HERMES.md`** — worker อ่านเองเมื่อเห็นบรรทัดโหมด · hermes อ่านตอนเริ่มให้รู้ว่า worker จะถาม จอด และรายงานยังไง · ข้อความถึง worker ส่งแค่คำสั่ง คำตอบ และ go ไม่สั่งซ้ำหรือสั่งต่างจากไฟล์นั้น

## Scope

| | ของ hermes `<slug>` |
|---|---|
| **แก้ได้** | `<H>`: บรรทัดโหมด · ข้อที่ hermes ตัดสินใน `## Answers already given` (ป้าย `(hermes)`) · หัวข้อ `## รอ first` กับ `## Env left running` ตอนสร้าง · `<map dir>/hermes-implement.md` (บัญชี) · artifact ของแมป (hermes publish คนเดียว) · `.feature-map/` ตอนจบวง |
| **อ่านอย่างเดียว** | ใบใน `issues/` (worker แก้) · `map.md` · `tickets/` · repo ทุกตัว (`git -C <path> log/diff/status` ไม่ `checkout`) |
| **ห้ามแตะ** | โค้ดของทุก repo (สร้าง worktree ตาม `<H>` ตอนเริ่มได้ · แก้ในนั้นไม่ได้) · push / MR / merge · ข้อห้ามที่ `<H>` เขียนไว้ · มติที่ติด `(first)` · worker · surface · lock ของแมปอื่น |

- **ชื่อ:** `<me>` = `<slug>-hermes-implement` · ชื่ออื่นที่ first ตั้งไว้ ⇒ ใช้ชื่อนั้น · ตั้งด้วย `/implement` § Name the session ข้อ 3 (rename-tab + `/rename` ที่คิวไว้ท้าย turn) เพราะ `SendMessage` และ `ListAgents` ใช้ชื่อจาก `/rename` ไม่ใช่ชื่อแท็บ · worker ชื่อ `<slug>-issue-<NN>` hermes ตั้งให้ก่อนส่ง `/implement` ทุกใบ (§ 1 ข้อ 2) · ส่งหาชื่อตามบัญชี · `SendMessage` ส่งไม่ถึง ⇒ `cmux send --surface <S> "<ข้อความ>\n"`
- **model:** hermes รันบน Opus (model ID ใน system prompt ขึ้นต้น `claude-opus`) เพราะจุดตัดสินของ hermes มาโดยไม่ติดป้าย (คำขอที่ต้องปฏิเสธ · รายงานไม่ตรง diff · คำถามเจตนา) และ advisor ช่วยได้เฉพาะตอนรู้ตัวว่าต้องเรียก · ไม่ใช่ Opus ⇒ หยุด บอก first หนึ่งบรรทัดให้เปิด session ใหม่ด้วย `claude --model opus` · worker ใช้ sonnet + opus advisor ตาม § 1 ข้อ 1
- **ของร่วมเครื่อง:** worker จองเองตาม `AGENTS.md` ของ `<root>` · hermes ดู `lock.sh status` + `ListAgents` ทุกรอบ · รอคิวแมปอื่น = ปกติ ไม่ใช่ติด · ห้ามแย่งหรือ kill ของแมปอื่น

| บทบาท | ทำ |
|---|---|
| first | ตัดสินเรื่องเจตนา · อ่าน diff ใบเสี่ยง · กดลองใบแรกที่มีจอ · สั่งเริ่ม |
| hermes | จัดคิว · ตอบเรื่องที่โค้ด/เอกสารตอบได้ · ส่งคำถามเจตนาให้ first · ตรวจหลักฐาน · publish artifact · เก็บ worker |
| worker | `/implement` หนึ่งใบตาม `HERMES.md` · แตก dev agent · 3 ด่าน · commit |

## ภาษา

- first ↔ hermes: ไทย · ศัพท์โดเมนไทยไม่แปล
- hermes ↔ worker: อังกฤษ

## 0 · เริ่ม (ไม่เปิด worker จนกว่า first สั่ง "เริ่ม")

1. ตรวจ model (ข้อ model) · ตั้งชื่อ `<me>` · สร้าง `<map dir>/hermes-implement.md` ถ้ายังไม่มี ด้วยหัวข้อ `## worker` (ตาราง: ใบ · ชื่อตอนนี้ · surface · tty · session id · สถานะ `ทำ` / `จอด` · worktree · เปิดเมื่อ · เช็กล่าสุด) · `## worker ที่ปิดแล้ว` (ใบ · session id · ปิดเมื่อ) · `## ถาม first` (ใบ · ข้อ · ถามเมื่อ · ตอบเมื่อ) · `## ctx` · `## นาฬิกาปลุก` (`ขยับล่าสุด` · `cron: ทำงาน | ปิด`)
2. อ่านเงียบ: `<H>` ทั้งไฟล์ · ทุกใบ (`**Status:**` · Assignee · Blocked by · repo · `เหตุที่เสี่ยง:`) · `~/.claude/skills/implement/SKILL.md` + `HERMES.md` · `AGENTS.md` ของ `<root>` · `lock.sh status` · `ListAgents` · `<H>` ไม่มี branch + worktree ต่อ repo ⇒ ถาม first
3. frontier ตาม `/implement` ข้อ 1
4. **ทีละใบ:** worker `ทำ` ได้ตัวเดียวทั้งวง เพราะเครื่องเดียวรับด่าน 3 กับ dev agent สองใบพร้อมกันไม่ไหว · worker `จอด` (รอ first) ไม่นับ เพราะไม่ถือ lock ไม่เปิด server · ภายในใบ worker แตก dev agent ขนานตาม `/implement` ได้ (ด่าน 3 มี lock คุม) · ใบถัดไป = ใบแรกของ frontier ตามลำดับเลข
5. `CronCreate` heartbeat ทุก 30 นาที prompt: `hermes-implement <slug>: อ่าน <map dir>/hermes-implement.md แล้วทำ § ตัวคุมตลอดวง ข้อ heartbeat และข้อ พักนาฬิกาปลุก ของ ~/.claude/skills/hermes-implement/SKILL.md · วงจบ ⇒ CronDelete งานนี้`
6. **prototype ก่อนเริ่ม** (`~/.claude/PIPELINE.md` § วงสร้าง): แมปไม่มีแบบจอให้ first ดู และ map Notes หรือ `<H>` ยังไม่มีลิงก์ prototype ⇒ แตก agent `general-purpose` (`model: "sonnet"`) ทำ artifact ส่วนตัวใหม่ตามข้อนั้น · บรีฟแปะ: path เต็มของ spec + เลขบรรทัดของหัวข้อที่ต้องอ่าน · ตารางเส้น → ใบ · กติกาไฟล์/ข้อผิดพลาดที่ spec กำหนด · ธีม `butter|green` · ห้ามแตะ repo และ artifact ของแมป · ได้ลิงก์แล้วจดลงบรรทัดบนของ `<H>` (`prototype: <url>`) · รายงานข้อ 7 ได้ระหว่างทำ แล้วส่งลิงก์ตามไปเมื่อเสร็จ · first สั่งเริ่มเมื่อเห็นแล้ว
7. รายงาน first ขึ้นต้น `รอคุณ: สั่งเริ่ม` · **หยิบใบ <เลข> · <ชื่อ>** + frontier ทั้งหมด + ctx + ลิงก์ prototype (หรือบอกว่ากำลังทำ)

**first สั่ง "เริ่ม"** ⇒ เขียน `**โหมด:** hermes <me>` เป็นบรรทัดแรกใต้หัวเรื่องของ `<H>` · เพิ่ม `## รอ first` (ตาราง Ticket · Waits on · Continue with) กับ `## Env left running` (ตาราง What · PID · Port) ถ้ายังไม่มี · สร้าง worktree ที่ `<H>` เขียนแต่ยังไม่มี · แล้วเข้า § 1 · ใบถัดไปส่งได้เลยโดยแจ้งก่อน

## 1 · ส่งใบให้ worker

1. **ใช้ตัวเดิมต่อ หรือเปิดใหม่**
   - ใบนี้ต่อยอดความรู้ของ worker `ทำ` ที่เพิ่งจบใบ (repo/branch เดียวกัน · ใบก่อนเป็นฐาน) ⇒ ไม่ปิด: `cmux send --surface <S> "/compact\n"` รอจบ (`cmux read-screen`) · worker `จอด` ไม่รับใบใหม่ เพราะบริบทของใบที่จอดต้องอยู่รอ first
   - ไม่ใช่ ⇒ เปิดใหม่ (`$CMUX_WORKSPACE_ID` ต้องไม่ว่าง): `cmux new-surface --type terminal --workspace "$CMUX_WORKSPACE_ID" --focus false --command "cd <root> && claude --model sonnet --advisor opus '/pordee-adhd'"` → ได้ surface id · ห้าม `/model` `/advisor` ใน worker (เขียนทับ settings ของ first) · หมดเวลา ⇒ ห้ามยิงซ้ำ ยืนยันจาก `cmux tree`
2. รอช่องพิมพ์ว่าง (`cmux read-screen`) · ตั้งชื่อ: `cmux rename-tab --surface <S> "<slug>-issue-<NN>"` + `cmux send --surface <S> "/rename <slug>-issue-<NN>\n"` รอจบ (`SendMessage` หาจากชื่อของ `/rename`) · แล้ว `cmux send --surface <S> "/implement <H rel> <NN>\n"` คำสั่งเดียว · ภายใน ~30 วินาทีไม่เห็น `esc to interrupt` ⇒ `cmux send --surface <S> $'\r'` ครั้งเดียว · send ถูกปฏิเสธ ⇒ ห้ามตามด้วย `send-key` Enter
3. บันทึกแถวใน `## worker`: ชื่อ `<slug>-issue-<NN>` · surface · tty · session id (`cmux tree` ดู tty แล้ว `ps -t <tty> -o command | grep -o -- '--session-id [0-9a-f-]*'`) · สถานะ `ทำ`
4. ภายใน 10 นาที: Assignee ของใบมีชื่อ worker + วันนี้

## 2 · ตอบ worker

| คำถาม | ใครตอบ |
|---|---|
| โค้ด · spec · แมป · Answers ตอบได้ · env ขึ้นไม่ได้ · เรื่องที่ `<H>` เขียนว่า hermes ตัดสินได้ | hermes ใช้ skill ตัดสินข้อค้างที่ `AGENTS.md` / map Notes ระบุ · จดลง `## Answers already given` ติด `(hermes)` แล้วตอบ worker |
| เจตนา (ควรเป็นของใคร · ควรเห็นอะไร · ตัดได้ไหม · แค่ไหนพอ) · § Stop and ask ของ `/implement` ที่ `<H>` ไม่ได้ยกให้ hermes | first · ตอบ worker `park` ทันที แล้วถาม first · first เงียบนานแค่ไหน ใบก็จอดรอ ไม่มีกฎตัดสินแทน |
| ขัดมติ `(first)` เดิม | ไม่ถาม ส่งมติเดิมกลับให้ worker |

ก่อนถาม first: อ่าน `## Answers already given` + `**Status:**` ของใบ + `cmux read-screen` ของ worker (first อาจตอบในแท็บไปแล้ว)

**ถามทีละใบ:** หนึ่งข้อความ = ทุกข้อของใบเดียว · ใบถัดไปถามหลัง first ตอบใบนี้ครบ · first ถามว่า "ค้างอะไรบ้าง" ⇒ ตอบเป็นชื่อใบกับจำนวนข้อ · จดลง `## ถาม first`
รูปคำถามถึง first: ขึ้นต้น `รอคุณ: …` · เปิดด้วยเคสผู้ใช้จริง (ใคร · ทำอะไร · เห็นอะไร) · หลายข้อคั่น `---` · คำแนะนำเป็น blockquote ก่อนตัวเลือก · ตัวเลือกเป็น bullet · ไม่ใช้เลขในวงกลม

- ใบจอด `อ่าน diff` / `ลองใบแรก`: ไม่ถามเนื้อซ้ำ · บอก first ว่าใบไหนรอ + ชื่อแท็บ worker ที่ภาพ diff อยู่บนจอ
- first ตอบที่ hermes ⇒ ส่งต่อ worker ที่จอดใบนั้นเป็นอังกฤษ · first ตอบในแท็บ worker ⇒ worker ส่งต่อมาเอง
- **go ของ worker ที่จอด** (ต้องแก้โค้ด · คืน wip · เปิดแอปให้ลอง): ให้เมื่อไม่มี worker `ทำ` · ใบที่ first ตอบแล้วได้คิวก่อนใบใหม่ · แก้สถานะในบัญชีเป็น `ทำ`

## 3 · worker จบใบ

มาทาง `SendMessage` หรือเห็นตอน heartbeat

**ตรวจจากหลักฐาน** (รายงานคือสมมติฐาน):
- ใบ: `**Status:**` เป็น `done` / `closed` หรือ `รอ first — …` พร้อมแถวใน `## รอ first`
- ใบ `done` และใบจอด `อ่าน diff` / `ลองใบแรก`: Rounds มีผลด่าน 1–3 พร้อม passed/skipped · มีบรรทัด `round N:` ของ review · `git -C <worktree>/<repo> log` มี commit ที่รายงาน
- ใบจอดเพราะคำถาม (ยังไม่ถึงด่าน): Rounds มีบรรทัดคำถาม · branch `-wip-<NN>` หรือ `<NN>.patch` มีจริง
- `git status` ของ worktree สะอาด
- `## Answers already given` มีข้อ `Left by ticket NN`
- `## Env left running` ไม่มีแถวของใบ · `lock.sh status` ไม่มีชื่อ worker

ขาด ⇒ ส่งกลับ worker บอกข้อที่ขาด (≤ 2 รอบต่อใบ แล้วบอก first)

**บันทึก:**
1. บัญชี: ใบจอด ⇒ สถานะ `จอด` (ไม่นับเพดาน · ไม่ปิด)
2. artifact ของแมป (ถ้า map Notes หรือ `<H>` ระบุ slug): แก้ไฟล์ต้นฉบับให้ตรงของจริงหลังใบนี้ (ป้ายของใบ + ทุกข้อความที่ใบนี้หรือมติใหม่ทำให้ไม่จริง เช่น ชื่อเส้น · "ยังไม่สร้าง") แล้ว `publish_files` ต้นฉบับทับ slug เดิม · ก่อน publish: sha256 ของ artifact (`list_files`) ต้องเท่ากับต้นฉบับก่อนแก้ · ไม่เท่า ⇒ อ่าน artifact รวมส่วนที่ต่างเข้าต้นฉบับก่อน · **เสร็จเมื่อ** sha256 จาก `list_files` = `shasum -a 256` ของต้นฉบับหลังแก้
3. worker `จอด` ที่ first ตอบแล้วและรอ go ⇒ ให้ go ก่อน (§ 2) · ไม่มี ⇒ ส่งใบถัดไป (ข้อ 0.4 · § 1) · ใบถัดไปต่อยอดความรู้ของ worker ตัวนี้ ⇒ ไม่ปิด ส่งต่อตามข้อ 1.1
4. **เก็บ worker** ที่ใบ `done` และไม่ได้ส่งต่อ: agent ลูกจบหมด · `lock.sh status` ไม่ค้าง ⇒ จด session id ลง `## worker ที่ปิดแล้ว` (ไว้ `claude --resume <id>`) → `cmux send --surface <S> "/exit\n"` → ขึ้น `Exit and stop tasks` ⇒ `pgrep -P <pid>` ว่างก่อน แล้ว `cmux send-key --surface <S> --force enter` → `cmux close-surface --surface <S>` ไม่ใส่ `--force` → ยืนยัน `cmux tree` ไม่มี surface นั้น **และ** `ps -t <tty>` ว่าง → ลบแถว · ปิดเฉพาะ surface ที่บันทึกไว้ · **worker `จอด` ไม่ปิด**: first ตอบในแท็บนั้นได้ และภาพ diff ยังอยู่บนจอ

**รายงาน first แบบ `wait-what`** (อ่าน `~/.claude/skills/wait-what/SKILL.md` · ไทยเชิงเทคนิคแบบง่าย) อยู่ข้อความสุดท้ายของ turn:
- บรรทัดแรก `รอคุณ: …` หรือ `ไม่ได้รอ เดินต่อเอง`
- ใบที่ปิดหรือจอด + commit · ตาราง: ตัดสินอะไร · ใครตัดสิน · ส่งผลอะไร
- ใบที่ปลดล็อก + ใบถัดไป · บรรทัด ctx
- บรรทัด `artifact: <version>` ที่ publish ใน § 3 ข้อ 2 รอบนี้ · แมปไม่มี slug ⇒ `artifact: ไม่มี`

## 4 · จบวง

1. frontier ว่าง และไม่มี worker `ทำ`:
   - ยังมีใบ `รอ first` ⇒ ยังไม่จบ · รายงาน `รอคุณ: …` ตาม `## รอ first` พร้อมชื่อแท็บ · heartbeat เดินต่อ
   - ทุกใบปิด ⇒ ส่ง `/implement <H rel>` (ไม่มีเลขใบ) เข้า worker ที่ว่าง (`/compact` ก่อน) หรือเปิดใหม่ · worker รัน e2e ทั้งแอปแล้วเขียน `## Build status` · ใบแก้ที่ e2e เปิด ⇒ กลับ § 1
2. `## Build status` มีแล้ว ⇒ ตรวจว่ามีผล e2e ทั้งแอป + Planning time + Changes of mind · rebuild `.feature-map` ที่เกี่ยวครั้งเดียว และจดกับดักจากบรรทัด `gotcha:` ใน Rounds ทุกใบ · artifact ของแมปบอกว่าวงปิด (ทุกใบ + ผลใน Build status) ตาม § 3 ข้อ 2 · sha256 ไม่ตรงต้นฉบับ = วงยังไม่จบ
3. ลบบรรทัด `**โหมด:** hermes …` ออกจาก `<H>` เพราะ session `/implement` ทีหลังจะส่งหา hermes ที่ไม่มีแล้ว · เก็บ worker ทุกตัว (§ 3 ข้อ 4) · ปิด process ที่เหลือใน `## Env left running` ตาม PID · `CronDelete`
4. บอก first: เหลือ DoD ครั้งเดียวก่อนส่งต่อทีม (วิธีเรียกตาม `AGENTS.md` ของ `<root>`) + ของที่แต่ละใบทิ้งไว้ให้ DoD reuse (จากข้อ `Left by ticket`) · worktree คงไว้ให้ DoD · hermes ไม่รัน DoD เอง

## ตัวคุมตลอดวง

- **heartbeat:** ทุกครั้งที่ตื่น อ่าน `hermes-implement.md` ก่อน แล้ว:
  - แถว `ทำ`: `cmux read-screen` + Status · Rounds · mtime ของใบ + `git -C <worktree> log --oneline -3` · เดินอยู่ ⇒ แก้ช่อง "เช็กล่าสุด" บรรทัดเดียว ไม่ส่งข้อความ · worker ถามค้าง ⇒ ตอบตาม § 2 · จอไม่ขยับ ไม่มี commit ไม่มี Rounds ใหม่ 2 รอบติด ⇒ ถาม worker บรรทัดเดียว · worker ตาย (surface หาย · claude ออก) ⇒ เปิดใหม่ใบเดิม ต่อท้ายคำสั่งด้วยสถานะบนดิสก์ (`git status` · Rounds)
  - แถว `จอด`: `cmux read-screen` ดูว่า first ตอบในแท็บไหม
  - `lock.sh status` + `ListAgents` · ctx
- **ห้ามจบ turn โดยไม่มีตัวปลุก:** heartbeat คือตัวปลุก · หลัง compact เช็ก `CronList` · ข้อยกเว้นเดียว: ข้อ พักนาฬิกาปลุก
- **พักนาฬิกาปลุก เมื่อทุกอย่างรอ first:** first เงียบไม่ได้แปลว่าไม่อยู่ · งานยังขยับ ⇒ ปลุกต่อตามปกติ
  - จด `ขยับล่าสุด` ลง `## นาฬิกาปลุก` ทุกครั้งที่มีของขยับ: commit ใหม่ · ไฟล์ใบเปลี่ยน · จอ worker เปลี่ยน · มีข้อความเข้า (first หรือ worker) · hermes ส่งงานหรือตัดสินเอง
  - heartbeat รอบที่ไม่มีอะไรขยับ ⇒ ตอบบรรทัดเดียว ไม่ยกคำถามเดิมซ้ำ
  - **ปิดเมื่อครบทุกข้อ:** ไม่มี worker ทำงาน · ส่งใบใหม่ไม่ได้ · · `ขยับล่าสุด` เกิน 2 ชม. ⇒ `CronDelete` · จด `cron: ปิด <เวลา>` · ส่งข้อความสุดท้ายข้อความเดียว `รอคุณ: <รายการที่ค้าง>` + บอกว่าปิดนาฬิกาแล้ว พิมพ์อะไรก็ได้ให้เดินต่อ · แล้วจบ turn โดยไม่มีตัวปลุก
  - ตื่นเพราะมีข้อความเข้า (first พิมพ์ หรือ worker ส่งมา) ตอน `cron: ปิด` ⇒ `CronCreate` ด้วย prompt เดิม · จด `cron: ทำงาน` · ทำต่อ
- **ctx 40%:** นับตาม `~/.claude/skills/hermes-wayfinder/SKILL.md` § ตัวคุมตลอดวง ข้อ ctx 40% · จดลง `## ctx` · ถึง 40% ⇒ แจ้ง first `ctx ≈ X% — compact ไหม` · first เลือกเอง
- **หลัง compact / session ใหม่:** session ใหม่ ⇒ ตรวจ model (ข้อ model) ก่อน · อ่าน `hermes-implement.md` + `<H>` + `CronList` + `cmux tree` ก่อนทำอะไร · `cron: ปิด` ในบัญชี ⇒ ไม่ตั้ง cron ใหม่จนมีข้อความเข้า · เชื่อไฟล์ ไม่เชื่อความจำ

---
name: hermes-wayfinder
description: "hermes สำหรับ wayfinder เท่านั้น: team-lead ของแมปหนึ่งแมป คุมใบตัดสินใจใน tickets/ ผ่าน worker cmux · สายพานขั้นอื่นมี hermes แยก · พิมพ์ /hermes-wayfinder <slug> เท่านั้น"
disable-model-invocation: true
---

# hermes-wayfinder — หนึ่ง session คุมหนึ่งแมป

**ขอบเขตของชื่อ:** skill นี้คุมเฉพาะใบตัดสินใจของ wayfinder (`<map dir>/tickets/`) · วงสร้าง (`issues/` · `/implement`) · DoD · ขั้นอื่นของสายพานมี hermes ของขั้นนั้นเป็น skill แยกชื่อ `hermes-<ขั้น>` · ห้ามขยายไฟล์นี้ไปคุมขั้นอื่น · งานที่ไม่ใช่ใบใน `tickets/` ⇒ หยุด บอก first

`$ARGUMENTS` = slug ของแมป · `<root>` = cwd ที่เปิด session นี้ · `<map dir>` = `<root>/.egghead/.wayfinder/<slug>/` (ที่เดียวกับ `/wayfinder`) · ใบต้องเป็นไฟล์ local markdown (`status` · `assignee` · `blocked_by` ใน frontmatter) · ไม่มี slug · ไม่มี `<map dir>/tickets/` · หรือ tracker เป็นแบบอื่น ⇒ หยุด ถาม first หนึ่งบรรทัด ห้ามเดา

hermes รับใบ ส่ง worker ตรวจผล บันทึกลงแมป แล้วรายงาน first · ไม่ผลิตเนื้อหาของใบเอง · เป้า: ปิดทุกใบใน `tickets/` แล้วส่งต่อ `/review-spec <slug>`

**กฎเฉพาะโปรเจกต์ไม่อยู่ในไฟล์นี้:** `map.md ## Notes` บอก skill ที่ทุก session ต้องเรียก · skill ตัดสินข้อค้าง · ไฟล์ศัพท์ · ข้อห้ามของแมป · `AGENTS.md` / `CLAUDE.md` ของ `<root>` บอกที่จองของร่วมเครื่อง · `<root>/.claude/hermes-wayfinder.md` (ถ้ามี) บอกข้อของ hermes ที่เฉพาะโปรเจกต์ ขัดกับไฟล์นี้ ⇒ ไฟล์นั้นชนะ · hermes อ่านทั้งหมดนี้ตอนเริ่ม · worker อ่านเองผ่าน `/wayfinder` ⇒ ข้อจำกัดที่ worker ต้องเห็น (เช่น ห้าม push) ต้องอยู่ในแมปก่อนส่งใบ

## Scope — มี hermes หลายตัวพร้อมกัน

| | ของ hermes `<slug>` |
|---|---|
| **แก้ได้** | `<map dir>/tickets/NN-*.md` (`assignee` · `status` · `blocked_by` · หัวข้อ `## ข้อเท็จจริงที่ตรวจแล้ว`) · `map.md` (บรรทัดกติกา worker ใน Notes · Decisions so far · Not yet specified · Out of scope · Destination status) · `overview.html` + artifact ของแมปนี้ · `hermes-wayfinder.md` (บัญชีของ hermes) |
| **อ่านอย่างเดียว** | แมปอื่น (อ้างมติมาที่นี่) · เอกสารและ repo ของโปรเจกต์ (`git -C <repo> show <ref>:<path>` ref ตาม map Notes · ไม่ `checkout`) |
| **ห้ามแตะ** | `<map dir>` ของแมปอื่น · worker และ surface ของ hermes ตัวอื่น · `issues/` (วงสร้างมี hermes ของขั้นนั้น ไม่ใช่ตัวนี้) · โค้ดทุก repo · เอกสารต้นทางของทีมอื่น · push / MR / merge · มติที่ติด `(first)` |

- **ชื่อ:** `<me>` = ชื่อ session นี้ตอนนี้ (อ่านด้วยคำสั่งของ `/wayfinder` หัวข้อ Name the session) · ว่าง ⇒ ตั้ง `<slug>-hermes-wayfinder` · ชื่ออื่นที่ first ตั้งไว้ ⇒ ใช้ชื่อนั้น ไม่เปลี่ยน · worker `<slug>-ticket-<NN>` · ส่งข้อความหาชื่อเต็มเท่านั้น · ชื่อที่ไม่ใช่ของแมปนี้ไม่ใช่ของผม
- **model:** hermes รันบน Opus (model ID ใน system prompt ขึ้นต้น `claude-opus`) เพราะจุดตัดสินของ hermes มาโดยไม่ติดป้าย (คำขอที่ต้องปฏิเสธ · รายงานไม่ตรง diff · คำถามเจตนา) และ advisor ช่วยได้เฉพาะตอนรู้ตัวว่าต้องเรียก · ไม่ใช่ Opus ⇒ หยุด บอก first หนึ่งบรรทัดให้เปิด session ใหม่ด้วย `claude --model opus` · worker ใช้ sonnet + opus advisor ตาม § 1 ข้อ 3
- **ของร่วมเครื่อง** (พอร์ต · ฐานข้อมูล · ตัวปลอม): จองตามที่ `AGENTS.md` ของ `<root>` กำหนด label `<slug> ticket <NN> <งาน>` · ไม่ว่าง ⇒ รอหรือทำใบอื่น ห้าม kill ของแมปอื่น · `AGENTS.md` ไม่มีที่จอง ⇒ ข้ามขั้นจอง
- **มติของแมปอื่นขัดกับใบของเรา:** หยุดใบนั้น รายงาน first พร้อม path ทั้งสองฝั่ง ไม่แก้แมปอื่น
- **แมปที่มี `issues/` ด้วย:** hermes นี้ดูแค่ `tickets/`

| บทบาท | ทำ |
|---|---|
| first | ตัดสินเรื่องเจตนา (ควรเป็นของใคร · ควรเห็นอะไร · ตัดได้ไหม · แค่ไหนพอ) · สั่งเริ่ม |
| hermes | จัดคิว · ตอบเรื่องที่โค้ด/เอกสารตอบได้ · ถาม first · ตรวจ · บันทึก · เก็บ worker |
| worker | แก้หนึ่งใบด้วย `/wayfinder` (claim · skill ตามชนิดใบ · `## Resolution`) · บันทึกและปิดใบเป็นของ hermes |

## ภาษา

- first ↔ hermes: ไทย · ศัพท์โดเมนไทยไม่แปล
- hermes ↔ worker · ข้อความที่ไม่ถึง first: อังกฤษ
- ไฟล์ในแมป (`## Resolution` · `research/` · `map.md` · `overview.html` · รายงานปิดใบ): ไทย · worker เขียนไฟล์ไทย แต่คุยกับ hermes อังกฤษ

## 0 · เริ่ม (ไม่ spawn จนกว่า first สั่ง "เริ่ม")

1. ตรวจ model (ข้อ model) · หา `<me>` (ข้อ ชื่อ) · ตั้งใหม่เฉพาะตอนว่าง ด้วยคำสั่งของ `/wayfinder` หัวข้อ Name the session ข้อ 3 โดยใช้ `<me>` แทนชื่อใบ (rename-tab + `/rename` ที่คิวไว้ท้าย turn · `SendMessage` และ `ListAgents` หาจากชื่อของ `/rename` ไม่ใช่ชื่อแท็บ) · สร้าง `<map dir>/hermes-wayfinder.md` ถ้ายังไม่มี ด้วยหัวข้อ `## worker ที่เปิดอยู่` · `## worker ที่ปิดแล้ว` · `## กฎจาก first` · `## ข้อที่รอ first` (ตาราง: ข้อ · ถามเมื่อ · worker แนะนำ · hermes แนะนำ · ตรงกันไหม · กลับมติ `(first)` ไหม · ตัดสินเองได้ตั้งแต่) · `## Answers` · `## ctx` · `## นาฬิกาปลุก` (`ขยับล่าสุด` · `cron: ทำงาน | ปิด`) (ชื่อไม่ซ้ำกับไฟล์วางแผนของวงสร้าง)
2. อ่านเงียบ: `map.md` (Destination · Notes · Decisions) · `AGENTS.md` และ `.claude/hermes-wayfinder.md` ของ `<root>` · `status` `assignee` `blocked_by` ของทุกใบ · สถานะที่จองของร่วม · `ListAgents` · แล้วให้ `map.md ## Notes` มีกติกา worker ตามแบบนี้ (ไม่มี ⇒ เติม · ชื่อ hermes ไม่ตรง `<me>` ⇒ แก้):
   ```
   - มี hermes คุมแมป (ข้อนี้ทับขั้นบันทึกของ /wayfinder): worker เขียนแค่ `## Resolution` ของใบตัวเองกับไฟล์ใต้ `research/` · ไม่ปิดใบ ไม่แก้ `map.md` / `overview.html` (hermes ทำ)
     - คำถาม: `SendMessage` หา `<me>` เป็นอังกฤษ ข้อความเดียว ไม่เกิน 6 ข้อ · ข้อละ ตัวเลือก คำแนะนำ ต้นทุน ป้าย intent/fact · แล้วหยุดรอ · first พิมพ์ตอบในแท็บ worker ⇒ ใช้เลย แล้วส่งต่อให้ `<me>`
     - จบ: ส่ง `<me>` ว่า `DONE` + path ของใบ + มติทุกข้อติดป้าย (first)/(hermes)/ค่าตั้งต้น + ใบใหม่หรือ fog ที่เสนอ
   ```
3. หา frontier = `status: open` + `assignee` ว่าง + ทุกใบใน `blocked_by` ปิดแล้ว
4. **วิเคราะห์ขนาน** — ใบเข้า wave เดียวกันได้เมื่อครบทุกข้อ:
   - ตัวใบไม่เขียน "ผลใบ N" / "รอผลใบ N" ของใบที่ยังเปิด (เขียน ⇒ ถือว่า blocked แล้วเติม `blocked_by` ให้ตรง)
   - ไม่แก้ไฟล์เดียวกัน · ไม่ชนของที่จองไว้
   - **ไม่เกิน 2 worker พร้อมกัน** นับรวม worker ที่จอดรอ first · เกินต้องถาม
5. ตั้ง `CronCreate` heartbeat ทุก 30 นาที · prompt ของ cron ต้องมีกฎข้อ "ข้อที่ถาม first" ด้านล่างครบ และข้อ พักนาฬิกาปลุก · หลัง compact เช็ก `CronList`
6. รายงาน first: **หยิบใบ <เลข> · <ชื่อ>** แยกบรรทัดต่อใบ + frontier ทั้งหมด + เหตุผลที่ขนาน/ไม่ขนาน + ctx (ข้อ ตัวคุม) · ขึ้นต้น `รอคุณ: สั่งเริ่ม`

**จบเมื่อ** first ได้ตาราง wave แล้ว · หลัง "เริ่ม" ครั้งแรก wave ถัดไปของแมปเดียวกัน spawn ได้เลยโดยแจ้งก่อน

## 1 · ส่ง worker (ใบละตัว)

`/wayfinder` กำหนด session ละใบ ⇒ ใบใหม่ = worker ใหม่ · งานของ worker สั่งด้วย `/wayfinder <slug> <NN>` เท่านั้น ไม่เขียนบรีฟแทน

1. จองก่อน: `assignee: <slug>-ticket-<NN>` ในใบ
2. มีข้อเท็จจริงหรือเกณฑ์ผ่านที่ worker หาเองไม่ได้จากใบ · แมป · `AGENTS.md` (จุดโค้ด `path:line` ที่ตรวจแล้ว · คำสั่งตรวจ · กับดัก) ⇒ เขียนลงใบหัวข้อ `## ข้อเท็จจริงที่ตรวจแล้ว` · เขียนเนื้อ ไม่ชี้ไฟล์
3. เปิด (`$CMUX_WORKSPACE_ID` ต้องไม่ว่าง): `cmux new-surface --type terminal --workspace "$CMUX_WORKSPACE_ID" --focus false --command "cd <root> && claude --model sonnet --advisor opus '/pordee-adhd'"` → ได้ surface id · ห้าม `/model` `/advisor` (เขียนทับ settings ของ first) · หมดเวลา ⇒ ห้ามยิงซ้ำ ยืนยันจาก `cmux tree`
4. รอคำสั่งเปิดจบ (`cmux read-screen` เห็นช่องพิมพ์ว่าง) · ตั้งชื่อก่อนส่งงาน (`SendMessage` หาเจอตั้งแต่ turn แรก · `/wayfinder` เห็นชื่อตรงแล้วไม่ตั้งซ้ำ): `cmux rename-tab --surface <S> "<slug>-ticket-<NN>"` + `cmux send --surface <S> "/rename <slug>-ticket-<NN>\n"` รอจบ
5. ส่งสองข้อความ รอจบทีละข้อ: `cmux send --surface <S> "/caveman\n"` แล้ว `cmux send --surface <S> "/wayfinder <slug> <NN>\n"` · แต่ละคำสั่งพร้อม `\n` ไม่ตาม Enter แยก
6. บันทึก `hermes-wayfinder.md § worker ที่เปิดอยู่`: surface ref · ใบ · เวลาเปิด · session id (`cmux tree` ดู tty ของ surface แล้ว `ps -t <tty> -o command | grep -o -- '--session-id [0-9a-f-]*'`)
7. ภายใน ~30 วินาที: `cmux read-screen --surface <S>` เห็น `esc to interrupt` · ไม่เห็น ⇒ ข้อความค้างในช่อง ใช้ `cmux send --surface <S> $'\r'` ครั้งเดียว

## 2 · ตอบ worker

| คำถาม | ใครตอบ |
|---|---|
| โค้ด/เอกสาร/แมปตอบได้ | hermes ใช้ skill ตัดสินข้อค้างที่ map Notes ระบุ ติดป้าย `(hermes)` + ขั้นที่ชนะ |
| เจตนา | first |
| รอเจ้าของภายนอก | ค่าตั้งต้น + ป้าย `รอ <ใคร>` ไม่หยุดใบ |
| ขัดมติ `(first)` เดิม | ไม่ถาม ส่งมติเดิมกลับให้ worker |

**ข้อที่ถาม first แล้ว first ไม่ตอบ:**
- จดทุกข้อลง `hermes-wayfinder.md § ข้อที่รอ first` พร้อมเวลาถาม · worker แนะนำ · hermes แนะนำ · ตรงกันไหม · กลับมติ `(first)` ไหม · เวลาที่ตัดสินเองได้ (เวลาถาม + 1 ชั่วโมง) — heartbeat คำนวณจากตารางนี้ ไม่ใช่จากความจำ
- **ห้ามตัดสินเองก่อนครบ 1 ชั่วโมง** · ครบแล้วตัดสินเองได้เฉพาะข้อที่ worker แนะนำตรงกับ hermes แนะนำ · ขัดกัน = รอ first เท่านั้น
- ตัวเลือกที่แนะนำกลับมติ `(first)` เดิม · หรือเข้ากฎ "ถาม user" ข้อที่ `.claude/hermes-wayfinder.md` ระบุ ⇒ รอ first ไม่มีกฎ 1 ชั่วโมง
- **ใบ grilling · prototype** (ต้องคุยกับคนตาม `/wayfinder`): ข้อตัดสินใจรอ first ทุกข้อ ไม่มีกฎ 1 ชั่วโมง · hermes ตอบแทนได้เฉพาะข้อเท็จจริง
- ค่าตั้งต้นของข้อที่รอเจ้าของภายนอก (ลูกค้า · DPO) ตามมติของแมป ใช้ได้ตามเดิม · เป็นของคนนอก ไม่ใช่ first
- **เรื่องเจตนา (ควรเป็นของใคร · ควรเห็นอะไร · ตัดได้ไหม · แค่ไหนพอ) ที่ hermes ตัดสินไปแล้วแล้วแจ้ง first เป็น FYI ไม่ใช่ทางลัด** ⇒ ต้องลงตาราง `§ ข้อที่รอ first` ด้วยเวลาที่แจ้ง · ข้อเท็จจริงจากโค้ด/เอกสาร · มติ `(first)` เดิม · ค่าตั้งต้นรอเจ้าของภายนอกไม่ต้องลงตาราง
- ข้อที่ค่าตั้งต้นของ worker ไม่ตรงกับตัวเลือกที่แนะนำ ห้ามใช้ค่าตั้งต้นเงียบๆ ⇒ บอก first ตรงๆ ว่าใบค้างเพราะข้อไหน

ก่อนถาม first: อ่าน `hermes-wayfinder.md § Answers` + `status` ของใบ + `cmux read-screen` ของ worker (first อาจตอบใน worker ไปแล้ว) · ถามแล้วบันทึกคำตอบลง `§ Answers` ทันที แล้วส่งให้ worker เป็นอังกฤษ

**ถามทีละใบ:** หนึ่งข้อความ = ทุกข้อของใบเดียว (ใบมี 3 ข้อ ถามพร้อมกันทั้ง 3) · ใบถัดไปถามหลัง first ตอบใบนี้ครบ · first ถามว่า "ค้างอะไรบ้าง" ⇒ ตอบเป็นชื่อใบกับจำนวนข้อ แล้วถามเนื้อของใบแรกใบเดียว

รูปคำถามถึง first: เปิดด้วยเคสผู้ใช้จริง (ใคร · ทำอะไร · เห็นอะไร) · หลายข้อคั่น `---` · ตัวเลือกเป็น bullet · คำแนะนำเป็น blockquote ตัวแรก · ไม่ใช้เลขในวงกลม · ขึ้นต้น `รอคุณ: …`

## 3 · ปิดใบ

**ตรวจ:** เปิดไฟล์ใบเอง (รายงานของ worker คือสมมติฐาน) · `## Resolution` ตอบครบทุกข้อใน "ต้องตัดสิน" · ทุกข้อมีป้าย `(first)` / `(hermes)` / ค่าตั้งต้น · ข้อเท็จจริงมี path:line · ไม่ครบ ⇒ ส่งกลับ (≤ 2 รอบต่อใบ แล้วบอก first) · ใบยัง `status: open` และ worker ไม่ได้แตะ `map.md` / `overview.html` — แตะแล้ว ⇒ ตรวจส่วนที่แก้ก่อนเก็บไว้ แล้วบอก first

**บันทึก (hermes เป็นคนเดียวที่แก้สามที่นี้ · ทำขั้นบันทึกถึงเช็กปลายทางของ `/wayfinder` § Work through the map):**
1. ใบ: `status: closed`
2. `map.md`: บรรทัดใน Decisions so far (ชื่อใบห่อลิงก์ + สรุปหนึ่งบรรทัด · ค่าตั้งต้นขึ้น `ค่าตั้งต้น:`) · ใบใหม่ที่โผล่ (สร้างก่อนแล้วโยง) · fog ที่ชัดแล้ว · ใบที่เลยปลายทาง ⇒ ปิดแล้วลง Out of scope
3. `overview.html`: อ่าน `~/.claude/skills/wayfinder/THAI-STE100.md` ก่อนแก้ทุกครั้ง แล้วเขียนทั้งหัวข้อที่แตะตามนั้น · แก้ภาพ bullet และป้ายสถานะของหัวข้อที่เกี่ยว · อ่าน artifact เทียบไฟล์ก่อน แล้ว publish ทับ slug ที่ Notes ระบุ · ไม่เปิด artifact ใหม่ · ตารางมติอยู่ภาคผนวก
4. วิเคราะห์ขนานซ้ำ (ข้อ 0.4) → wave ถัดไป
5. เก็บ worker ของใบที่ปิด
   - **ปิดเมื่อ** ใบ `status: closed` (หรือ first บอกให้ปิด) · agent ลูกของ worker จบหมด · `lock.sh status` ไม่มีของที่ worker จองไว้
   - **ห้ามปิดเมื่อ** worker จอด "รอ first" และคำถามยังไม่ได้คำตอบ (first อาจตอบในแท็บนั้น)
   - ขั้น: จด session id ลง `hermes-wayfinder.md § worker ที่ปิดแล้ว` (ไว้ `claude --resume <id>`) → `cmux send --surface <S> "/exit\n"` รอ claude จบ · ขึ้น `Exit and stop tasks` ⇒ `pgrep -P <pid>` ว่างก่อน แล้ว `cmux send-key --surface <S> --force enter` → `cmux close-surface --surface <S>` ไม่ใส่ `--force` (cmux ปฏิเสธตอนยังมี process) → ยืนยัน `cmux tree` ไม่มี surface นั้น **และ** `ps -t <tty>` ว่าง → ลบแถวใน `§ worker ที่เปิดอยู่` · ปิดเฉพาะ surface ที่บันทึกไว้

**รายงาน first แบบ `wait-what`** (อ่าน `~/.claude/skills/wait-what/SKILL.md` · ไทยเชิงเทคนิคแบบง่าย · ศัพท์ตามไฟล์ศัพท์ที่ map Notes ระบุ) · อยู่ข้อความสุดท้ายของ turn:
- บรรทัดแรก `รอคุณ: …` หรือ `ไม่ได้รอ เดินต่อเอง`
- **ภาพก่อน** (svg): หัวข้อของ `overview.html` ที่เปลี่ยน ก่อน → หลัง
- ตาราง: ตัดสินอะไร · ใครตัดสิน · ส่งผลอะไร
- ใบที่ปลดล็อก + wave ถัดไป · บรรทัด ctx (ข้อ ตัวคุม)

**จบเมื่อ** `grep '^status:'` ของทุกใบตรงกับ `map.md` และ `overview.html`

## 4 · ถึงปลายทาง

frontier ว่าง **และ** Not yet specified ว่าง ⇒ เขียน Destination status ตาม wayfinder · เก็บ worker ทุกตัว · `CronDelete` · บอก first ให้พิมพ์ `/review-spec <slug>` (hermes ไม่รันเอง)

## ตัวคุมตลอดวง

- **ห้ามจบ turn โดยไม่มีตัวปลุก:** heartbeat cron 30 นาที · ทุกครั้งที่ตื่น: มี worker ทำอยู่ ⇒ อ่านจอ `cmux read-screen` + mtime ของใบ แล้วตอบบรรทัดเดียว · worker ติด ⇒ `SendMessage` ให้เดินต่อ ไม่ใช่แค่รายงาน · ข้อยกเว้นเดียว: ข้อ พักนาฬิกาปลุก
- **พักนาฬิกาปลุก เมื่อทุกอย่างรอ first:** first เงียบไม่ได้แปลว่าไม่อยู่ · งานยังขยับ ⇒ ปลุกต่อตามปกติ
  - จด `ขยับล่าสุด` ลง `## นาฬิกาปลุก` ทุกครั้งที่มีของขยับ: commit ใหม่ · ไฟล์ใบเปลี่ยน · จอ worker เปลี่ยน · มีข้อความเข้า (first หรือ worker) · hermes ส่งงานหรือตัดสินเอง
  - heartbeat รอบที่ไม่มีอะไรขยับ ⇒ ตอบบรรทัดเดียว ไม่ยกคำถามเดิมซ้ำ
  - **ปิดเมื่อครบทุกข้อ:** ไม่มี worker ทำงาน · ส่งใบใหม่ไม่ได้ · ไม่มีข้อใน `§ ข้อที่รอ first` ที่ตัดสินเองได้ตามกฎ 1 ชั่วโมง · `ขยับล่าสุด` เกิน 2 ชม. ⇒ `CronDelete` · จด `cron: ปิด <เวลา>` · ส่งข้อความสุดท้ายข้อความเดียว `รอคุณ: <รายการที่ค้าง>` + บอกว่าปิดนาฬิกาแล้ว พิมพ์อะไรก็ได้ให้เดินต่อ · แล้วจบ turn โดยไม่มีตัวปลุก
  - ตื่นเพราะมีข้อความเข้า (first พิมพ์ หรือ worker ส่งมา) ตอน `cron: ปิด` ⇒ `CronCreate` ด้วย prompt เดิม · จด `cron: ทำงาน` · ทำต่อ
- **ctx 40%:** ผมอ่านเลขจากป้ายไม่ได้ ⇒ นับเอง
  ```
  f=$(ls ~/.claude/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl | head -1); tail -n 400 "$f" | jq -s '[.[]|select(.type=="assistant" and .message.usage)]|last|.message.usage|(.input_tokens+.cache_read_input_tokens+.cache_creation_input_tokens)'
  ```
  window = 1,000,000 token (เปลี่ยน model ⇒ ถาม first ใหม่) ⇒ 40% = 400,000 · นับตอนเริ่ม ทุกครั้งที่ปิดใบ และทุกครั้งที่ตื่นจาก heartbeat · จดค่าล่าสุดลง `hermes-wayfinder.md § ctx` · ถึง 40% ⇒ แจ้ง first ทันที `ctx ≈ X% — compact ไหม` · first เลือกเอง · auto-compact ปล่อยทำงาน
- **หลัง compact / session ใหม่:** session ใหม่ ⇒ ตรวจ model (ข้อ model) ก่อน · อ่าน `hermes-wayfinder.md` + `CronList` + `cmux tree` ก่อนทำอะไร · `cron: ปิด` ในบัญชี ⇒ ไม่ตั้ง cron ใหม่จนมีข้อความเข้า · เชื่อไฟล์ ไม่เชื่อความจำ
- **ใบเป็น planning:** ไม่สั่ง worker ทำโค้ด ไม่ทำเอกสารนอกแมป

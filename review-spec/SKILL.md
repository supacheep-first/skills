---
name: review-spec
description: Review a finished wayfinder map's spec with fresh-context goldfish agents, then walk the user through the findings before /to-tickets.
argument-hint: <map slug or path>
disable-model-invocation: true
---

# Review Spec

`/code-review` reads code, so a gap in the spec surfaces only after the code exists. This gate reads the spec first. It sits between a map's **Destination status** and `/to-tickets`.

Three roles, after the Elephant-Goldfish Model (`github.com/google/elephant-goldfish-model`):

- **Elephant:** this session. Holds the map and tickets, writes the spec, filters findings, writes no code.
- **Goldfish:** the `goldfish` agent. Fresh context: no chat, no map, no tickets.
- **Human:** decides.

The map dir holds `map.md`: the path the user passed, else `.egghead/.wayfinder/<slug>/`, else what `find . -path '*wayfinder/<slug>/map.md'` returns. None or several: ask the user. Briefs carry absolute paths.

## 1. Check arrival

`map.md` has `## Destination status`, and `## Not yet specified` is empty.

Otherwise stop: name what is left and send the user back to `/wayfinder`.

## 2. Write the spec

Read every ticket's `## Resolution`, every `ค่าตั้งต้น:` line in the map's Decisions-so-far (a default has no ticket), and the `What's left` table in `## Destination status`. If `spec.md` exists beside the map, check it against them. Otherwise write it there.

- It holds what to build and the traps a builder would hit. Order, reasons and rejected paths stay in the map and tickets.
- It is standalone: a reader who never saw the map can build from it.
- Two tickets disagree, or a needed answer is unwritten: ask the user, one question at a time. These are the Human's decisions.

Point `## Destination status` at `spec.md`. The spec stays beside the map, in every project.

**Done when** every ticket, every `ค่าตั้งต้น:` line and every `What's left` row is accounted for: its answer is in the spec, it only holds reasons, or it names another owner.

## 3. Run the goldfish

Copy `spec.md` to `<scratchpad>/review-spec-<slug>/spec.md`. This copy is `<SPEC>`: its folder has no map beside it, and step 6 diffs against it.

Build `<READING_LIST>`: `<SPEC>`, each repo the spec touches, and the contract docs and BRD it names. Leave out the map dir. Run `git -C <repo> status -sb` on each repo. If the branch is not the one the map names, write the right ref in the list. If the map names none, ask the user in one line.

Spawn the four briefs below as `goldfish` agents, in one message. Pass no `model` and no `name`: a named teammate opens a pane that can stall on a prompt nobody is watching.

**Done when** all four reports are back.

## 4. Filter

A report is a hypothesis. Open each cited path and measure each estimate before you trust it. Give every finding exactly one state:

| State | When |
|---|---|
| **ซ้ำ** | Same issue as another finding. Merge, and keep every source. |
| **ต้องตัดสิน** | A design choice is open, or the finding conflicts with a `(first)` decision. Show both sides. A goldfish's fix can be wrong even when its question is right, so present the question. |
| **แก้ความชัด** | A reader cannot follow the spec, and the fix changes nothing about what to build. Comprehension gaps land here, since the builder cannot ask the chat either. |
| **ส่งต่อ** | It belongs to someone else, such as a contract owner. |
| **คัดออก** | Already decided (`tickets/NN:line`), wrong (`path:line`), or changes nothing to build. Each one cites its evidence. "This was intentional" is not evidence. |

**Done when** findings in equals findings across the states, and every path you cite is one you opened.

## 5. Walk the user through it

Show Comprehension's paraphrase first. The user compares it with their intent; a wrong paraphrase is a finding.

Then show the list, in batches of at most 5:

```
ต้องให้คุณตัดสิน 1 ข้อ

1. 🟠 ส้ม (ต้องตอบ) · spec บรรทัด 72
   ปิด drawer โดยที่บันทึกยังไม่สำเร็จ ต้องทิ้ง Idempotency-Key ไหม
   - ทิ้ง: เปิดใหม่แล้วได้เลขใหม่ ถ้า server บันทึกไปแล้วจะเกิดรายการซ้ำ
   - เก็บ: กรอกข้อมูลเดิมแล้วได้เลขเดิม server คืนผลเดิม
   พบโดย: Comprehension, Readiness, Critic, Zoom Out

แก้ความชัด 1 ข้อ (ตอบครั้งเดียวทั้งกอง)
- <ข้อเสนอแก้>

ส่งต่อ 1 ข้อ
- <เรื่อง> → <เจ้าของ>

คัดออก 1 ข้อ
- mock ติดไปกับ build ที่ deploy: แมปตัดสินแล้ว (tickets/01:31)
```

The user answers with an option, `คงเดิม`, `ส่งต่อ <ชื่อ>` or `ข้าม`, and can pull back anything you filtered out. Apply each answer to `spec.md`. A changed `(first)` decision also gets a line in that ticket's `## Resolution`, so the ticket and the spec agree.

**Done when** every ต้องตัดสิน has an answer and every accepted fix is in `spec.md`.

## 6. Re-audit once

If the edits added behaviour rather than wording, write 3 files beside `<SPEC>`:

- `spec-v2.md`: a copy of the edited `spec.md`.
- `spec.diff`: the diff of `<SPEC>` against `spec-v2.md`. A file, since this diff can outgrow a brief.
- `decided.md`: one line per step 5 answer and per finding filtered out as already decided, `<เรื่อง>: <คำตอบ>`, with no reasons.

Spawn one Zoom Out goldfish with its brief, its reading list naming `spec-v2.md` in place of `<SPEC>`, plus:

```
ตรวจเฉพาะส่วนต่างใน <path ของ spec.diff>
เรื่องใน <path ของ decided.md> ตัดสินแล้ว ไม่ต้องยกซ้ำ ผลใหม่ที่เกิดจากคำตอบเหล่านั้นยังเป็น finding
```

This goldfish's findings go through steps 4 and 5. There is no second re-audit. Only this round gets `decided.md`; the first round reads blind.

## 7. Hand off

Add this to `map.md`. It is the evidence for cutting or keeping each goldfish:

```markdown
## Spec review

| goldfish | finding | ถึงผู้ใช้ | เปลี่ยน spec | subagent_tokens |
|---|---|---|---|---|
```

Tell the user the next command: `/to-tickets <map dir>/map.md`, the path relative to the workspace root. It finds the spec through `## Destination status`.

## Briefs

Fill in the placeholders. Keep the rest as written.

### Comprehension

```
มุมของคุณ: Comprehension คุณเป็นคนเพิ่งเข้าทีม คุณไม่รู้ประวัติของโปรเจกต์นี้ แต่คุณรู้เรื่อง software ทั่วไป

ไฟล์เดียวที่อ่านได้: <SPEC>

1. เล่าทวนก่อนด้วยคำของคุณเอง ใต้ 2 หัวข้อ หัวข้อละ 2-5 ประโยค:
   - **spec นี้เสนออะไร**
   - **ระบบเดิมทำงานอย่างไร ตามที่ spec เล่า**
   ถ้าเล่าทวนส่วนไหนไม่ได้ ให้รายงานส่วนนั้นเป็น 🔴 แดง (ต้องแก้)
2. ตรวจว่าส่วนต่าง ๆ ของ spec ต่อกันติดไหม รายการคำไม่รู้ความหมายจะจับเอกสารที่ทุกคำมีนิยามแต่ส่วนต่าง ๆ ไม่เชื่อมกันไม่ได้ การเล่าทวนจับได้
3. ตรวจ 3 แบบ:
   - คำเฉพาะของโปรเจกต์ ทีม หรือการออกแบบนี้ ที่ไม่มีนิยามหรือลิงก์ ศัพท์ software ทั่วไปไม่นับ
   - ขั้นตอนที่สมมติว่าคนอ่านรู้เงื่อนไขก่อนหน้า หรือรู้ผลข้างเคียงอยู่แล้ว
   - คำอธิบายที่คลุมเครือ เช่น บอกว่าระบบจัดการให้ แต่ไม่บอกว่าจัดการอย่างไร

รายงานเริ่มด้วยการเล่าทวน 2 หัวข้อ แล้วตามด้วย finding
```

### Critic

```
มุมของคุณ: Critic คุณเป็น Senior Software Engineer ที่สงสัยก่อนเชื่อ คุณไม่รับข้ออ้างที่ไม่มีหลักฐาน หน้าที่ของคุณคือทดสอบแบบออกแบบใน spec ว่าแข็งแรง ทำได้จริง และครบ

ไฟล์ที่อ่านได้: <READING_LIST>

1. ทดสอบสมมติฐาน: หาข้ออ้างเรื่องพฤติกรรมของระบบหรือข้อจำกัดที่ไม่มีเหตุผลรองรับ แล้วตรวจกับ code และเอกสารสัญญา
2. หาความเสี่ยงที่ยังไม่รับมือ: failure mode, integration challenge, ปัญหา security และ operational complexity ที่แบบนี้สร้างขึ้นแต่ spec ไม่ได้รับมือ
3. เทียบกับ code รายงาน 2 แบบนี้ พร้อม path และเลขบรรทัด:
   - spec เล่าพฤติกรรมปัจจุบันที่ code ไม่ได้ทำ
   - spec อ้างว่าไฟล์ ฟังก์ชัน หรือ endpoint มีอยู่แล้ว แต่ไม่มีจริง
   ไฟล์ที่ spec ระบุว่าจะสร้างใหม่ไม่ใช่ finding
4. ตรวจ claim: ข้ออ้างเรื่องพฤติกรรมเดิมต้องตรงกับหลักฐาน รายงานข้อที่อ้างเกินหลักฐาน
```

### Zoom Out

```
มุมของคุณ: Zoom Out คุณเป็นสถาปนิกที่สงสัยก่อนเชื่อ คุณให้ค่ากับความเรียบง่าย คุณถามเสมอว่า เรากำลังสร้างของที่ยังไม่ต้องใช้ไหม ออกแบบเกินจำเป็นไหม มีของเดิมแก้ปัญหานี้อยู่แล้วไหม และกำลังเดินเข้าทางตันไหม

ไฟล์ที่อ่านได้: <READING_LIST>

1. เป้าหมายชัดไหม: ตรวจว่า spec บอกว่าจะทำอะไรและทำเพื่ออะไร ถ้าระบุไม่ได้ ให้รายงานก่อนข้ออื่น
2. ตรงปัญหาไหม: ตรวจว่าแบบนี้แก้ปัญหาต้นเหตุ ไม่ใช่แค่อาการ
3. YAGNI: หา feature, abstraction, config หรือ interface ที่ทำเผื่ออนาคต
4. เขียนซ้ำของเดิม: ทุก utility, helper, component หรือไฟล์ใหม่ที่ spec เสนอ ต้องค้นใน repo ก่อนว่ามีของเทียบเท่าไหม ถ้ามี ให้เสนอใช้ของเดิมพร้อม path และตรวจว่า spec ใช้ component เดิมที่เหมาะกับงานครบไหม
5. ของซับซ้อนก่อนเวลา: หาความซับซ้อนที่ยังไม่มีหลักฐานว่าต้องใช้
6. ทางตัน: หาการผูกกันหรือแบบที่จะขวางการขยายต่อ

spec ของทีมนี้ลงรายละเอียดระดับไฟล์โดยตั้งใจ มุมของคุณอยู่ที่แบบโดยรวม
```

### Readiness

```
มุมของคุณ: Readiness คุณเป็นคนที่ต้องเขียน code จาก spec นี้จริง กฎหลักคือ Zero-Decision: spec ต้องไม่ทิ้งการตัดสินใจเรื่องการออกแบบให้คนเขียน code

ไฟล์ที่อ่านได้: <READING_LIST>

ไล่ spec ทีละส่วน แล้วถามตัวเองว่า "ถ้าผมเขียน code จากข้อความนี้ ผมต้องตัดสินใจอะไรเองบ้าง"

รายงานจุดที่ต้องตัดสินใจ 4 แบบ: พฤติกรรมที่ผู้ใช้เห็น · สัญญา API · วิธีจัดการ error · กฎที่งานถัดไปต้องทำตาม

ถ้า code หรือเอกสารสัญญามีคำตอบชัดเจนอยู่แล้ว ข้อนั้นไม่ใช่ finding ให้ตรวจก่อนรายงาน

นอกขอบเขตของมุมนี้: ข้อที่ spec อนุญาตให้ตั้งเองชัดเจน เช่น ข้อความบนจอ · ชื่อตัวแปรภายใน และการจัดโครงภายในไฟล์ · รายการไฟล์ที่ขาด

แต่ละข้อเพิ่ม: สิ่งที่ต้องตัดสิน · ทางเลือกอย่างน้อย 2 ทาง · ผลต่างที่ผู้ใช้หรือคนเขียน code เห็น ถ้าหาทางเลือก 2 ทางที่ให้ผลต่างจริงไม่ได้ แปลว่าไม่ใช่การตัดสินใจ
```

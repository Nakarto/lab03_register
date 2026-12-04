# Lab L3 · answers.md (TH)

ชื่อ-สกุล: นายพัฒน์ธนิน ปลอดขาว
รหัสนักศึกษา: 67113514
ลิงก์ repo: https://github.com/Nakarto/lab03_register

## Q1 · Requirement → โค้ด
เลือก **AC3** (Student ID) บรรทัดที่ทำให้ผ่านอยู่ใน `validateStudentId()` ของ `lib/validators.dart`
- บรรทัด 19 `if (!RegExp(r'^\d+$').hasMatch(text)) return 'Digits only';` ทำให้ "66a2345" ได้ "Digits only"
- บรรทัด 20 `if (text.length < 7 || text.length > 10) return 'Must be 7–10 digits';` ทำให้ "661234" (6 หลัก) ได้ "Must be 7–10 digits"

test ที่ตรวจ: ใน `test/validators_test.dart` คือ `AC3: student ID with a letter is Digits only` กับ `AC3: 6 and 11 digits are rejected, 7 and 10 are OK` และใน `test/register_page_test.dart` คือ widget test `AC3: student ID errors` (ตรงกับแถว AC3 สองแถวในตารางด้านล่าง)

ถ้า requirement เปลี่ยนเป็น "รหัส 8 หลักพอดี" แก้บรรทัด 20 เป็น `if (text.length != 8) return 'Must be 8 digits';` แล้วต้องแก้ test ด้วย คือข้อความที่คาดหวัง และค่าที่ใช้ทดสอบ (7 กับ 9 ต้องไม่ผ่าน 8 ผ่าน) รวมถึงรหัสตัวอย่าง "6612345" ใน widget test ที่มีแค่ 7 หลัก ต้องเปลี่ยนเป็นรหัส 8 หลัก

## Q2 · Event flow
1. กด Register → `FilledButton` เรียก `onPressed: _register` (main.dart บรรทัด 91)
2. `_register()` เรียก `_formKey.currentState!.validate()` (บรรทัด 46) ซึ่ง Form จะเรียก validator ของทั้ง 4 ช่อง (`validateName`, `validateStudentId`, `validateEmail`, `validateYear`)
3. ถ้ามีช่องไหนคืนข้อความ error, `validate()` ได้ false ข้อความแดงขึ้นใต้ช่องนั้น แล้ว `return` ออกเลย ไม่นับ ไม่มี SnackBar
4. ถ้าผ่านหมด อ่าน name กับ id แบบ `.trim()` (บรรทัด 47–48)
5. `setState(() => _count++)` (บรรทัด 49) เพิ่มตัวนับแล้วสั่งให้ Flutter build ใหม่
6. `ScaffoldMessenger.of(context).showSnackBar(...)` (บรรทัด 50) โชว์ "Registered: Nok (6612345)"
7. วน `c.clear()` ล้างทั้ง 4 ช่อง (บรรทัด 53–55)
8. frame ถัดไป `build()` รันใหม่ `Text('Registered: $_count')` เลยเห็นตัวเลขใหม่ และ SnackBar เลื่อนขึ้นมาจากล่างจอ

`_count` เป็นข้อมูลใน State ที่ `build()` เอาไปแสดง ถ้าแก้ค่าโดยไม่ผ่าน `setState` ตัวแปรจะเปลี่ยนจริง แต่ Flutter ไม่รู้ว่าต้อง build ใหม่ จอก็จะยังโชว์เลขเก่า ส่วน SnackBar ไม่ได้เป็นส่วนหนึ่งของ `build()` ของเรา `showSnackBar` เป็นคำสั่งให้ `ScaffoldMessenger` จัดการแสดงเองและวาดใหม่เอง เลยไม่ต้องอยู่ใน `setState` (ส่วน `clear()` ของ controller ก็แจ้ง TextFormField ให้อัปเดตเองเหมือนกัน)

## Q3 · ลำดับการตรวจและค่าขอบ
`validateStudentId` ตรวจ ว่าง → ตัวเลข → ความยาว เพราะแต่ละขั้นต้องผ่านขั้นก่อนหน้ามาแล้วถึงจะมีความหมาย ถ้าช่องว่างก็ควรบอกว่า "Required" ไม่ใช่ "Must be 7–10 digits" ส่วนถ้ามีตัวอักษรอย่าง "66a2345" (ยาว 7 พอดี) แล้วไปเช็กความยาวก่อน มันจะผ่านความยาวไป ต้องบอกว่า "Digits only" ก่อน ผู้ใช้จะได้รู้ว่าปัญหาจริงคืออะไร และคืนข้อความเดียวที่ชัดที่สุดต่อครั้ง

ค่าขอบที่ทดสอบ
- Year: **0 กับ 1** และ **8 กับ 9** เพราะช่วงคือ 1–8 ขอบล่างอยู่ระหว่าง 0 (ไม่ผ่าน) กับ 1 (ผ่าน) ขอบบนอยู่ระหว่าง 8 (ผ่าน) กับ 9 (ไม่ผ่าน) ถ้าเขียน `<` กับ `<=` สลับกันจะพังตรงขอบพวกนี้พอดี ผลจริง 0 กับ 9 ได้ "Must be 1–8" ส่วน 1 กับ 8 ผ่าน
- Student ID: **661234 (6 หลัก)** กับ **6612345 (7 หลัก)** เพราะเป็นตัวที่อยู่สองฝั่งของขอบล่าง 7 หลัก (6 ไม่ผ่าน 7 ผ่าน) และใน unit test ยังเช็กขอบบนด้วยคือ 6612345678 (10 หลัก ผ่าน) กับ 66123456789 (11 หลัก ไม่ผ่าน)

## ตารางทดสอบ

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| AC1 | ทุกช่องว่าง กด Register | “Required” 4 ช่อง ไม่มี SnackBar | “Required” แดงใต้ทั้ง 4 ช่อง ไม่มี SnackBar ตัวนับยัง “Registered: 0” |
| AC2 | Name “  Nok  ” ช่องอื่นถูก | SnackBar “Registered: Nok (6612345)” | SnackBar “Registered: Nok (6612345)” ไม่มีช่องว่างหน้า-หลังชื่อ (ภาพ S2) |
| AC3 | Student ID “66a2345” | “Digits only” | “Digits only” ใต้ Student ID ไม่มี SnackBar ตัวนับ 0 |
| AC3 | Student ID “661234” (6 หลัก) | “Must be 7–10 digits” | “Must be 7–10 digits” ใต้ Student ID ไม่มี SnackBar |
| AC4 | Email “nok@mail” | “Invalid email” | “Invalid email” ใต้ Email ไม่มี SnackBar |
| AC5 | Year 0 แล้ว 9 | “Must be 1–8” ทั้งสองค่า | ทั้ง 0 และ 9 ได้ “Must be 1–8” ไม่มี SnackBar |
| AC5 | Year 1 แล้ว 8 | ผ่าน ไม่มี error | ทั้ง 1 และ 8 ผ่าน ขึ้น SnackBar “Registered: Nok (6612345)” ตัวนับเป็น 1 |
| AC6 | กรอกถูกทุกช่อง กด Register | SnackBar ช่องว่างหมด “Registered: 1” | ขึ้น SnackBar ทั้ง 4 ช่องถูกล้างว่าง ตัวนับ “Registered: 1” (ภาพ S2) |
| Automated | `flutter test` | “All tests passed!” | `00:01 +13: All tests passed!` (13 tests) |

หมายเหตุ: ทดสอบด้วยมือบนแอปเวอร์ชันเว็บ (`flutter build web`) เปิดใน Chrome ขนาดจอ 400×780 แต่ละแถวเริ่มจากเปิดหน้าใหม่ (ตัวนับเริ่มที่ 0) ภาพ S1 ถ่ายหลัง Step 4 ด้วยค่า Name “Nok”, ID “66a2345”, Email “nok@mail”, Year “9” เลยเห็น error 3 ช่อง

## การใช้ AI
ใช้ Claude Code (Claude Opus 5.5) ช่วยเขียนโค้ด Step 1–5 ตามสไลด์ (validator 4 ตัว, หน้าฟอร์ม, `_register()`) รัน `flutter test` รันทดสอบ AC1–AC6 บนแอปเว็บแล้วถ่ายภาพ S1/S2 และช่วยสรุปผลลัพธ์ลงตารางกับร่างคำตอบในไฟล์นี้ ผมอ่านทวนและเช็กผลเองก่อนส่ง

---

# Lab L3 · answers.md (EN)

Name: นายพัฒน์ธนิน ปลอดขาว
Student ID: 67113514
Repo link: https://github.com/Nakarto/lab03_register

## Q1 · Requirement → code
I picked **AC3** (Student ID). It is met in `validateStudentId()` in `lib/validators.dart`:
- line 19 `if (!RegExp(r'^\d+$').hasMatch(text)) return 'Digits only';` turns "66a2345" into "Digits only"
- line 20 `if (text.length < 7 || text.length > 10) return 'Must be 7–10 digits';` turns "661234" (6 digits) into "Must be 7–10 digits"

Tests that check it: `AC3: student ID with a letter is Digits only` and `AC3: 6 and 11 digits are rejected, 7 and 10 are OK` in `test/validators_test.dart`, and the widget test `AC3: student ID errors` in `test/register_page_test.dart` (the two AC3 rows in the table below).

If the requirement became "exactly 8 digits", I would change line 20 to `if (text.length != 8) return 'Must be 8 digits';` and update the tests: the expected message, the boundary values (7 and 9 rejected, 8 accepted), and the 7-digit sample ID "6612345" used in the widget tests.

## Q2 · Event flow
1. Tap Register → the `FilledButton` calls `onPressed: _register` (main.dart line 91).
2. `_register()` calls `_formKey.currentState!.validate()` (line 46); the Form runs all four validators.
3. If any validator returns a message, `validate()` is false, the red text appears under that field and `_register()` returns: no count, no SnackBar.
4. Otherwise it reads the trimmed name and id (lines 47–48).
5. `setState(() => _count++)` (line 49) bumps the counter and marks the State dirty.
6. `ScaffoldMessenger.of(context).showSnackBar(...)` (line 50) shows "Registered: Nok (6612345)".
7. The loop calls `c.clear()` on all four controllers (lines 53–55).
8. On the next frame `build()` runs again, `Text('Registered: $_count')` shows the new number, and the SnackBar slides in.

`_count` is State data that `build()` displays. Changing it without `setState` changes the variable but never tells Flutter to rebuild, so the screen keeps the old number. The SnackBar is not part of our `build()`: `showSnackBar` hands it to the `ScaffoldMessenger`, which schedules its own redraw, so it needs no `setState` (the controllers' `clear()` notifies the text fields the same way).

## Q3 · Order of checks and boundaries
Each check only makes sense once the previous one passed. An empty field should say "Required", not "Must be 7–10 digits". "66a2345" is exactly 7 characters, so checking length first would let it pass; checking digits first gives "Digits only", the real problem. One clear message at a time.

Boundaries I tested:
- Year: **0 / 1** and **8 / 9**: the range is 1–8, so each edge has one side that fails and one that passes; swapping `<` and `<=` would break exactly there. Real result: 0 and 9 give "Must be 1–8", 1 and 8 are accepted.
- Student ID: **661234 (6 digits)** and **6612345 (7 digits)**: the two sides of the lower edge. The unit tests also check the upper edge, 6612345678 (10, OK) and 66123456789 (11, rejected).

## Test table

| Type | Input or action | Expected | Actual |
|---|---|---|---|
| AC1 | all fields empty, tap Register | “Required” ×4, no SnackBar | “Required” under all 4 fields, no SnackBar, still “Registered: 0” |
| AC2 | Name “  Nok  ”, the rest valid | SnackBar “Registered: Nok (6612345)” | SnackBar “Registered: Nok (6612345)”, name trimmed (S2) |
| AC3 | Student ID “66a2345” | “Digits only” | “Digits only” under Student ID, no SnackBar, count 0 |
| AC3 | Student ID “661234” (6 digits) | “Must be 7–10 digits” | “Must be 7–10 digits” under Student ID, no SnackBar |
| AC4 | Email “nok@mail” | “Invalid email” | “Invalid email” under Email, no SnackBar |
| AC5 | Year 0, then 9 | “Must be 1–8” for both | both 0 and 9 show “Must be 1–8”, no SnackBar |
| AC5 | Year 1, then 8 | accepted, no error | both accepted: SnackBar “Registered: Nok (6612345)”, count 1 |
| AC6 | all fields valid, tap Register | SnackBar, fields empty, “Registered: 1” | SnackBar shown, all 4 fields cleared, “Registered: 1” (S2) |
| Automated | `flutter test` | “All tests passed!” | `00:01 +13: All tests passed!` (13 tests) |

Note: the manual rows were run on the web build (`flutter build web`) in Chrome at 400×780, each row starting from a fresh page (count 0). S1 was taken after Step 4 with Name “Nok”, ID “66a2345”, Email “nok@mail”, Year “9”, so 3 fields show errors.

## AI use
I used Claude Code (Claude Opus 5.5) to write the code for Steps 1–5 from the slides (the four validators, the form screen, `_register()`), run `flutter test`, run AC1–AC6 on the web app and capture S1/S2, and to summarise the results into the table and draft these answers. I read everything through and checked the results myself before handing in.

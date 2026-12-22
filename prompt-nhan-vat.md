# Ca Đêm 24/7 — Prompt nhân vật

Mỗi nhân vật có **hai bản prompt**:
- **3D:** để làm ảnh tham chiếu cho API tạo model 3D. Dáng A-pose chính diện, không đạo cụ, phong cách 3D render sạch, nền xám trơn.
- **Pixel 2D:** để làm sprite cho game pixel. Có đạo cụ và tư thế riêng.

Cách dùng: dán **Tiền tố** vào đầu, rồi dán prompt của nhân vật ngay sau.

---

## Tiền tố 3D (dán vào đầu mọi prompt 3D)

```
Character reference sheet for 3D modeling, single character, full body, front view, orthographic camera, A-pose with arms slightly away from the body and palms facing inward, feet shoulder-width apart, neutral expression, plain flat light-grey background, soft even studio lighting, no shadows, no props, nothing in the hands, no text. Stylized semi-realistic 3D render look, clean silhouette, clearly readable face, hands with five separated fingers.
```

**Hai góc còn lại:** đổi `front view` thành `left side view` rồi `back view`, đính kèm ảnh góc trước và thêm câu này vào cuối:

```
Same character, same face, hair, outfit, proportions and colours as the attached reference, only the camera angle changes.
```

## Tiền tố Pixel 2D (dán vào đầu mọi prompt pixel)

```
Pixel art character sprite, 64x96 pixel style, side-on view for a 2D game, limited 24-colour palette, hard pixel edges, no anti-aliasing, subtle dithering, single character centered, plain flat magenta background (#FF00FF) for easy cutout, American roadside gas station at midnight mood, slightly unsettling.
```

---

## 1. Nhân viên ca đêm (người chơi)

**3D**
```
A tired young American gas station clerk, early 20s, messy short black hair, dark circles under the eyes, wearing a faded red polo shirt with mustard-yellow collar and sleeve trims, a small blank name tag on the chest, dark navy jeans, worn grey sneakers.
```
**Pixel 2D**
```
A tired young part-time gas station clerk, early 20s, faded red-and-yellow store polo shirt with a name tag, dark jeans, worn sneakers, messy hair, dark circles under the eyes, standing behind a counter pose, one hand resting on a cash register, weary but alert expression.
```

## 2. Khách thật: tài xế xe tải

**3D**
```
A friendly middle-aged American trucker, heavy build, plaid flannel shirt, jeans, work boots, trucker cap, thick beard, tired but kind face.
```
**Pixel 2D**
```
A friendly middle-aged trucker, heavy build, plaid flannel shirt, trucker cap, thick beard, travel coffee mug in hand, relaxed slouched posture, tired but kind face.
```

## 3. Khách thật: cô gái đi làm về

**3D**
```
A young woman in a hospital nurse scrub top and a puffy jacket, comfortable trousers, white sneakers, hair in a messy bun, exhausted but warm smile, ordinary human proportions.
```
**Pixel 2D**
```
A young woman in a hospital nurse scrub top and a puffy jacket, hair in a messy bun, holding a plastic basket with instant noodles, exhausted smile, ordinary human proportions.
```

## 4. Khách thật: ông già kỳ quặc

**3D**
```
An elderly man in a long coat and slippers, wild white hair, cheerful oblivious face, completely normal human anatomy.
```
**Pixel 2D**
```
An elderly man in a long coat and slippers, holding a live turkey under one arm, wild white hair, cheerful oblivious face, completely normal human anatomy.
```

## 5. Khách thật: cậu bé nửa đêm

**3D**
```
A small kid around 9 years old in pajamas and an oversized hoodie, bare ankles with slippers, sleepy eyes, shy expression, child proportions.
```
**Pixel 2D**
```
A small kid around 9 in pajamas and an oversized hoodie, holding coins in an open palm, sleepy eyes, looking up shyly.
```

## 6. Con chó đi lạc (vô hại, thật)

**3D** (đổi hướng: nhìn ngang, đứng bằng 4 chân)
```
Character reference sheet for 3D modeling, single animal, full body, side view, standing on four legs, orthographic camera, plain flat light-grey background, soft even studio lighting, no shadows, no props, no text. A scruffy stray dog, mixed breed, short dull fur, collar with a small tag, ears relaxed, friendly eyes, normal dog proportions. Stylized semi-realistic 3D render look, clean silhouette.
```
**Pixel 2D**
```
A scruffy stray dog, mixed breed, collar with a tag, wagging tail, tongue out, friendly eyes, normal dog proportions, side view.
```

---

## 7. Mặt Nạ ("khách" giả dạng)

**3D**
```
A person in a plain grey hoodie with the hood up, a surgical face mask, dark trousers and sneakers, looks ordinary at first glance but the eyes are slightly too wide and unblinking, subtle uncanny wrongness.
```
**Pixel 2D**
```
A customer in a gray hoodie and a surgical face mask, hood up, hands deep in pockets, looks completely ordinary at first glance but the eyes are too wide and unblinking, the shadow under him falls in the wrong direction, subtle uncanny wrongness.
```

## 8. Khách cười quá rộng

**3D**
```
A tall man in a neat business suit and tie, dress shoes, smile stretched slightly too wide across the face, arms a little too long, perfectly still posture, uncanny valley, mostly normal-looking.
```
**Pixel 2D**
```
A tall man in a business suit and neat tie, smile stretched slightly too wide across the face, arms a little too long, standing perfectly still, holding a single bag of salt, uncanny valley, mostly normal-looking.
```

## 9. Gã Xếp Hàng

**3D**
```
A pale man in a beige raincoat, stiff posture, face smooth and flat like a mannequin, head tilted slightly, eerie and patient expression.
```
**Pixel 2D**
```
A pale man in a beige raincoat standing stiffly in a queue pose, face blurred and flat like a mannequin, holding a shopping basket with ten identical items, head tilted slightly, eerie and patient.
```

## 10. Khách câm ở cột bơm

**3D**
```
A person in a dark cap and a long dark coat, face hidden in deep shadow under the cap, silent and unnaturally still posture.
```
**Pixel 2D**
```
A person in a dark cap and a long coat standing next to an old car at a gas pump, face hidden in shadow, one hand raised holding up three fingers, silent and unnaturally still, headlights off.
```

---

## 11. Cao Loa (quái cao có loa)

**3D**
```
A towering unnaturally tall thin humanoid, nearly twice normal height, long stretched limbs, wearing a ragged janitor-style uniform, the head is a rusted metal loudspeaker horn fused onto a long neck, small red light on the speaker, a cable hanging from its back, menacing silhouette.
```
**Pixel 2D**
```
A towering unnaturally tall thin humanoid, nearly twice normal height, long stretched limbs, wearing a ragged janitor-style uniform, head replaced by a rusted metal loudspeaker horn on a pole-like neck, small red light on the speaker, cable dangling from its back, standing still, menacing silhouette.
```

## 12. Ông Bơm

**3D** (bỏ cột bơm, giữ vòi như một phần cơ thể)
```
A hunched human-shaped figure with grey rubbery skin and no face, a thick black fuel hose coiled around one arm and ending in a fuel nozzle that is fused into the clenched hand, creepy.
```
**Pixel 2D**
```
A hunched human-shaped figure fused with a gas pump hose, nozzle held in a clenched hand and hose coiled around the arm, grey rubbery skin, no car nearby, faceless, standing very close to a fuel pump, creepy.
```

## 13. Bóng Cuối Hàng

> Lưu ý: nhân vật này là bóng phẳng, không hợp làm 3D. Nên dùng bản pixel 2D hoặc làm hiệu ứng trong game. Bản 3D dưới đây chỉ để thử.

**3D**
```
A tall humanoid figure made of matte black smooth featureless material with no face, long thin fingers, slender proportions, like a living shadow with a faint pale outline.
```
**Pixel 2D**
```
A flat black humanoid shadow shape with a faint white outline, no face, long thin fingers, standing tall at the very end of an aisle, mostly invisible against dark background, only the outline readable.
```

## 14. Kẻ Mượn Giọng

**3D**
```
A thin figure in a retro telephone-operator outfit, head tilted at an angle, mouth replaced by a dangling coiled rotary-telephone cord, pale skin, unsettling calm expression.
```
**Pixel 2D**
```
A thin figure in a retro telephone-operator outfit, head tilted at an angle, mouth replaced by a dangling old rotary telephone cord, holding a landline handset to where an ear should be, pale skin, unsettling calm pose.
```

## 15. Chủ tiệm (xuất hiện qua điện thoại và giấy nhắn)

**3D**
```
A stern middle-aged American store owner, grey moustache, button-up shirt with rolled sleeves, dark trousers, authoritative expression.
```
**Pixel 2D**
```
A stern middle-aged store owner, gray moustache, button-up shirt with rolled sleeves, arms crossed, authoritative pose, half in shadow, written-note style portrait.
```

---

## Mẹo

- **Giữ nhân vật nhất quán:** dùng cùng một cuộc chat, đính kèm ảnh nhân vật trước làm tham chiếu để giữ cùng bảng màu.
- **Ra đạo cụ ngoài ý muốn (3D):** thêm `empty hands, no objects anywhere in the image`.
- **Không đúng A-pose (3D):** thêm `arms straight down at about 30 degrees from the body, not touching the torso`.
- **Nhiều khung hình (pixel):** thêm `show two animation frames side by side: idle pose and walking pose`.
- **Nền cắt rời (pixel):** nếu Gemini tự thêm nền khác, ghi rõ `no background shadows, no ground line`.

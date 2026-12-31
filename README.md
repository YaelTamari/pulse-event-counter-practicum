# Pulse / Event Counter Verification

פרויקט פרקטיקום ב-SystemVerilog, בצוות של 4.

הרכיב הנבדק הוא מונה אירועים בן 16 ביט: כל פולס ב-`event_in` מקדם את המונה, וכשמגיעים ל-`threshold` עולה הפסיקה `irq`. יש מצבי saturate, ‏wrap ו-auto-clear.

## מבנה התיקיות

```text
rtl/       design
tb/        testbench
tb/sva/    assertions
tb/cov/    functional coverage
tests/     one file per scenario
sim/       run scripts
docs/      spec decisions, bug log
```

## עבודה עם Git

- ענף לכל משימה: `feature/<task-id>-<name>`, ולתיקון באג `fix/<name>`.
- הודעת commit מתחילה במזהה המשימה, למשל `A2: add folder structure`.
- אין push ישיר ל-`main`.
- כל שינוי נכנס דרך Pull Request עם `Closes #N`, ואחרי אישור של חברת צוות אחרת.
- מי לקחה משימה ומה הסטטוס: רק ב-GitHub Issues ובלוח GitHub Projects.

## הצוות

תרגיל PR ראשון: כל אחת מוסיפה את שמה בענף משלה.

- 
- Noa Galer
- 
- 

## החלטות אפיון

[docs/spec_decisions.md](docs/spec_decisions.md)

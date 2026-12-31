# החלטות אפיון

מקור האמת של הצוות. לכל שאלה כותבות תשובה של המנחה, או החלטת הצוות (מסומנת `ASSUMPTION`), ואת התאריך.

## Q1. שעון ואיפוס

`clk` ו-reset לא מופיעים בממשק. ה-reset סינכרוני? פעיל ב-0 או ב-1?

- **תשובה / ASSUMPTION:** תשובת המנחה (חיה ינקלביץ): זה לא משנה (כיוון שזה לא פרויקט שהולך לייצור — בד"כ לכל לקוח יש את המדיניות שלו). מה שהצוות מחליט זה בסדר, רק לשמור על אחידות ועל שמות מתאימים (לדוגמה: reset פעיל בנמוך נקרא בד"כ `rst_n` / negative reset או בשם דומה).
  - **החלטת הצוות:** `rst_n`, איפוס סינכרוני, פעיל בנמוך. באיפוס: `count_value=0`, `irq=0`. איפוס גובר על `event_in`.
- **תאריך:** 2026-12-31

## Q2. אות clear

אין כניסת clear. איך מנקים את המונה ואת הפסיקה, והאם זה אותו אות?

- **תשובה / ASSUMPTION:** תשובת המנחה (חיה ינקלביץ): אין צורך בכניסת `clear` חיצונית.
  - **ניקוי מונה:** מתבצע רק באחד משלושת המצבים הבאים: `reset`, במצב `wrap mode` כאשר המונה מגיע לערך המקסימלי (`65535`), או במצב `auto-clear` כאשר המונה מגיע ל-`threshold`.
  - **ניקוי פסיקה (`irq`):** אינו דורש אות `clear` חיצוני (ראה פירוט ב-Q3).
  - `ASSUMPTION` (החלטת הצוות): התרחיש "clear during counting" בסעיף 6 נבדק כ-reset באמצע ספירה וכ-auto-clear (ממתין לאישור המנחה).
- **תאריך:** 2026-12-31

## Q3. התנהגות irq

פולס של מחזור אחד או נשאר גבוה? אם נשאר, מה מוריד אותו?

- **תשובה / ASSUMPTION:** תשובת המנחה (חיה ינקלביץ): האינטרפט (`irq`) הוא **פולס (PULSE)** שעולה למחזור שעון אחד (`one clock cycle`) מתי שהמונה מגיע ל-`threshold`.
- **תאריך:** 2026-12-31

## Q4. threshold=0

האם `irq` עולה ב-reset, ביציאה ממנו או רק אחרי אירוע? ומה עם auto-clear?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): `irq` עולה רק כאשר אירוע מביא את המונה לערך הסף. לכן עם `threshold=0` אין פולס ב-reset או אחריו, אלא רק כשהמונה חוזר ל-0 ב-wrap.
- **תאריך:** 2026-12-31

## Q5. תזמון / latency

`count_value` ו-`irq` מתעדכנים בעליית השעון של האירוע או מחזור אחריה?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): `count_value` ו-`irq` מתעדכנים יחד באותה עליית שעון שבה נדגם `event_in=1` (יציאות רשומות).
- **תאריך:** 2026-12-31

## Q6. Auto-clear

האם רואים את ערך הסף ב-`count_value` לפני האיפוס?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): לא. באותה עליית שעון `irq=1` והמונה עובר ישר ל-0.
- **תאריך:** 2026-12-31

## Q7. פולסים רצופים

`event_in` גבוה שני מחזורים רצופים: אלה שני אירועים?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): כן. כל עליית שעון שבה `event_in=1` היא אירוע. שני מחזורים רצופים הם שני אירועים.
- **תאריך:** 2026-12-31

## Q8. RTL וכלים

מקבלות RTL מוכן או כותבות? איזה סימולטור? נדרש UVM?

- **תשובה / ASSUMPTION:** הצוות כותב את ה-RTL בעצמו ובודק אותו (זה חלק מהפרויקט). לגבי הסימולטור — כבר נמסר ע"י המנחה.
- **תאריך:** 2026-12-31

## Q9. תוצרים ודדליין

מה מגישים, ועד מתי?

- **תשובה / ASSUMPTION:** 
- **תאריך:** 

## Q10. התנגשות clear ו-event_in

שניהם באותו מחזור: מי גובר?

- **תשובה / ASSUMPTION:** לא רלוונטי — לפי תשובת המנחה (חיה ינקלביץ) ב-Q2, אין פורט `clear` חיצוני.
- **תאריך:** 2026-12-31

## Q11. cfg_auto_clear עם cfg_saturate

מה ההתנהגות כששניהם דולקים?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): auto-clear פועל כשמגיעים לסף, ו-saturate פועל ב-`65535`. כשהסף הוא `65535` ושניהם דולקים, auto-clear גובר והמונה מתאפס.
- **תאריך:** 2026-12-31

## Q12. שינוי threshold תוך כדי ספירה

ובמיוחד לערך נמוך מהמונה הנוכחי: מה קורה?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): אין השפעה מיידית. ההשוואה נעשית רק בעת אירוע, מול הסף באותה עליית שעון. אם הסף ירד מתחת למונה, לא יהיה פולס עד שהמונה יגיע אליו שוב (ב-saturate: רק אחרי reset).
- **תאריך:** 2026-12-31

## Q13. חזרה לסף ב-wrap

בלי auto-clear, האם `irq` עולה שוב כשהמונה חוזר לסף?

- **תשובה / ASSUMPTION:** `ASSUMPTION` (החלטת הצוות): כן. בכל פעם שאירוע מביא את המונה לסף. ב-saturate, כשהמונה תקוע ב-`65535`, אין פולסים נוספים.
- **תאריך:** 2026-12-31

---

# חוזים בין החלקים (A3)

## RTL (B5)

קובץ `rtl/pulse_counter.sv`:

```systemverilog
module pulse_counter (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        event_in,
  input  logic [15:0] threshold,
  input  logic        cfg_saturate,
  input  logic        cfg_auto_clear,
  output logic        irq,
  output logic [15:0] count_value
);
```

## חתימות (כל אחת ממלאת את הגוף בקובץ שלה)

```systemverilog
// tb/ref_model.sv (B1)
class ref_model;
  function void step(input counter_tr_t tr,
                     output logic [15:0] exp_count, output logic exp_irq);
endclass

// tb/driver.sv (B2)
class driver;
  virtual counter_if vif;
  function new(virtual counter_if vif);
  task reset();
  task configure(logic [15:0] threshold, logic saturate, logic auto_clear);
  task pulse();          // one event
  task burst(int n);     // n back-to-back events
  task idle(int n);      // n cycles without events
endclass

// tb/monitor.sv (B3)
class monitor;
  function new(virtual counter_if vif, mailbox #(counter_tr_t) mbx);
  task run();            // sends one transaction every clock cycle
endclass

// tb/scoreboard.sv (B4) - owns the ref_model
class scoreboard;
  int errors;
  function new(mailbox #(counter_tr_t) mbx);
  task run();
  function void report(string test_name);
endclass
```

## תזמון

- שעון: מחזור של 10ns.
- כל הכניסות מאותחלות בזמן 0 (`rst_n=0`, `event_in=0`, `threshold=0`, `cfg_saturate=0`, `cfg_auto_clear=0`), כדי שלא יידגם `X` בעליית השעון הראשונה.
- ה-driver משנה כניסות רק ב-`negedge clk`.
- ה-monitor מחכה ל-`posedge clk`, ואז `#1`, ודוגם את כל האותות.
- ה-monitor שולח transaction בכל מחזור, גם בלי אירוע, כדי לבדוק שהפולס יורד.

## חיבור בלי לערוך קבצים של אחרות

- `sim/files.f` כולל את: `counter_pkg.sv`, `counter_if.sv`, `pulse_counter.sv`, קובצי ה-sva וה-cov, ו-`tb_top.sv`.
- `tb_top.sv` (B2) עושה `import counter_pkg::*;` ו-`include` לקובצי ה-class ולקובצי הבדיקות.
- כל assertion ו-covergroup בקובץ נפרד ב-`tb/sva/` או `tb/cov/`, עם `bind pulse_counter <module> u_x (.*);` בסוף הקובץ.
- כל בדיקה היא קובץ `tests/test_c1.svh` (וכן הלאה) עם `task automatic run_c1(driver drv);`. ב-B2 מוסיפים מראש קבצים ריקים ל-C1–C4 ובחירה לפי `+TEST=c1`.
- שורת הסיום של כל בדיקה: `TEST <name>: PASS` או `TEST <name>: FAIL (N errors)`. הסקריפט של D1 קורא אותה.

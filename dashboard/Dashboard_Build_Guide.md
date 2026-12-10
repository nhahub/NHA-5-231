# UK Train Rides – Power BI Dashboard
**الجزء الرابع: Power BI Dashboard Developer**

الملفات اللي معاك:

| الملف | استخدامه |
|---|---|
| `railway_clean.csv` | الداتا النضيفة (من الجزء الأول) |
| `forecast_may_2024.csv` | توقع شهر مايو يوم بيوم (من الجزء التالت) |
| `DAX_Measures.txt` | جدول التاريخ وكل الـMeasures، جاهزين تنسخهم |
| `UK_Train_Theme.json` | ثيم الألوان والخطوط |

الداشبورد **5 صفحات**، وبنائه بياخد حوالي ساعة ونص لو مشيت على الخطوات بالترتيب.

---

## الخطوة 1: تحميل الداتا

1. Get Data > Text/CSV > `railway_clean.csv` > Load، وسمّي الجدول **Railway**.
2. بنفس الطريقة حمّل `forecast_may_2024.csv`، وسمّيه **Forecast**.
3. افتح Power Query (Transform Data) واتأكد من الأنواع دي:
   - `Date of Journey` و `Date of Purchase` و `Forecast[Date]`: **Date**
   - `Price` و `Refund Flag` و `Journey Duration (min)` و `Departure Hour`: **Whole Number**
   - `Delay (min)`: **Decimal Number** (هيبقى فاضي في الرحلات الملغية، وده طبيعي)
4. Close & Apply.

> التنضيف كله اتعمل في الجزء الأول، فمش محتاج تعمل أي خطوات تانية هنا.

## الخطوة 2: الثيم

View > Themes > Browse for themes > اختار `UK_Train_Theme.json`.

## الخطوة 3: جدول التاريخ والعلاقات

1. Modeling > New Table > الزق كود **Date** من أول `DAX_Measures.txt`.
2. اختار عمود `Month` واعمل Sort by column > `Month No`، وبعدين اختار عمود `Weekday` واعمل Sort by column > `Weekday No`.
3. Table tools > Mark as date table > اختار `Date`.
4. من Model view اعمل علاقتين (One-to-many، والفلتر في اتجاه واحد Single):
   - `'Date'[Date]` ← `Railway[Date of Journey]`
   - `'Date'[Date]` ← `Forecast[Date]`

## الخطوة 4: الـMeasures

1. Home > Enter Data > اعمل جدول فاضي وسمّيه **_Measures**.
2. اختار الجدول ده، واعمل New Measure لكل Measure في الملف (أقسام 2 لـ5).
3. ظبط الفورمات زي ما مكتوب في آخر الملف: £ للفلوس، و% بخانة عشرية واحدة.

---

## الخطوة 5: الصفحات

**قواعد التصميم في كل الصفحات:**

- Canvas مقاس **16:9** وخلفيته رمادي فاتح `#F5F7FA`.
- كل visual بخلفية بيضاء وحواف مدورة (Rounded corners = 8) و Shadow خفيف.
- شريط عنوان كحلي `#1F4E79` فوق كل صفحة، وفيه اسم الصفحة بخط أبيض.
- صف الـKPI cards يبقى أول حاجة تحت العنوان.
- الـSlicers تبقى على الشمال أو تحت العنوان، وتعمل Sync slicers على كل الصفحات (View > Sync slicers).

### صفحة 1: Executive Overview

| Visual | الحقول |
|---|---|
| 5 Cards | `Total Revenue` · `Total Tickets` · `Avg Ticket Price` · `On Time %` · `Refund Requests` |
| Line chart (عرض الصفحة) | X: `'Date'[Date]` (فلتر Period = Actual)، Y: `Total Revenue` |
| Donut | Legend: `Journey Status`، Values: `Total Tickets` (On Time أخضر، Delayed برتقاني، Cancelled أحمر) |
| Clustered bar | Y: `Ticket Type`، X: `Total Revenue` |
| Clustered bar | Y: `Ticket Class`، X: `Total Revenue` |
| Slicers | `'Date'[Month]` · `Purchase Type` · `Ticket Class` |

### صفحة 2: Sales & Customers

| Visual | الحقول |
|---|---|
| 4 Cards | `Avg Daily Revenue` · `First Class Share %` · `Revenue Share %` (فلتر Purchase Type = Online) · `Avg Ticket Price` |
| Clustered bar | `Payment Method`، والقيم: `Ticket Share %` و `Revenue Share %` |
| Clustered column | `Purchase Type`، والقيم: `Total Revenue` و `Avg Ticket Price` (Line and column chart) |
| Bar | `Railcard` × `Avg Ticket Price` |
| Column | `Booking Window` × `Total Revenue` (رتّب الأعمدة يدوي: Same Day, 1 Day, 2-7 Days, 8+ Days) |
| Column | `Time of Day` × `Total Revenue` |
| Matrix | Rows: `Ticket Class`، Columns: `Ticket Type`، Values: `Total Tickets` (فعّل Conditional formatting > Background) |

### صفحة 3: Routes & Stations

| Visual | الحقول |
|---|---|
| Bar (Top N = 10) | `Route` × `Total Revenue` (من Filters اختار Top N = 10 by Total Revenue) |
| Bar (Top N = 10) | `Route` × `Total Tickets` |
| Bar | `Departure Station` × `Total Tickets` |
| Bar | `Arrival Destination` × `Total Tickets` |
| Table | `Route` · `Total Tickets` · `Total Revenue` · `Avg Ticket Price` · `Disruption Rate %` (فعّل Data bars على Revenue، وBackground أحمر بدرجات على Disruption Rate) |

> الرسالة اللي الصفحة دي بتوصلها: أكتر خط عليه ركاب (Manchester → Liverpool) مش هو اللي بيكسب أكتر. اللي بيكسب أكتر هو Kings Cross → York.

### صفحة 4: Journey Performance

| Visual | الحقول |
|---|---|
| 5 Cards | `On Time %` · `Disruption Rate %` · `Avg Delay (min)` · `Refund Rate %` · `Revenue at Risk` |
| Bar | `Reason for Delay` × `Disrupted Tickets` (فلتر: Reason for Delay ≠ No Delay) |
| Bar | `Reason for Delay` × `Refund Rate %` |
| Column | `Time of Day` × `Disruption Rate %` |
| Bar (Top N = 6) | `Route` × `Disruption Rate %` (فلتر: Total Tickets ≥ 200)، وضيف Constant line عند 13.2% |
| Stacked column | X: `'Date'[Month]`، Legend: `Journey Status`، Values: `Total Tickets` |

> الرسالة: خط Liverpool → London Euston، **80% من رحلاته اتأخرت أو اتلغت**، وده **34% من كل التأخيرات** في الشبكة.

### صفحة 5: Forecast – May 2024

اعمل فلتر على مستوى الصفحة: `'Date'[Date]` من 1 مارس لحد 31 مايو.

| Visual | الحقول |
|---|---|
| 4 Cards | `Forecast Rides` · `Forecast Revenue` · `Forecast Standard` · `Forecast First Class` |
| 2 Cards صغيرين | `Forecast Rides vs April %` · `Forecast Revenue vs April %` |
| Line chart (الأساسي) | X: `'Date'[Date]`، Y: `Revenue Actual & Forecast` + `Forecast Revenue Low` + `Forecast Revenue High` (خلّي خطوط Low و High رمادي ومتقطع) |
| Line chart | X: `'Date'[Date]`، Y: `Rides Actual & Forecast` |
| Clustered column | `Forecast Standard` و `Forecast First Class` |
| Table | من جدول Forecast: `Date` · `Weekday` · `Rides` · `Revenue` · `Revenue Low` · `Revenue High` |
| Text box | "Model: Regression with start-of-month flags · Back-test error (WAPE): 6.9% rides / 11.4% revenue" |

---

## الخطوة 6: اللمسات الأخيرة (اللي بتفرق في الدرجة)

1. **Navigation buttons:** في كل صفحة 5 زراير (Insert > Buttons > Blank > Action = Page navigation)، وخليها في الشريط الكحلي فوق.
2. **Tooltips:** على الـbar charts ضيف `Avg Ticket Price` و `Ticket Share %` في خانة Tooltips.
3. **Edit interactions:** الـCards مش لازم تتفلتر لما تدوس على تشارت تاني، لو ده هيلخبط القراية.
4. **Titles:** كل تشارت عنوانه يقول النتيجة نفسها، مش اسم الحقل. مثلاً "Weather causes 1 in 3 disruptions" بدل "Count of Reason for Delay".
5. **Reset button:** زرار Bookmark بيرجّع الفلاتر للوضع الأصلي.

---

## ✅ راجع أرقامك

لو الـCards طلعت بالأرقام دي (من غير ما يكون في أي فلتر)، يبقى الموديل والـMeasures مظبوطين:

| Measure | القيمة |
|---|---|
| Total Revenue | £741,921 |
| Total Tickets | 31,653 |
| Avg Ticket Price | £23.44 |
| Avg Daily Revenue | £6,132 |
| On Time % / Delayed % / Cancelled % | 86.8% / 7.2% / 5.9% |
| Disruption Rate % | 13.2% |
| Avg Delay (min) | 42.2 |
| Delays Over 60 min % | 14.1% |
| Refund Requests | 1,118 |
| Refund Rate % | 26.8% |
| Refunded Value | £38,702 |
| Revenue at Risk | £172,270 (23.2%) |
| First Class Share % | 9.7% |
| Forecast Rides / Revenue (May) | 8,106 / £190,190 |
| Forecast Standard / First Class | 7,322 / 783 |

## أسئلة متوقعة في المناقشة

- **ليه عملت جدول تاريخ منفصل؟** عشان التاريخ الفعلي والتوقع يبقوا على نفس المحور، وعشان time intelligence يشتغل صح.
- **ليه الـMeasures في جدول لوحدها؟** عشان التنظيم، ولأنها مش تابعة لجدول معين.
- **إيه الفرق بين Measure و Calculated Column؟** الـMeasure بتتحسب وقت ما تعرضها وبتتأثر بالفلاتر، أما العمود بيتحسب مرة واحدة ويتخزن في الجدول.
- **ليه الـRefund Rate مقسوم على الرحلات المتأخرة والملغية بس؟** لأن الرحلات اللي وصلت في ميعادها مفيش فيها ولا طلب ريفاند، فالقسمة على كل التذاكر هتطلّع نسبة صغيرة ومضللة.

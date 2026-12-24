# MediDog: build plan

MediDog is a local-first SwiftUI app that helps dog owners keep track of expenses, medications and vet care. It is built in seven steps, and each step ends with a working app.

## Roadmap

| Step | Focus | Result |
| --- | --- | --- |
| 1 | Expenses | Log expenses and see totals per month and category |
| 2 | Receipts and polish | Attach receipts, with clear texts and error handling |
| 3 | Medications | Dose schedule, reminders and check-off |
| 4 | Beta | Accessible, documented and tested by dog owners |
| 5 | Upcoming events | Six types of events, such as vet visits and insurance, in a calendar and a list |
| 6 | Mac and App Store | Mac version and public release |
| 7 | iCloud sync | Same data on all of the user's devices |

The steps are done in order. If time runs short, cut features rather than tests or polish.

**Not planned:** accounts, own backend, family sharing and Android.

## Technical decisions

The architecture is described in `docs/agents/architecture-principles.md`. The app works fully offline, with SwiftData as its only database. The stored models follow CloudKit's rules from day one, so sync can be added in step 7 without a redesign.

- **Minimum version:** iOS 17. Avoid APIs that require iOS 18 or later, or provide a fallback.
- **Languages:** Swedish and English, using a String Catalog from step 1.
- **Structure:** one app target and one local package, `AppCore`, with the modules `AppDomain` (app models, protocols, calculations) and `AppData` (SwiftData and system services).
- **UI:** SwiftUI. Each screen has a Route, a stateless Screen and, when it needs one, a ViewModel. The design is called Porslin and is described under [Design](#design).
- **Navigation:** four tabs: Medication, Expenses, Calendar and Dogs. Medication has two modes, Today and All medications.
- **Data flow:** ViewModels read and write through repository protocols. SwiftData is never visible outside `AppData`, so `@Query` is not used.
- **Logic:** totals and dose schedules live in `AppDomain`, separate from views and storage, and are tested with Swift Testing.
- **Money:** `Decimal`, never `Double`. All amounts are in Swedish kronor (SEK), whatever the device's region is.
- **Several dogs:** the user can add several dogs. All dogs are shown from the start, and the user can filter on one dog. The dog is chosen in a list that works for any number of dogs, with a search field when the list is long.
- **Archived dogs:** a dog is archived instead of deleted. It gives no reminders and is hidden, except that it is shown dimmed at the end of the dog picker. Its history is kept and it can be restored.
- **CloudKit-ready storage:** every attribute has a default or is optional, every relationship is optional, and nothing uses `@Attribute(.unique)`.
- **Receipt photos:** stored with `@Attribute(.externalStorage)` and loaded separately from the expense.

### Design

The design file, "MediDog – designalternativ", has the tabs Porslin (light), Porslin mörkt (dark), Tema (theme) and Komponenter (components). The theme is built first, then the components and last the screens.

- **Components:** each box in the Komponenter tab becomes its own file, named after the name in the corner of the box. A component may contain other components, but things that only stand next to each other are put together in the screen. A dashed box is a place where the screen adds content, with `@ViewBuilder`. Each box says what the component takes in, which theme values it uses and how it behaves. If the picture and the text differ, the text applies.
- **Shared components:** for example one dropdown for all menus, one sheet for all forms, an amount that can be typed or changed with minus and plus, an interval where the user only picks from ready-made values, the pair button for previous and next, and wheels for date and time. A wheel fills the width it is given, and the buttons next to it are added in the screen.
- **Theme:** all values are in the Tema tab: `AppColor`, `AppShadow`, `AppSpacing`, `AppControlSize`, `AppWidth`, `AppIconSize`, `AppTileSize`, `AppRadius` and `AppFont`. Every color and shadow has one value for light mode and one for dark mode. Components and screens never use their own colors, shadows or numbers.
- **Icons and images:** all icons are custom drawings, added to Assets as SVG files and accessed with `AppIcon`. SF Symbols are not used. The medicine images and dog faces are also in Assets. Everything is drawn in the Tema tab, under Ikoner och bilder.
- **Corners:** `RoundedRectangle` with `style: .continuous`. A surface that lies 8 inside another one gets the next smaller radius. Round ends use `Capsule()` and round buttons `Circle()`, without a value of their own.
- **Text:** the font is Archivo, and its files are included in the app. Regular is used for running text, medium for values and buttons, and semibold for what is selected or wrong. All styles use `relativeTo`, so that the text follows the text size in iOS. The heights in `AppControlSize` are therefore minimum heights.
- **On/off:** iOS's own `Toggle`.

| Theme type | Used for | Values |
| --- | --- | --- |
| `AppSpacing` | All gaps and margins | `xxs` 2, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 20, `xxl` 24, `xxxl` 32 |
| `AppControlSize` | Height of what the user taps | `sm` 44, `md` 52, `row` 56, `lg` 60 |
| `AppWidth` | Widths | `sm` 32, `md` 88, `lg` 104, `xl` 144, `xxl` 240 |
| `AppIconSize` | Icons | `sm` 16, `md` 20, `lg` 24, `xl` 28 |
| `AppTileSize` | Dark tiles | `sm` 40, `md` 64, `lg` 104 |
| `AppRadius` | Corners | `sm` 12, `md` 20, `lg` 28, `xl` 36 |
| `AppFont` | Text | `caption` 13 and `body` 16 in normal width, `title` 20 in width 112 and medium weight, `heading` 26 and `display` 36 in width 125 |

Sizes that are calculated, such as the height of a wheel, are described in the Tema tab.

### Data model

Each expense, medication and event belongs to a dog, and each dose log belongs to a medication. All models also have `id` (UUID) and `updatedAt`. Each one is a plain struct in `AppDomain`, with a matching entity (such as `ExpenseEntity`) in `AppData`. The receipt photo is stored only in the entity and is not a field in the struct.

| Model | Fields | Added in |
| --- | --- | --- |
| `Dog` | name, birth date (optional), weight (optional), face, archived date | Step 1 |
| `Expense` | amount, category, date, note | Step 1 |
| `Expense` | receipt photo (only in `ExpenseEntity`) | Step 2 |
| `Medication` | name, dose amount, dose unit, instructions, start date, end date (optional), times of day, reminder | Step 3 |
| `DoseLog` | planned time, status (given or skipped), logged time | Step 3 |
| `Event` | type, date, has time, note (optional), amount, recurrence, recurrence end, skipped dates, reminder | Step 5 |

All new fields are optional or have a default value, as CloudKit requires. The field names below are suggestions.

- **`Dog`**
  - `weight` is a `Decimal` in kilograms. Only the latest weight is stored.
  - `face` is the drawn face that the user has chosen. The default is `floppy`.
  - The birth date is optional, since the user can answer that it is unknown.
- **`Expense`**
  - The categories are vet, food, insurance, medicine, accessories and other.
- **`Medication`**
  - The dose is `doseAmount` (`Decimal`) and `doseUnit` (tablet, capsule, drop, ml or dose).
  - `reminder` is none, at the time, or 10 or 30 minutes before.
  - Without an end date, the medication continues until further notice.
  - The image has no field of its own. It follows `doseUnit`: tablet, capsule, dropper bottle (drop), dosing syringe (ml) or a neutral medicine jar (dose).
- **`Event`**
  - The types are vet visit, vaccination, parasite protection, care, insurance and other.
  - `amount` is a `Decimal`, used for insurance. `hasTime` says whether the time in `date` has been chosen.
  - `recurrence` is stored as a number and a unit, such as 3 and week. Empty means never.
  - `recurrenceEnd` and `skippedDates` make it possible to change or delete a single occurrence, or all upcoming ones.
  - `reminder` is none, at the time (the same day if there is no time), 1 hour before (only if there is a time), 1 day before or 1 week before.

Only handled doses are stored. Upcoming and missed doses are calculated from the schedule, so changing it leaves no outdated records.

## Steps

A dash (-) means that nothing is needed in that column.

### Step 1: Expenses

**Goal:** an owner can log what the dog costs and see where the money goes.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 1.1 Project setup (done) | Xcode project, Git repository, `AppCore` package with the `Database` actor, String Catalog, shared scheme that runs all tests | - | A write reaches an active observation; a failed write changes nothing |
| 1.2 Dog profiles | `Dog` model, entity, repository and first schema; create, update, archive and restore; store the weight; the birth date is optional | Dog list and profile view, with shortcuts to expenses and later to medications and the next event; one sheet to add and edit a dog, with image, name, weight and birth date; the image is one of six drawn faces, browsed with the pair button; dog picker with search, where archived dogs are shown dimmed at the end | Dog is saved, updated, archived and restored; archiving the dog that is filtered on shows all dogs; weight above zero, with comma and period; a birth date in the future is rejected; a dog without a birth date can be saved |
| 1.3 Manage expenses | `Expense` model, the six categories and repository; create, update and delete; validate the amount; the bars only show categories that have expenses in the period | Expense list, swipe to delete; one sheet to add and edit, where category and dog are chosen in dropdowns and the dog can be changed; tapping an expense opens a detail view, which opens the same sheet to edit or delete it | Create, update and delete; invalid amounts are rejected; a category is required |
| 1.4 Totals | Sum per dog, month and category with `Decimal` | Summary with a month picker | Totals, several dogs, month boundaries, decimal amounts, empty months |

**Done when:** expenses survive a restart, totals are correct and all tests pass.

### Step 2: Receipts and polish

**Goal:** logging an expense is quick and easy to understand.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 2.1 Receipt photos | Add the photo to `ExpenseEntity`; compress and store the image; set `updatedAt` when the photo changes; remove it with the expense | Camera and photo picker in the sheet for a new expense; thumbnail; the receipt is shown large in the expense's detail view and in full screen with zoom; if it is missing, it can be added there; reload the photo when `updatedAt` changes | Image is saved, replaced and removed; replacing it changes `updatedAt` |
| 2.2 Camera access | Read the permission status | Explanation with a link to Settings when access is denied | Each permission status gives the right state |
| 2.3 Empty states and errors | Map errors to messages the user can act on | Empty states and error messages in both languages | Each error gives the right message |
| 2.4 Local formats | Parse and format amounts and dates by locale, with SEK as the currency | Localized amounts and dates in lists and forms | Swedish and English formats, comma and period as decimal separator, SEK in every region |

**Done when:** a new user can log an expense with a receipt without any explanation.

### Step 3: Medications

**Goal:** an owner knows which medicine to give, how and when, and whether it has been given.

The app records the vet's instructions. It never suggests a dose.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 3.1 Dose schedule | `Medication` and `DoseLog` models and repository; dose as amount and unit; medication without an end date; calculate upcoming and missed doses | - | Changed schedules, end dates, midnight, daylight saving time; half and quarter tablets; schedule without an end date |
| 3.2 Manage medications | Create, update and end a medication; validate dates and times; require amount and unit, with nothing preselected so that the app never suggests a dose; the amount can be typed with up to three decimals, and minus and plus change it in steps of 0.25 for tablets, 0.1 for ml and 1 for capsules, drops and doses; changing the unit clears the amount | The list is the mode All medications in the Medication tab and shows the details, with instructions, in the same view; the dose is changed with minus and plus, held down to change faster with `buttonRepeatBehavior(.enabled)`, or typed in the field; one sheet to add a medication, with several times per day chosen with wheels in steps of five minutes; the pen opens the same sheet to edit; medications are only added here, not as events | Validation; ending a medication keeps its history; amount above zero; the steps give exact values; comma and period work; the same time twice is rejected and times are sorted; an end date before the start is rejected |
| 3.3 Log doses | Mark a dose as given or skipped; undo | The mode Today in the Medication tab, with upcoming, given, skipped and missed doses: a clock face with the day's doses and one selected dose at a time; the image next to it follows the medication's unit, and the same images are small icons in All medications; filter per dog | Status changes, undo, no double logging; the filter shows the right doses |
| 3.4 Reminders | Notification service behind a protocol; schedule local notifications; update them when a schedule changes, a dose is logged or a dog is archived or restored; schedule the nearest first to stay within iOS's limit of 64; follow the reminder chosen for each medication | - | Correct times, updates after changes, none for archived dogs, never more than 64; right time for 10 and 30 minutes before; no notification when the reminder is off |
| 3.5 Notification access | Request permission and read its status | Prompt with a reason, and a notice when notifications are off | Each permission status gives the right state |

**Done when:** reminders arrive on a real device, and a missed dose is clearly shown.

### Step 4: Beta

**Goal:** real dog owners can use the app and give feedback.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 4.1 Accessibility | - | Dynamic Type, VoiceOver labels, contrast and dark mode, which is drawn in the Porslin mörkt tab; Porslin relies on soft shadows, so add clear edges with Increase Contrast; VoiceOver can read the clock face as a list | Manual check with VoiceOver, the largest text size and Increase Contrast |
| 4.2 TestFlight | Apple Developer Program, signing, version numbers and upload | App icon and launch screen | Install and run on a real device with iOS 17 |
| 4.3 User testing | Fix reported bugs | Improve what confuses testers | Dog owners try the main flows; add a test for each fixed logic bug |
| 4.4 README | - | - | - |

The README covers screenshots, key decisions and what was left out.

**Done when:** testers can use expenses and medications without help, and no known serious bugs remain.

### Step 5: Upcoming events

**Goal:** everything that is coming up is visible in one place.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 5.1 Event schedule | `Event` model and repository, with optional recurrence every day, week, month or year, or a custom interval such as every fifth week; a single occurrence can differ from the series; calculate the next date | - | Recurrence, month ends, leap years; custom intervals, also across month ends and leap years; a changed occurrence does not affect the others |
| 5.2 Manage events | Create, update, delete and complete events; six types; an amount is required for insurance | The Calendar tab: a month calendar to browse at the top and a list of upcoming events below it; recurring events are shown in every month; one sheet to add and edit, where the fields follow the type, such as time for visits and amount for insurance; for a recurring event the app asks whether a change applies only to this one or also to all upcoming ones | Sorting; completing a recurring event gives the next date; the right fields are required for each type; filter per dog |
| 5.3 Event reminders | Share the notification limit with medications, with doses first; events that recur every day also count toward the limit of 64 | Five reminder choices in the event form; 1 hour before is only shown when the event has a time | Combined limit and priority; daily events do not push out doses |
| 5.4 Insurance payments | Create an expense when a payment is marked as paid; the amount comes from the event and the category is insurance | "Mark as paid" action with confirmation | One payment creates exactly one expense, with the right amount, dog and category |

**Done when:** recurring events produce the right next date, and all tests pass.

### Step 6: Mac and App Store

**Goal:** the app is publicly available on iPhone and Mac.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 6.1 Mac app | Mac destination; separate iOS-only code | Sidebar with the same four parts as the tabs, menus and keyboard shortcuts | Existing tests pass on Mac |
| 6.2 Receipts on Mac | Import images from files | File picker and drag and drop | Valid files are imported, unsupported files are rejected |
| 6.3 Store material | Privacy policy and privacy details | Screenshots and texts in Swedish and English | - |
| 6.4 Release | Submit for App Store review | - | Full manual check of the release build on iPhone and Mac |

**Done when:** both versions are live in the App Store.

### Step 7: iCloud sync

**Goal:** the user's data is the same on every device, and the app still works offline.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 7.1 Turn on sync | Connect the SwiftData store to CloudKit; update open screens when changes arrive from another device | - | Existing data is kept after the update; an incoming change reaches an active observation |
| 7.2 Duplicates | Merge dose logs that match on medication and planned time | - | Same dose logged on two devices gives one log |
| 7.3 Sync status | Read the iCloud account status; detect when iCloud storage is full | iCloud status in settings, with help when signed out or out of storage | Each account status and full storage give the right state |
| 7.4 Offline use | - | - | Manual check: two devices edit offline and then reconnect |
| 7.5 Release | Deploy the CloudKit schema to production; update the privacy policy and privacy details | - | Sync works in a TestFlight build |

**Done when:** two devices show the same data after both have been offline.

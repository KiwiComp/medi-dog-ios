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
| 6 | App Store | Public release |
| 7 | iCloud sync | Same data on all of the user's devices |

The steps are done in order. If time runs short, cut features rather than tests or polish.

**Waiting:** iPad and Mac, until there is an MVP for iPhone. See [After the iPhone MVP](#after-the-iphone-mvp).

**Not planned:** accounts, own backend, family sharing and Android.

## Technical decisions

The architecture is described in `docs/agents/architecture-principles.md`. The app works fully offline, with SwiftData as its only database. The stored models follow CloudKit's rules from day one, so sync can be added in step 7 without a redesign.

- **Minimum version:** iOS 17. Avoid APIs that require iOS 18 or later, or provide a fallback.
- **Devices:** iPhone, in portrait only. There is no design for iPad, Mac or landscape.
- **Languages:** Swedish and English, using a String Catalog from step 1.
- **Structure:** one app target and one local package, `AppCore`, with the modules `AppDomain` (app models, protocols, calculations) and `AppData` (SwiftData and system services).
- **UI:** SwiftUI. Each screen has a Route, a stateless Screen and, when it needs one, a ViewModel. The design is called Porslin and is described under [Design](#design).
- **Navigation:** four tabs: Medication, Expenses, Calendar and Dogs. Medication has two modes, Today and All medications. The app opens in the first tab that is built: Dogs in 1.2, Expenses from 1.3 and Medication from 3.2. If there is no active dog, it opens in Dogs. The details of an expense are a view of its own, which covers the tabs and the tab bar and has a back button. The user can also swipe back from the left edge. The app always starts in a tab, and does not restore the views that were open before a restart: they are only one step away, and the first tab shows what matters most. The only exception is an unsaved expense, which is described below.
- **No active dog:** the button in Expenses, Medication and Calendar is New dog. Without any dog, all three show an empty screen. If all dogs are archived, Expenses still shows their history, and Medication and Calendar show an empty screen.
- **Filter:** each tab has its own dog filter. It is reset to all dogs when the app starts. After saving in a sheet, the list shows the saved item: its month, and its dog if a dog was filtered on. The filter stays on a dog that shares a saved expense, and goes back to all dogs if several other dogs share it.
- **Data flow:** ViewModels read and write through repository protocols. SwiftData is never visible outside `AppData`, so `@Query` is not used.
- **Logic:** totals and dose schedules live in `AppDomain`, separate from views and storage, and are tested with Swift Testing.
- **Money:** `Decimal`, never `Double`. All amounts are in Swedish kronor (SEK), whatever the device's region is.
- **Typed numbers:** the fields for an amount and a weight remove letters and other characters that cannot be part of a number, also from pasted text. What could change the number if it was removed is kept and gives an error: a second decimal separator and a third decimal. A minus sign is removed, so that no negative amount can be typed. A number can end with a decimal separator, so "125," is 125.
- **Several dogs:** the user can add several dogs. All dogs are shown from the start in Medication, Expenses and Calendar, and the user can filter on one dog. The rows then say which dog they belong to. A shortcut from Dogs opens the screen filtered on that dog. The dog is chosen in a list that works for any number of dogs, with a search field when the list is long.
- **Shared expenses:** an expense is for one or more dogs, such as food for all of them. The amount is split equally, and the öre that are left go to one dog each, so that the shares always add up to the amount. The dogs are saved with the expense, so it stays the same when a dog is added or archived later. A single dog shows only its share, and all dogs show the whole amount. Medications and events are for one dog.
- **Archived dogs:** a dog is archived instead of deleted. It gives no reminders and is hidden, except that it is shown dimmed at the end of the dog picker in Dogs and Expenses. It cannot be chosen in the sheets, Medication or Calendar. Its expenses still count in "All dogs", so that old totals do not change. Its history is kept and it can be restored. The only dog can also be archived.
- **Preselected in the sheets:** the dog that is filtered on, unless it is archived, or the only active dog. Otherwise the user chooses. When editing, the item keeps its own dogs, even if they are archived. The category of an expense or event, and the amount and unit of a dose, are never preselected.
- **CloudKit-ready storage:** every attribute has a default or is optional, every relationship is optional, and nothing uses `@Attribute(.unique)`.
- **Receipt photos:** stored with `@Attribute(.externalStorage)` and loaded separately from the expense. They are saved as JPEG with quality 0.7 and a longest side of at most 3000 pixels, which is enough to read a receipt at the largest zoom. Metadata such as the location is removed. The app never saves a photo to the user's photo library. Core Data closes the app if there is no room for the file of a photo, so the app first checks that there is, by writing a temporary file. Another app can still fill the storage between the check and the save. Storing the photos as files of their own would solve that too, and is decided together with iCloud sync in step 7.
- **Unsaved expense:** iOS closes the app when the user turns on the camera in the phone's settings. The button that opens the settings therefore first saves what is filled in, in a file of its own and not in SwiftData, so that it is never synced. If the app is still running when the user comes back, the file is removed. Otherwise the app opens the same sheet the next time it starts, but only once, however long it has been. An expense that was already saved has its detail view below the sheet. This is the only time that the app saves something unfinished.

### Design

The design is [MediDog – designalternativ](https://claude.ai/artifact/YEy2d51NqDmWMDoSXVNn1t). Read these files in it:

- `project/Tema-*.dc.html`: the theme
- `project/Komp-*.dc.html`: one box per component
- `project/Porslin-*.dc.html`: the screens in light mode
- `project/Mork-*.dc.html`: the screens in dark mode

Ignore the tab "Alla alternativ", which holds older ideas.

The theme is built first, then one screen at a time, together with the components it needs. For each screen:

1. List the components it consists of, which ones exist and which ones are new. Wait for approval.
2. Read the whole box for each new component, but build only what the screen needs.
3. Never draw something in the screen that exists as a component.

- **Components:** each box becomes its own file, named after the name in the corner of the box. The box shows how the component looks in every state and which theme values it uses. Parameters, types and technical solutions are decided in the code. If the picture and the text differ, the text applies. A component may contain other components, but things that only stand next to each other are put together in the screen. A dashed box is a place where the screen adds content.
- **Parts that are not built yet:** all four tabs are shown from the start. A tab that is not built yet opens an empty screen with its title and a short text. Shortcuts to it are dimmed and cannot be tapped. This applies to every tab, shortcut and mode that a later substep builds, even if the design shows it as active. In 3.2, Medication opens in All medications, and the mode Today shows the empty screen.
- **Empty sheets:** the sheets are drawn filled in as examples. The files `Porslin-Tomt-ark-*` show what they look like before the user has filled in anything.
- **Shared components:** for example one dropdown for all menus, one sheet for all forms, an amount that can be typed or changed with minus and plus, an interval where the user only picks from ready-made values, the pair button for previous and next, and wheels for date and time. A wheel fills the width it is given, and the buttons next to it are added in the screen.
- **Theme:** all values are in the Tema tab: `AppColor`, `AppShadow`, `AppSpacing`, `AppControlSize`, `AppWidth`, `AppIconSize`, `AppTileSize`, `AppRadius`, `AppOpacity` and `AppFont`. Every color and shadow has one value for light mode and one for dark mode. Components and screens never use their own colors, shadows or numbers.
- **Icons and images:** all icons are custom drawings, added to Assets as SVG files and accessed with `AppIcon`. SF Symbols are not used. The medicine images and dog faces are also in Assets. Everything is drawn in the Tema tab, under Ikoner och bilder.
- **Corners:** `RoundedRectangle` with `style: .continuous`. A surface that lies 8 inside another one gets the next smaller radius. Round ends use `Capsule()` and round buttons `Circle()`, without a value of their own.
- **Text:** the font is Archivo, and its files are included in the app. Regular is used for running text, medium for values and buttons, and semibold for what is selected or wrong. All styles use `relativeTo`, so that the text follows the text size in iOS. The heights in `AppControlSize` are therefore minimum heights.
- **The phone's settings:** a text that leads to iOS Settings says that it is the phone's settings, such as "Öppna telefonens inställningar" and "Open iPhone settings", so that the user does not look for them in MediDog. This replaces what the design shows, which only says Settings. It also applies to the notifications in 3.5 and 5.3.
- **Sheets:** iOS's own `.sheet`, always at full height, since iOS 26 adds a margin around a lower sheet. A sheet has a handle and no Cancel button, and what the user has filled in is discarded without a question when it is dragged down. A sheet is always opened from a view, never from another sheet, so sheets are only used to add and edit, and details are shown in a view of their own.
- **Receipts:** `ReceiptPreview` is used both in the detail view, where the receipt is only shown, and in the sheet for an expense, where it also has buttons to take, choose and remove a photo.
- **On/off:** iOS's own `Toggle`.
- **Buttons that cannot be tapped:** an `AppButton` with a surface loses its fill and shadow and gets only an outline in `AppColor.line`, with the text in `AppColor.textMuted`. No button that can be tapped has an outline. This replaces what the design shows in the box Knapp and in the screens, where such a button looks like Nedsänkt. That style is also used for buttons that can be tapped, so the two were easy to mix up. `IconButton` and `PairButton` follow their boxes.

| Theme type | Used for | Values |
| --- | --- | --- |
| `AppSpacing` | All gaps and margins | `xxs` 2, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 20, `xxl` 24, `xxxl` 32 |
| `AppControlSize` | Height of what the user taps | `sm` 44, `md` 52, `row` 56, `lg` 60 |
| `AppWidth` | Widths | `md` 88, `lg` 104, `xl` 144, `xxl` 240 |
| `AppIconSize` | Icons | `sm` 16, `md` 20, `lg` 24, `xl` 28 |
| `AppTileSize` | Tiles | `sm` 40, `md` 64, `lg` 104 |
| `AppRadius` | Corners | `sm` 12, `md` 20, `lg` 28, `xl` 36 |
| `AppFont` | Text | `caption` 13 and `body` 16 in normal width, `title` 20 in width 112 and medium weight, `heading` 26 and `display` 36 in width 125 |
| `AppOpacity` | What the user taps, while pressed | `pressed` 0.6 |

Sizes that are calculated, such as the height of a wheel, are described in the Tema tab.

| Substep | Screens in the design | New components |
| --- | --- | --- |
| Before 1.2 (done) | - | `AppButton`, `IconButton`, `PairButton` |
| 1.2 (done) | `Porslin-Hundar`, `Porslin-Tom-hundar`, `Porslin-Ej-byggd`, `Porslin-Ej-byggd-medicin`, `Porslin-Ej-byggd-utgifter`, `Porslin-Ej-byggd-hundar`, `Porslin-Lage-hundval` | `TopCard`, `DropdownField`, `DropdownMenu`, `HeadlineValue`, `InfoBar`, `EmptyMessage`, `DogCard`, `DogImage`, `DarkTile`, `InsetPanel`, `ListRow`, `ActionBar`, `TabBar` |
| 1.2 (done) | `Porslin-Ny-hund`, `Porslin-Tomt-ark-hund`, `Porslin-Andra-hund` | `BottomSheet`, `TextInput`, `AmountField`, `WheelPicker`, `FieldHeader`, `InlineError`, `ConfirmDialog` (when saving fails) |
| 1.3 (done) | `Porslin-Utgifter`, `Porslin-Utgifter-en-hund`, `Porslin-Ny-utgift`, `Porslin-Ingen-hund-utgifter`, `Porslin-Arkiv-utgifter`, `Porslin-Tomt-ark-utgift`, `Porslin-Utgift-datum`, `Porslin-Lage-kategori`, `Porslin-Detalj-utgift`, `Porslin-Detalj-delad`, `Porslin-Andra-utgift`, `Porslin-Andra-tabort` | `MoneyField`, `LightTile` |
| 1.4 (done) | `Porslin-Utgifter` | `CategoryBars` |
| 2.1 (done) | `Porslin-Ny-utgift`, `Porslin-Andra-utgift`, `Porslin-Detalj-utgift`, `Porslin-Detalj-utan`, `Porslin-Detalj-kvitto` | `ReceiptPreview`, `ReceiptViewer` |
| 2.2 (done) | `Porslin-Fraga-kamera` | - |
| 2.3 (done) | `Porslin-Fraga-fel` | - |
| 3.2 | `Porslin-Mediciner`, `Porslin-Tom-mediciner`, `Porslin-Ingen-hund-medicin`, `Porslin-Arkiv-medicin`, `Porslin-Ej-byggd-idag`, `Porslin-Ny-medicin`, `Porslin-Tomt-ark-medicin`, `Porslin-Lage-tid`, `Porslin-Lage-slutdatum`, `Porslin-Andra-medicin` | `SegmentedSwitch`, `MedicationImage`, `InstructionPanel`, `PeriodField` |
| 3.3 | `Porslin-Idag`, `Porslin-Idag-samtidigt`, `Porslin-Idag-igar`, `Porslin-Tom-idag` | `DayDial`, `NoticeRow` |
| 3.5 | `Porslin-Fraga-notiser`, `Porslin-Notiser-av` | - |
| 5.2 | `Porslin-Kommande`, `Porslin-Ingen-hund-kalender`, `Porslin-Ny-handelse`, `Porslin-Tomt-ark-handelse`, `Porslin-Lage-handelsetyp`, `Porslin-Lage-upprepning`, `Porslin-Andra-handelse`, `Porslin-Andra-fraga` | `MonthCalendar`, `IntervalPicker` |
| 5.3 | `Porslin-Notiser-av-kalender` | - |

### Data model

Each expense belongs to one or more dogs, each medication and event to one dog, and each dose log belongs to a medication. All models also have `id` (UUID) and `updatedAt`. Each one is a plain struct in `AppDomain`, with a matching entity (such as `ExpenseEntity`) in `AppData`. The receipt photo is stored only in the entity and is not a field in the struct.

| Model | Fields | Added in |
| --- | --- | --- |
| `Dog` | name, birth date (optional), weight (optional), face, created date, archived date | Step 1 |
| `Expense` | amount, category, dogs, date, note, created date | Step 1 |
| `Expense` | receipt photo (only in `ExpenseEntity`) | Step 2 |
| `Expense` | event and occurrence date (optional), for insurance payments | Step 5 |
| `Medication` | name, dose amount, dose unit, instructions, start date, end date (optional), ended date (optional), times of day (each with its own counted from), pauses, reminder | Step 3 |
| `DoseLog` | planned time, status (given or skipped), logged time | Step 3 |
| `Event` | type, date, has time, note (optional), amount, recurrence, recurrence end, skipped dates, completed dates, reminder | Step 5 |

All new fields are optional or have a default value, as CloudKit requires. The field names below are suggestions.

- **`Dog`**
  - `weight` is a `Decimal` in kilograms. Only the latest weight is stored.
  - `face` is the drawn face that the user has chosen. The default is `floppy`.
  - The birth date is optional, since the user can answer that it is unknown. For a new dog, the user must either choose a date or give that answer before saving.
  - The birth date is a day without a time, so that it stays the same in every time zone.
  - `createdAt` gives the order: dogs are shown in the order they were added, with archived dogs last.
- **`Expense`**
  - The categories are vet, food, insurance, medicine, accessories and other.
  - `createdAt` gives the order within a day: the expense that was added last is shown first.
  - `ExpenseDetails.share(dogID:)` gives a dog's part of the amount, and `amountPerDog` gives one rounded value for all of the dogs. The parts are calculated and never stored.
  - `hasReceipt` tells whether there is a receipt photo. It is calculated and never stored, and the list gets it without loading the photos.
- **`Medication`**
  - The dose is `doseAmount` (`Decimal`) and `doseUnit` (tablet, capsule, drop, ml or dose).
  - `reminder` is none, at the time, or 10 or 30 minutes before.
  - Without an end date, the medication continues until further notice.
  - `endedDate` is set when the user ends the medication, and cleared by undo. The end date is never overwritten. Undo is shown until the end date has passed.
  - `countedFrom` is stored for each time, not for the medication. It is set to now when the time is added. When the times change, unchanged times keep theirs. A removed or changed time disappears, but its doses that are already missed stay until the end of the next day.
  - Doses planned before `countedFrom`, or before the start date, are never shown unless they are logged.
  - Doses planned while the medication was ended or its dog was archived are not counted. All other doses are the same after undo or restore as before, so a mistake can be undone without losing a missed dose. This requires that the start and end of each such pause are stored.
  - The image has no field of its own. It follows `doseUnit`: tablet, capsule, dropper bottle (drop), dosing syringe (ml) or a neutral medicine jar (dose).
- **`Event`**
  - The types are vet visit, vaccination, parasite protection, care, insurance and other.
  - `amount` is a `Decimal`, used for insurance. `hasTime` says whether the time in `date` has been chosen.
  - `recurrence` is stored as a number and a unit, such as 3 and week. Empty means never.
  - `recurrenceEnd` and `skippedDates` make it possible to change or delete a single occurrence, or all upcoming ones.
  - `completedDates` holds the occurrences that are marked as done or paid. A completed occurrence cannot be edited until it is undone.
  - Changing or deleting all upcoming occurrences leaves the completed ones, and their link to an expense, as they are. Occurrences that are not completed get the new values. Those that lie before the last completed one keep their dates, and the new recurrence starts after it, so that a completed occurrence never appears twice.
  - `reminder` is none, at the time (the same day if there is no time), 1 hour before (only if there is a time), 1 day before or 1 week before. Without a time, the reminder comes at 09:00.

Only handled doses are stored. Upcoming and missed doses are calculated from the schedule, so changing it leaves no outdated records. A dose is missed one hour after its time, but at midnight at the latest. Yesterday's missed doses are shown until the end of the next day. A medication that is ended, or whose dog is archived, shows no missed or upcoming doses.

## Steps

A dash (-) means that nothing is needed in that column.

### Step 1: Expenses

**Goal:** an owner can log what the dog costs and see where the money goes.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 1.1 Project setup (done) | Xcode project, Git repository, `AppCore` package with the `Database` actor, String Catalog, shared scheme that runs all tests | - | A write reaches an active observation; a failed write changes nothing |
| 1.2 Dog profiles (done) | `Dog` model, entity, repository and first schema; create, update, archive and restore; store the weight; the birth date is optional | Dog list and profile view, with shortcuts to expenses, medications and the next event; an empty screen when there is no dog; one sheet to add and edit a dog, with image, name, weight and birth date; the image is one of six drawn faces, browsed with the pair button; dog picker with search, where archived dogs are shown dimmed at the end | Dog is saved, updated, archived and restored; the only dog can be archived and restored; weight above zero and at most 150, with comma and period; a birth date in the future is rejected; a new dog cannot be saved until the birth date is chosen or marked as unknown; a dog without a birth date can be saved |
| 1.3 Manage expenses (done) | `Expense` model, the six categories and repository; create, update and delete; validate the amount; split the amount between the dogs that share the expense | Expense list for one month, with a month picker; each row shows the category's icon and the day; one sheet to add and edit, where the category and one or more dogs are chosen in dropdowns and the dogs can be changed; All dogs is first in the list and ticks every active dog, and the list stays open until the user taps outside it; with one dog shown, the list has that dog's share and says what the whole amount is, and the detail view has the whole amount, a picture of each dog and what the amount is per dog, which is rounded and marked as approximate when it cannot be split evenly; tapping an expense opens a detail view on top of the tabs, which opens the same sheet to edit or delete it; the date is changed one day at a time or with a wheel; everything about receipts is left out until 2.1, also in the detail view and the list; the shortcut in Dogs shows how many expenses the month has, until 1.4 shows the total | Create, update and delete; invalid amounts are rejected; a category and at least one dog are required; the shares add up to the amount, also when it cannot be split evenly; adding or archiving a dog changes no saved expense; an archived dog is never preselected; an expense for an archived dog can be edited; a date in the future cannot be chosen; archiving the dog that is filtered on shows all dogs; without an active dog the app opens in Dogs |
| 1.4 Totals (done) | Sum per dog, month and category with `Decimal`; the sum of a dog uses its share of each expense | Total for the month and one bar per category that has expenses in the month, with the category's icon; the total and the bars stay above the list, but everything scrolls together when there is not space for at least two rows of the list, as on a small iPhone; the shortcut in Dogs shows the total for the month, or that there are no expenses | Totals, several dogs, shared expenses, where the sums of the dogs add up to the total, archived dogs, month boundaries, decimal amounts, empty months |

**Done when:** expenses survive a restart, totals are correct and all tests pass.

### Step 2: Receipts and polish

**Goal:** logging an expense is quick and easy to understand.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 2.1 Receipt photos (done) | Add the photo to `ExpenseEntity`; compress and store the image; set `updatedAt` when the photo changes; remove it with the expense | The receipt is shown large, and in full screen with zoom, both in the expense's detail view and in the sheet to add and edit; only the sheet has the buttons that take, choose and remove a photo, and the detail view only says if there is no receipt; while the photo is being downloaded to the sheet, the user can remove it, and after 30 seconds the download stops and can be tried again; a small receipt in the expense list shows which expenses have one; reload the photo when `updatedAt` changes | Image is saved, replaced and removed; replacing it changes `updatedAt`; a download that is stopped, by the user or after 30 seconds, adds no photo, and the expense can be saved |
| 2.2 Camera access (done) | Read the permission status, and ask for access the first time; save an unsaved expense before the user leaves for the phone's settings, and put it back after a restart | iOS asks the first time the user taps the camera button, and nothing more is shown if the answer is no; the next time, a dialog says that the camera is turned off and can open the phone's settings or the photos; if the camera is restricted, for example by Screen Time, the dialog says so and can only open the photos; the button is dimmed on a device without a camera | Each permission status gives the right state; the settings are not opened until the expense is saved in its file; it is put back once, and only in the same expense; a damaged file is the same as none |
| 2.3 Empty states and errors (done) | Map errors to messages the user can act on: a full storage, a photo that could not be downloaded and a photo that cannot be read each have their own | Empty states and error messages in both languages; a photo that cannot be read lets the user choose another one instead of trying again | Each error gives the right message |
| 2.4 Local formats (done) | Parse and format amounts and dates by locale, with SEK as the currency; remove letters from an amount and a weight | Localized amounts and dates in lists and forms | Swedish and English formats, comma and period as decimal separator, a number that ends with a separator, SEK in Swedish and English; the app's unit tests run in both languages |

**Done when:** a new user can log an expense with a receipt without any explanation.

### Step 3: Medications

**Goal:** an owner knows which medicine to give, how and when, and whether it has been given.

The app records the vet's instructions. It never suggests a dose.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 3.1 Dose schedule | `Medication` and `DoseLog` models and repository; dose as amount and unit; medication without an end date; calculate upcoming and missed doses | - | Changed schedules, end dates, midnight, daylight saving time; half and quarter tablets; schedule without an end date |
| 3.2 Manage medications | Create, update and end a medication; validate dates and times; require amount and unit, with nothing preselected so that the app never suggests a dose; the amount can be typed with up to three decimals, and minus and plus change it in steps of 0.25 for tablets, 0.1 for ml and 1 for capsules, drops and doses; changing the unit clears the amount | The list is the mode All medications in the Medication tab and shows the details, with instructions, in the same view; the dose is changed with minus and plus, held down to change faster with `buttonRepeatBehavior(.enabled)`, or typed in the field; one sheet to add a medication, with several times per day chosen with wheels in steps of five minutes; the pen opens the same sheet to edit; an empty screen when there is no medication; the shortcut in Dogs shows how many are ongoing, and the number of doses left is added in 3.3; medications are only added here, not as events | Validation; ending a medication keeps its history and can be undone; a medication whose end date has passed cannot be edited; amount above zero; the steps give exact values; comma and period work; the same time twice is rejected and times are sorted; an end date before the start, or before today, is rejected; undo restores the original end date |
| 3.3 Log doses | Mark a dose as given or skipped; undo | The mode Today in the Medication tab, with upcoming, given, skipped and missed doses: a clock face with the day's doses and one selected dose at a time; the image next to it follows the medication's unit, and the same images are small icons in All medications; doses less than one hour apart share one mark with their number; yesterday's missed doses are shown in the notice row, not on the clock face; an empty screen when there are no doses today, but if a dose from yesterday was missed the clock face is shown without marks and with that dose selected; without any medication, Today shows the same empty screen as All medications; filter per dog | Status changes, undo, no double logging; a dose is missed after one hour, or at midnight; every dose is visible from the start of its day to the end of the next, without gaps; a new medication gives no missed doses, also with a start date in the past; changing one time keeps the missed doses of the others; ending and undoing directly, or archiving and restoring directly, changes nothing; doses planned during a longer pause are not missed; doses at the same time are all reachable; the filter shows the right doses |
| 3.4 Reminders | Notification service behind a protocol; schedule local notifications; update them when a schedule changes, a dose is logged or a dog is archived or restored; schedule the nearest first to stay within iOS's limit of 64; follow the reminder chosen for each medication | - | Correct times, updates after changes, none for archived dogs, never more than 64; right time for 10 and 30 minutes before; no notification when the reminder is off |
| 3.5 Notification access | Request permission and read its status | Prompt with a reason the first time a medication with a reminder is saved, and a notice in Medication when notifications are off; Turn on asks for permission if iOS has not asked yet, and otherwise opens Settings | Each permission status gives the right state, also after "Not now"; checked on a real device |

**Done when:** reminders arrive on a real device, and a missed dose is clearly shown.

### Step 4: Beta

**Goal:** real dog owners can use the app and give feedback.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 4.1 Accessibility | - | Dynamic Type, VoiceOver labels, contrast and dark mode, which is drawn in the Porslin mörkt tab; Porslin relies on soft shadows, so add clear edges with Increase Contrast; VoiceOver can read the clock face as a list | Manual check with VoiceOver, the largest text size and Increase Contrast |
| 4.2 TestFlight | Apple Developer Program, signing, version numbers and upload | App icon and launch screen | Install and run on a real device with iOS 17; what the simulator cannot show about the camera: it opens and takes a photo of a receipt, the button in the dialog opens MediDog's own page in the phone's settings, and the dialog is right when Screen Time restricts the camera |
| 4.3 User testing | Fix reported bugs | Improve what confuses testers | Dog owners try the main flows; add a test for each fixed logic bug |
| 4.4 README | - | - | - |

The README covers screenshots, key decisions and what was left out.

**Done when:** testers can use expenses and medications without help, and no known serious bugs remain.

### Step 5: Upcoming events

**Goal:** everything that is coming up is visible in one place.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 5.1 Event schedule | `Event` model and repository, with optional recurrence every day, week, month or year, or a custom interval such as every fifth week; a single occurrence can differ from the series; calculate the next date | - | Recurrence, month ends, leap years; custom intervals, also across month ends and leap years; a changed occurrence does not affect the others |
| 5.2 Manage events | Create, update, delete and complete events; six types; an amount is required for insurance; a new event cannot be in the past, but an event that has passed keeps its date when it is edited; an event that has passed without being completed stays in its month, marked as not done | The Calendar tab: a month calendar to browse at the top and a list of upcoming events below it; recurring events are shown in every month; one sheet to add and edit, where the fields follow the type, such as time for visits and amount for insurance; for a recurring event the app asks whether a change applies only to this one or also to all upcoming ones | Sorting; completing a recurring event gives the next date; changing or deleting all upcoming occurrences keeps the completed ones, gives no duplicates and leaves the expenses unchanged; completing can be undone; the right fields are required for each type; filter per dog |
| 5.3 Event reminders | Share the notification limit with medications, with doses first; events that recur every day also count toward the limit of 64 | Five reminder choices in the event form; 1 hour before is only shown when the event has a time; the same prompt the first time an event with a reminder is saved, if the user has not seen it, and the same notice above the list in Calendar | Combined limit and priority; an event without a time gives its reminder at 09:00; a reminder whose time has passed is not scheduled; daily events do not push out doses |
| 5.4 Insurance payments | Create an expense when a payment is marked as paid; the amount and the dog come from the event and the category is insurance; the expense stores the event and the occurrence; undoing the payment deletes that expense, also if it has been edited | "Mark as paid" action with confirmation | One payment creates exactly one expense, with the right amount, dog and category; undoing it leaves none; undo works even if the user has already deleted the expense; other expenses are never deleted |

**Done when:** recurring events produce the right next date, and all tests pass.

### Step 6: App Store

**Goal:** the app is publicly available on iPhone.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 6.1 Store material | Privacy policy and privacy details | Screenshots and texts in Swedish and English | - |
| 6.2 Release | Submit for App Store review | - | Full manual check of the release build on iPhone |

**Done when:** the app is live in the App Store.

### Step 7: iCloud sync

**Goal:** the user's data is the same on every device, and the app still works offline.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 7.1 Turn on sync | Connect the SwiftData store to CloudKit; update open screens when changes arrive from another device | - | Existing data is kept after the update; an incoming change reaches an active observation; an expense that arrives before one of its dogs has the wrong shares until that dog arrives, and then the right ones |
| 7.2 Duplicates | Merge dose logs that match on medication and planned time | - | Same dose logged on two devices gives one log |
| 7.3 Sync status | Read the iCloud account status; detect when iCloud storage is full | iCloud status in settings, with help when signed out or out of storage | Each account status and full storage give the right state |
| 7.4 Offline use | - | - | Manual check: two devices edit offline and then reconnect |
| 7.5 Release | Deploy the CloudKit schema to production; update the privacy policy and privacy details | - | Sync works in a TestFlight build |

**Done when:** two devices show the same data after both have been offline.

## After the iPhone MVP

iPad and Mac wait until there is an MVP for iPhone. Neither has a design yet, so each one starts with that.

| Part | Logic | UI | Tests |
| --- | --- | --- | --- |
| iPad app | - | Layouts for a larger screen and for landscape | Existing tests pass on iPad |
| Mac app | Mac destination; separate iOS-only code | Sidebar with the same four parts as the tabs, menus and keyboard shortcuts | Existing tests pass on Mac |
| Receipts on Mac | Import images from files | File picker and drag and drop | Valid files are imported, unsupported files are rejected |
| Release | Submit for App Store review | Screenshots for each device | Full manual check of the release build on each device |

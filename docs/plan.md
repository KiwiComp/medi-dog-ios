# MediDog: build plan

MediDog is a local-first SwiftUI app that helps dog owners keep track of expenses, medications and vet care. It is built in seven steps, and each step ends with a working app.

## Roadmap

| Step | Focus | Result |
| --- | --- | --- |
| 1 | Expenses | Log expenses and see totals per month and category |
| 2 | Receipts and polish | Attach receipts, with clear texts and error handling |
| 3 | Medications | Dose schedule, reminders and check-off |
| 4 | Beta | Accessible, documented and tested by dog owners |
| 5 | Upcoming events | Vet visits, vaccinations and insurance in one list |
| 6 | Mac and App Store | Mac version and public release |
| 7 | iCloud sync | Same data on all of the user's devices |

The steps are done in order. If time runs short, cut features rather than tests or polish.

**Not planned:** accounts, own backend, family sharing and Android.

## Technical decisions

The architecture is described in `docs/agents/architecture-principles.md`. The app works fully offline, with SwiftData as its only database. The stored models follow CloudKit's rules from day one, so sync can be added in step 7 without a redesign.

- **Minimum version:** iOS 17. Avoid APIs that require iOS 18 or later, or provide a fallback.
- **Languages:** Swedish and English, using a String Catalog from step 1.
- **Structure:** one app target and one local package, `AppCore`, with the modules `AppDomain` (app models, protocols, calculations) and `AppData` (SwiftData and system services).
- **UI:** SwiftUI. Each screen has a Route, a stateless Screen and, when it needs one, a ViewModel.
- **Data flow:** ViewModels read and write through repository protocols. SwiftData is never visible outside `AppData`, so `@Query` is not used.
- **Logic:** totals and dose schedules live in `AppDomain`, separate from views and storage, and are tested with Swift Testing.
- **Money:** `Decimal`, never `Double`. All amounts are in Swedish kronor (SEK), whatever the device's region is.
- **Several dogs:** the user can add several dogs and switch between them. Expenses and totals show the selected dog. Today's doses and upcoming events show all dogs, with the dog's name on each row.
- **Archived dogs:** a dog is archived instead of deleted. It is hidden and gives no reminders, but its history is kept and it can be restored.
- **CloudKit-ready storage:** every attribute has a default or is optional, every relationship is optional, and nothing uses `@Attribute(.unique)`.
- **Receipt photos:** stored with `@Attribute(.externalStorage)` and loaded separately from the expense.

### Data model

Each expense, medication and event belongs to a dog, and each dose log belongs to a medication. All models also have `id` (UUID) and `updatedAt`. Each one is a plain struct in `AppDomain`, with a matching entity (such as `ExpenseEntity`) in `AppData`. The receipt photo is stored only in the entity and is not a field in the struct.

| Model | Fields | Added in |
| --- | --- | --- |
| `Dog` | name, birth date, archived date | Step 1 |
| `Expense` | amount, category, date, note | Step 1 |
| `Expense` | receipt photo (only in `ExpenseEntity`) | Step 2 |
| `Medication` | name, dose, instructions, start date, end date, times of day | Step 3 |
| `DoseLog` | planned time, status (given or skipped), logged time | Step 3 |
| `Event` | type, date, recurrence, reminder | Step 5 |

Only handled doses are stored. Upcoming and missed doses are calculated from the schedule, so changing it leaves no outdated records.

## Steps

A dash (-) means that nothing is needed in that column.

### Step 1: Expenses

**Goal:** an owner can log what the dog costs and see where the money goes.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 1.1 Project setup (done) | Xcode project, Git repository, `AppCore` package with the `Database` actor, String Catalog, shared scheme that runs all tests | - | A write reaches an active observation; a failed write changes nothing |
| 1.2 Dog profiles | `Dog` model, entity, repository and first schema; create, update, archive and restore; remember the selected dog | Dog list, switching dog, profile view, add and edit form, archived dogs | Dog is saved, updated, archived and restored; archiving the selected dog selects another |
| 1.3 Manage expenses | `Expense` model, categories and repository; create, update and delete; validate the amount | Expense list, add and edit form, swipe to delete | Create, update and delete; invalid amounts are rejected |
| 1.4 Totals | Sum per dog, month and category with `Decimal` | Summary with a month picker | Totals, several dogs, month boundaries, decimal amounts, empty months |

**Done when:** expenses survive a restart, totals are correct and all tests pass.

### Step 2: Receipts and polish

**Goal:** logging an expense is quick and easy to understand.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 2.1 Receipt photos | Add the photo to `ExpenseEntity`; compress and store the image; set `updatedAt` when the photo changes; remove it with the expense | Camera and photo picker, thumbnail, full-screen view; reload the photo when `updatedAt` changes | Image is saved, replaced and removed; replacing it changes `updatedAt` |
| 2.2 Camera access | Read the permission status | Explanation with a link to Settings when access is denied | Each permission status gives the right state |
| 2.3 Empty states and errors | Map errors to messages the user can act on | Empty states and error messages in both languages | Each error gives the right message |
| 2.4 Local formats | Parse and format amounts and dates by locale, with SEK as the currency | Localized amounts and dates in lists and forms | Swedish and English formats, comma and period as decimal separator, SEK in every region |

**Done when:** a new user can log an expense with a receipt without any explanation.

### Step 3: Medications

**Goal:** an owner knows which medicine to give, how and when, and whether it has been given.

The app records the vet's instructions. It never suggests a dose.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 3.1 Dose schedule | `Medication` and `DoseLog` models and repository; calculate upcoming and missed doses | - | Changed schedules, end dates, midnight, daylight saving time |
| 3.2 Manage medications | Create, update and end a medication; validate dates and times | Medication list, detail view with instructions, add and edit form | Validation; ending a medication keeps its history |
| 3.3 Log doses | Mark a dose as given or skipped; undo | Today view for all dogs with upcoming, given, skipped and missed doses | Status changes, undo, no double logging |
| 3.4 Reminders | Notification service behind a protocol; schedule local notifications; update them when a schedule changes, a dose is logged or a dog is archived or restored; schedule the nearest first to stay within iOS's limit of 64 | - | Correct times, updates after changes, none for archived dogs, never more than 64 |
| 3.5 Notification access | Request permission and read its status | Prompt with a reason, and a notice when notifications are off | Each permission status gives the right state |

**Done when:** reminders arrive on a real device, and a missed dose is clearly shown.

### Step 4: Beta

**Goal:** real dog owners can use the app and give feedback.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 4.1 Accessibility | - | Dynamic Type, VoiceOver labels, contrast and dark mode | Manual check with VoiceOver and the largest text size |
| 4.2 TestFlight | Apple Developer Program, signing, version numbers and upload | App icon and launch screen | Install and run on a real device with iOS 17 |
| 4.3 User testing | Fix reported bugs | Improve what confuses testers | Dog owners try the main flows; add a test for each fixed logic bug |
| 4.4 README | - | - | - |

The README covers screenshots, key decisions and what was left out.

**Done when:** testers can use expenses and medications without help, and no known serious bugs remain.

### Step 5: Upcoming events

**Goal:** everything that is coming up is visible in one place.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 5.1 Event schedule | `Event` model and repository, with optional recurrence; calculate the next date | - | Recurrence, month ends, leap years |
| 5.2 Manage events | Create, update, delete and complete events | Upcoming list for all dogs, add and edit form for vet visits, vaccinations and insurance | Sorting; completing a recurring event gives the next date |
| 5.3 Event reminders | Share the notification limit with medications, with doses first | Reminder choice in the event form | Combined limit and priority |
| 5.4 Insurance payments | Create an expense when a payment is marked as paid | "Mark as paid" action with confirmation | One payment creates exactly one expense |

**Done when:** recurring events produce the right next date, and all tests pass.

### Step 6: Mac and App Store

**Goal:** the app is publicly available on iPhone and Mac.

| Substep | Logic | UI | Tests |
| --- | --- | --- | --- |
| 6.1 Mac app | Mac destination; separate iOS-only code | Sidebar layout, menus and keyboard shortcuts | Existing tests pass on Mac |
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

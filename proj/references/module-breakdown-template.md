# <Module> — Module breakdown

> Detailed breakdown for implementation and acceptance. The final spec is still `docs/RequirementsOutline.md` §<section>.

## 1. Capabilities to deliver
- The user can … (3–7 lines, each verifiable)

## 2. Users and screens
- Place in the navigation; the button or shortcut that opens the task.
- Components: list, cards (number of lines), form or input page, filters, search.
- States: empty, loading, error, saving; accessibility labels.

## 3. Flows and states
### 3.1. Add
1. …
### 3.2. Edit, delete, go back
- The draft is kept when …; cancelling a delete loses no data; going back with the keyboard open only hides the keyboard.

## 4. Fixed business rules
- Values: <unit, type, limits>. Dates: <format, whether future dates are allowed>.
- Order: <primary and secondary sort keys; creation time set by the server and never changed>.
- Relations: <soft delete, restore, references to other records, block deletion while referenced>.
- Totals and statistics: <which totals are independent of filters>.

## 5. Data contract
| Entity.field | Type | Constraints | Notes |
|---|---|---|---|
| `<entity>.owner_id` | id | required; owner authorization at the data layer | |
| `<entity>.<ref>_id` | id | must have the same owner | blocks cross-account references |
| `<entity>.created_at` | timestamp | set by the server, unchanged on edit | |

- Migrations or rule changes needed: <…> · Client-side validation: <which schema>.

## 6. Upgrades and limits
- Old data missing new fields: <how it's read, how it's displayed>.
- Limits: <offline, realtime, …>.

## 7. Acceptance criteria
| ID | Scenario | Result |
|---|---|---|
| AC-01 | New account | … |
| AC-02 | Invalid / boundary input | Not saved, data kept for editing |
| AC-03 | Add 3 records, reload, edit the first | Correct order, editing doesn't push the old record to the top |
| AC-04 | Another account tries to access | The backend denies reads and writes |
| AC-05 | Network error while saving | No false success, no duplicate write, draft kept |
| AC-06 | Native: back, calendar, keyboard (needs a device) | … |

## 8. Handover
- Code, migrations or rules with authorization tests, unit tests, E2E, deployment docs if any.
- State clearly what was checked and what is unverified in the real environment.

# ox_lib UI Test

A test suite for checking which of **`ox_lib`'s functions and UI** actually work. Open one menu and click through the tests one at a time — no commands to memorise and no test code to write.

- **Resource name:** `ox_lib_uitest`
- **Requires:** [`ox_lib`](https://overextended.dev/docs/ox_lib) (must load before this resource)
- **Single command:** `/oxtest` (or the `F7` key)

---

## What this script is

A client/server resource that wraps calls to `ox_lib` into **18 tests**, grouped into 5 categories. Each run reports back with one of:

| Status | Meaning |
| --- | --- |
| ✅ PASS | The function behaved as expected |
| ❌ FAIL | The function did not work / did not meet the condition (the message says why) |
| ➡ SKIP | Skipped because a precondition is missing (e.g. you are not in a vehicle) |

Results appear in three places at once: the **notify**, the **F8 console**, and the **menu** (per-test icon and colour).

---

## Features

- **One menu for everything** — `/oxtest` or `F7` opens the menu; no other commands needed.
- **Summary at the top** — `Summary: x pass / y fail / z skip` plus how many of the total have a result.
- **5 categories** — go straight to the system you want to test.
- **Run a single test** — click the entry inside a category.
- **Run all in this category** — runs every test in that category in sequence.
- **Run all tests** — runs all 18 in one go.
- **Test options** — edit the text and duration the tests use (notify title, dialog content, context menu text, metadata, progress bar label and duration).
- **Clear results** — resets every status back to "Not tested".
- **Menu reopens automatically** — after a run the menu comes back with the result: single tests and "Run all in this category" return to the **same category**, while "Run all tests" returns to the **main menu** (for the overall summary).
- **Server-side check from the menu** — the `server (ox_lib)` test calls a callback to check `ox_lib`'s state/version on the server.

---

## Installation

1. Place this resource folder in your server's `resources/` directory.
2. Make sure `ox_lib` exists and loads **before** this resource in `server.cfg`:

   ```cfg
   ensure ox_lib
   ensure ox_lib_uitest
   ```

   (Use your actual folder name after `ensure`.)

3. Restart the server, or run in the console:

   ```
   refresh
   ensure ox_lib_uitest
   ```

4. Join the game and type `/oxtest` — a successful load shows an `ox_lib test ready` notification with the `ox_lib` version.

---

## Usage

### Opening the menu

| Method | What it does |
| --- | --- |
| Type `/oxtest` | Opens the main menu |
| Press `F7` | Opens the main menu (rebind under Settings → Keybinds → `Open the ox_lib test menu`) |

> `/oxtest` is registered on the server and sends an event to the client to open the menu. Typing it in the **server console** does not open anything (the menu is client-side); the console prints a note explaining that.

### Main menu

```
Summary: 3 pass / 0 fail / 0 skip      <- overall summary (not clickable)
▶ Run all tests                        <- runs all 18
✏ Test options                         <- edit the text/durations used by tests
🧹 Clear results                       <- clears all results
Notifications & Text UI (2)            <- enter a category
Dialogs & Input (3)
Progress bars (2)
Menus (3)
World & Utility (8)
```

Each category row shows `x/y tested` plus only the non-zero counts after it (for example `2/4 tested · 1 pass · 1 fail`; a category with no results is just `0/4 tested`) and turns red as soon as anything in it has failed.

### Category sub-menu

```
Summary: ...                           <- summary for that category
▶ Run all in this category             <- runs every test in this category
⬜ notify / ✅ textui / ...            <- run a single test
```

Clicking a test runs it immediately (a single click). When the test finishes the menu reopens in **the same category**, not the main menu, so the row you clicked stays where it was and the next test is one click away.

Avoid clicking repeatedly while a test is still running: during that window you get `Another test is already running, wait for it to finish` and the click does nothing.

### Where the menu returns after a run

| You click | It reopens at |
| --- | --- |
| A single test | That test's category |
| `▶ Run all in this category` | That category |
| `▶ Run all tests` | Main menu (overall summary) |
| `✏ Test options` then confirm | Main menu |
| `F7` or `/oxtest` | Main menu |

### Test options

Edits the text used by the tests, 12 fields in total:

- Notification title / description
- TextUI text
- Alert dialog header / content
- Context menu title, first button name, button description, metadata label/value
- Progress bar label and duration (ms)

Press the dialog's confirm button (the default confirm button of `lib.inputDialog`) and the values are used from the next test run; the menu then reopens at the main menu. Cancelling shows `Options unchanged` and keeps the current values.

These values live in memory only — nothing is written to disk, so restarting the resource restores the defaults.

---

## All 18 tests

### Notifications & Text UI
| Name | What it tests |
| --- | --- |
| `notify` | `lib.notify` in all 4 types (success / error / warning / inform) |
| `textui` | `lib.showTextUI` / `lib.isTextUIOpen` / `lib.hideTextUI` |

### Dialogs & Input
| Name | What it tests |
| --- | --- |
| `alertDialog` | `lib.alertDialog` with confirm / cancel buttons |
| `inputDialog` | `lib.inputDialog` with every field type (input, number, checkbox, select, multi-select, slider, color, date, time, textarea) |
| `skillCheck` | `lib.skillCheck` key-press minigame |

### Progress bars
| Name | What it tests |
| --- | --- |
| `progressBar` | `lib.progressBar` (cancellable with ESC) |
| `progressCircle` | `lib.progressCircle` |

### Menus
| Name | What it tests |
| --- | --- |
| `context menu` | `lib.registerContext` / `lib.showContext` / `lib.hideContext` plus disabled button, metadata, sub-menu, progress bar |
| `menu (keyboard)` | `lib.registerMenu` / `lib.showMenu` — checkbox, scroll, `onSelected` callback |
| `radial menu` | `lib.addRadialItem` / `lib.registerRadial` / `lib.removeRadialItem` through ox_lib's radial key (default `Z`), plus sub-menu navigation |

### World & Utility
| Name | What it tests |
| --- | --- |
| `points` | `lib.points.new` + `onEnter` + `remove()` |
| `zones` | `lib.zones.box` + `onEnter` + `remove()` |
| `streaming` | `lib.requestModel` / `lib.requestAnimDict` |
| `callback` | `lib.callback.await` round trip client ↔ server |
| `server (ox_lib)` | Checks server-side `ox_lib` through a callback (state / version) |
| `timer` | `lib.timer` firing a callback after a delay |
| `math / table` | `lib.math.round` / `lib.table.contains` |
| `vehicleProperties` | `lib.getVehicleProperties` (must be in a vehicle, otherwise SKIP) |

---

## Reading the log

Open the console with `F8` in game; lines look like this:

```
[test] >>> notify
[test] [PASS] notify: Showed all 4 notification types
[test] [FAIL] skillCheck: ...
[test] [SKIP] vehicleProperties: Not in a vehicle - sit in one and run this test again
```

Use `[PASS]` / `[FAIL]` / `[SKIP]` to filter while searching (plain text on purpose — the game console does not render emoji).

---

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| Typing `/oxtest` in the server console does nothing | The menu is client-side UI, so type it in the in-game chat (the console prints a warning) |
| `/oxtest` opens nothing | Check F8 for an error, and confirm `ox_lib` loads before this resource |
| Old commands still show up | The resource has not been restarted — `refresh` then `ensure` again |
| Every test fails at once | `ox_lib` is not started, or `@ox_lib/init.lua` is missing from `shared_scripts` |
| `vehicleProperties` comes back SKIP | You are not in a vehicle — get in and run that test again |
| `radial menu` waits and then fails | The test adds two items to the global radial and waits for you to open it; press ox_lib's radial key (default `Z`) and pick `Test` (or `Sub` to test the sub-menu). Nothing appearing means the radial is disabled by another resource or the key was rebound |
| `radial menu` reports no radial API | Your `ox_lib` build predates `lib.addRadialItem` / `lib.registerRadial` — update `ox_lib` |
| `server (ox_lib)` fails | The server did not reply — check that `server/main.lua` is running |

---

## File layout

```
fxmanifest.lua     manifest (loads @ox_lib/init.lua as a shared script)
client/main.lua    menu, all 18 tests, runner and summary
server/main.lua    /oxtest command plus the callbacks used by the tests
```

> Note: this resource only **tests that `ox_lib` works**. It adds no game features and stores nothing in a database.

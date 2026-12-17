---
id: 4
type: story
title: "A person manages categories in a grid"
parent: epic-spending-tracking
covers: [REQ-07, REQ-08, REQ-09]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: [3]
refined: true
hitl: false
risk: medium
translated: true
---

# A person manages categories in a grid

## Description

The categories page becomes a grid of icons with names, and adding and editing move to separate pages. The look (colours, fonts, buttons) stays ours. New compared to story 2: an existing category can be changed.

## Rules

- **Grid:** each category is a round icon in its colour with the name under it; four in a row on a phone. The order is the same as now. A separate "+" button leads to adding.
- **Adding:** a separate page with name, icon and colour. The icon and colour may be left unchosen, then they are assigned automatically. After saving, the person returns to the grid.
- **Editing:** pressing a category opens its page; name, icon and colour can be changed, also for a starting category. The name is 1–100 characters, not repeated regardless of case. Operations and remembered payees stay with the category.
- **A renamed starting category** is still suggested during statement import, as before.
- **Deleting:** only from the editing page, by the same rules as now (with operations — first choose where to move them).
- **Going back without saving** changes nothing.

## Case matrix

| ID | Scenario | Input | Expected |
|----|----------|------|------------|
| REQ-07 | A new category | Name, icon, colour | In the grid, with them |
| REQ-07 | Name only | — | Icon by name, the least used colour |
| REQ-07 | The name exists, is empty or too long | — | An explanation by the field, nothing saved |
| CAT-1 | Change of name, icon, colour | New values | Visible in the grid, operations and dashboard |
| CAT-1 | Another category's name | Any case | Refused |
| CAT-1 | The same name in another case | — | Saved |
| CAT-2 | Import after renaming «Продукти» (groceries) | A supermarket row | The renamed one is suggested |
| REQ-08, REQ-09 | Deleting | Empty; with operations | As in story 2; after deleting — the grid |
| INV-1 | A second account | The address of another's category | "Not found", nothing changed |
| INV-2, INV-3 | English, phone | — | Translated; every icon and colour has a name for a screen reader |

## Out of scope

- "Expenses / Income" tabs: only expenses have categories.
- A planned amount per month: category limits are outside the epic.
- Changing the order of categories.

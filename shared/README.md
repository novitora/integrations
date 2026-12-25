# Shared

What every integration takes from one place, so the same tool has the same name everywhere.

| File | What it is |
|---|---|
| `actions.json` | The actions: names, texts, the fields shown first, and a test for each. `limits` are the longest texts the strictest platform takes, in characters |
| `sample-files.json` | Public addresses of the files the tests in `actions.json` name |
| `logos/icon.svg`, `logos/icon-512.png` | The icon: a white N on a navy square with round corners |
| `logos/mark.svg` | The N alone, in navy |

A folder copies what it needs when it is built. Nothing is imported from here at run time. The logos are not under the MIT licence: [NOTICE](../NOTICE).

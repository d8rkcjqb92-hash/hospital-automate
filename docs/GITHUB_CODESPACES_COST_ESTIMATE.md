# GitHub Codespaces cost estimate

**Pricing is not guaranteed.** The figures below were read on 2026-12-18 from GitHub's page
["GitHub Codespaces billing"](https://docs.github.com/en/billing/concepts/product-billing/github-codespaces).
GitHub changes prices and allowances; **verify every number on that page before relying on it**.
Machine RAM and disk sizes were taken from your brief (2-core/8 GB, 4-core/16 GB) and the
`hostRequirements` in `.devcontainer/devcontainer.json`; confirm them in the machine picker.

## What is billed

| Component | Unit | Rate (as read 2026-12-18) |
|---|---|---|
| Compute, 2-core | per hour the Codespace is *active* | $0.18 (counts as 2 core-hours) |
| Compute, 4-core | per hour active | $0.36 (counts as 4 core-hours) |
| Storage | per GB-month, for as long as the Codespace *exists*, **including while stopped** | $0.07 |

Included monthly quota for a personal account:

| Plan | Compute | Storage |
|---|---|---|
| GitHub Free | 120 core-hours | 15 GB-month |
| GitHub Pro | 180 core-hours | 20 GB-month |

Codespaces is not billed per seat for a personal repository: usage is charged to the account
that owns the Codespace, after the included quota. Organizations and enterprises do not get the
included quota.

## Core-hours

`core-hours = hours active x cores`

- 2-core: 1 hour = 2 core-hours, so 120 core-hours = **60 hours** per month.
- 4-core: 1 hour = 4 core-hours, so 120 core-hours = **30 hours** per month.
- A running Codespace counts until it stops (manually or at the idle timeout), even if you are not typing.

Both machine types work out to $0.09 per core-hour ($0.18 / 2 and $0.36 / 4), so the overage cost is simply `(core-hours used - quota) x $0.09`, whichever machines you used.

## Estimates (Free plan, compute only, arithmetic from the rates above)

| Pattern | Machine | Hours/month | Core-hours | Over 120 | Compute cost |
|---|---|---|---|---|---|
| Light: 10 h/week | 2-core | ~43 | 86 | none | **$0** |
| Regular: 20 h/week | 2-core | ~87 | 174 | 54 | 27 h x $0.18 = **$4.86** |
| Mixed: 20 h/week, 25% of it on 4-core | 2-core 65 h + 4-core 22 h | 87 | 130 + 88 = 218 | 98 | 98 core-hours x $0.09 = **$8.82** |
| Heavy: 20 h/week | 4-core | ~87 | 348 | 228 | 57 h x $0.36 = **$20.52** |

Pro plan: subtract 180 core-hours instead of 120 (so "Regular" 2-core becomes $0).

## Storage

The dev container image, PostgreSQL and Redis images, `node_modules`, the Python virtualenv
and the repository are stored. Expect roughly 6-10 GB; Flutter plus the Android SDK add several
GB more (estimate, not measured). Billed as GB-months:

| Average stored | GB-months | Cost on Free (15 included) |
|---|---|---|
| 10 GB, all month | 10 | $0 |
| 20 GB, all month | 20 | 5 x $0.07 = $0.35 |

Storage is small next to compute, but it keeps running while a Codespace is stopped. Delete
Codespaces you do not need.

## 2-core versus 4-core

Estimated memory for the full stack (PostgreSQL ~0.2 GB, Redis ~0.05 GB, Django ~0.3 GB,
Vite ~0.5 GB, Celery worker + beat ~0.4 GB, browser VS Code server and extensions ~1.5 GB)
is about 3 GB: **2-core / 8 GB should run everything comfortably** except Gradle/Android
builds and the heaviest test runs. These are estimates, not measurements; measure with
`free -h` and `docker stats` in your first session. Use 4-core / 16 GB when:

- building the Android APK (Gradle daemon plus compiler needs several GB),
- running Playwright end-to-end tests,
- the full backend suite feels slow (it runs serially: Django's `--parallel` fails on this project).

## Controlling spending

1. Stop the Codespace when you finish; lower the idle timeout (Settings > Codespaces).
2. Set a spending limit at $0 or a small cap (Settings > Billing and licensing > Budgets and alerts). Verify the current default on GitHub; at the limit, usage beyond the included quota is blocked.
3. Use 2-core by default; change the machine type only for builds.
4. Delete old Codespaces; shorten the retention period.
5. Do not enable prebuilds (they consume storage and Actions minutes).
6. Check usage at Settings > Billing and licensing > Usage.

# EINV ERP — UI/UX Standardization Plan

**Goal:** Eliminate all inline `style=` overrides, enforce uniform component patterns,  
and make every page feel like it was built by the same hand.

**Method:** Phased — each phase targets a specific component tier,  
produces updated files, and ships as a drop-in zip. No schema changes in any phase.

**Token budget per phase:** ≤ 15–20 K tokens of code output.

---

## Audit Summary — What Is Wrong Today

| Category | Problem | Affected Files |
|---|---|---|
| **Filter toolbar** | Uses raw `<div style="display:flex;gap:10px…">` instead of `.filter-bar` | billing, expense, salary/advance, salary/monthly, resin, work_order |
| **Filter inputs** | Hardcoded `style="width:110px"` / `style="min-width:160px"` on `form-control` | billing, expense, activity_log, salary/advance, salary/monthly, resin, material |
| **Stat/KPI cards** | Built as `<div class="card" style="flex:1;min-width:160px;padding:14px 18px">` instead of `.stat-card` | salary/advance, salary/ledger, billing/statement, supplier_ledger/statement |
| **Modal sizing** | quotation uses raw `style="max-width:900px"` inline instead of `.modal-lg` / `.modal-xl` | quotation/index |
| **Page-header actions** | `style="display:flex;gap:8px"` on the right-hand button group | billing, expense, work_order |
| **Spacing utilities** | Scattered `style="margin:0"`, `style="margin-top:16px"` instead of `.m-0`, `.mt-2` | all modules |
| **Typography helpers** | Mix of `style="font-size:12px"`, `style="font-weight:700"`, `.text-muted`, `.c-text3` | salary, supplier_ledger, settings |
| **Missing utility classes** | No `.d-flex`, `.align-center`, `.gap-*`, `.flex-wrap` — forces inline flex everywhere | app.css |
| **Inconsistent section gaps** | Cards stacked with `style="margin-top:16px"` or `style="margin-bottom:16px"` | settings, billing, coa |
| **Form grid** | Modal bodies use raw `<div style="display:grid;grid-template-columns:…">` | users/profile, quotation |

---

## CSS Variable Additions (Phase 1 prerequisite, go into `:root`)

```css
/* ── Spacing scale ──────────────────────── */
--sp-1:  4px;
--sp-2:  8px;
--sp-3: 12px;
--sp-4: 16px;
--sp-5: 20px;
--sp-6: 24px;

/* ── Input / control sizes ──────────────── */
--input-h:      36px;   /* standard input height */
--input-h-sm:   30px;   /* compact / filter input */
--input-fs:     14px;   /* input font-size */
--label-fs:     12px;   /* form-label font-size */
```

---

## Phase 1 — Design Tokens + Utility Classes (`app.css` only)

**Deliverable:** Updated `assets/css/app.css`  
**Scope:** No PHP changes — pure CSS additions and fixes.

### 1.1 Add missing flex utilities

```css
.d-flex        { display: flex; }
.d-grid        { display: grid; }
.flex-wrap     { flex-wrap: wrap; }
.flex-col      { flex-direction: column; }
.align-center  { align-items: center; }
.align-end     { align-items: flex-end; }
.justify-end   { justify-content: flex-end; }
.justify-between { justify-content: space-between; }
.gap-1  { gap: 4px; }
.gap-2  { gap: 8px; }
.gap-3  { gap: 10px; }
.gap-4  { gap: 12px; }
.gap-5  { gap: 16px; }
.gap-6  { gap: 20px; }
.flex-1 { flex: 1; }
```

### 1.2 Add input-width helpers (replaces hardcoded `style="width:Xpx"`)

```css
.w-80   { width: 80px; }
.w-100  { width: 100px; }
.w-110  { width: 110px; }
.w-130  { width: 130px; }
.w-140  { width: 140px; }
.w-160  { width: 160px; }
.w-200  { width: 200px; }
.w-full { width: 100%; }
.min-w-0 { min-width: 0; }
```

### 1.3 Standardize `.form-control` height

```css
.form-control {
  height: var(--input-h);       /* ADD: enforce 36px height */
  /* existing properties unchanged */
}
textarea.form-control { height: auto; min-height: 80px; }
```

### 1.4 Add `.form-control-sm` for compact filter inputs

```css
.form-control-sm {
  height: var(--input-h-sm);    /* 30px */
  padding: 4px 9px;
  font-size: 12px;
}
```

### 1.5 Fix spacing utilities (resolve duplicate mt-2/mt-4 both = 16px)

```css
/* Remove current mt-3 (12px) — re-map to 12px consistently */
.mt-3  { margin-top: 12px; }   /* keep */
.mb-3  { margin-bottom: 12px; } /* add */
.mt-4  { margin-top: 16px; }   /* fix: was same as mt-2 */
.mb-4  { margin-bottom: 16px; }
.gap-card { gap: 14px; }        /* standard gap between .card siblings */
```

### 1.6 Add `.stats-row` layout container (replaces ad-hoc flex on stat cards)

```css
.stats-row {
  display: flex;
  gap: 14px;
  flex-wrap: wrap;
  margin-bottom: 14px;
}
.stats-row > .stat-card {
  flex: 1;
  min-width: 150px;
}
```

### 1.7 Add `.page-header-actions` (replaces `style="display:flex;gap:8px"`)

```css
.page-header-actions {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
```

### 1.8 Harden `.filter-bar` (existing class, add `filter-bar-card` wrapper)

```css
/* Wrapper card for filter bars — adds standard card padding */
.filter-bar-card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 14px 16px;
  margin-bottom: 14px;
}
```

---

## Phase 2 — Core Layout Pages (billing, expense, activity_log, coa)

**Deliverable:** 4 PHP files  
`modules/billing/index.php` · `modules/expense/index.php`  
`modules/activity_log/index.php` · `modules/coa/index.php`

### Changes per file

#### `billing/index.php`
- Replace `<div style="display:flex;gap:8px">` → `<div class="page-header-actions">`
- Replace filter container `<div style="display:flex;gap:10px;flex-wrap:wrap;align-items:flex-end">` → `<div class="filter-bar">`
- Replace `style="margin:0;flex:1;min-width:160px"` on form-group → `class="form-group m-0 flex-1"`
- Replace `style="margin:0;min-width:160px"` on form-group → `class="form-group m-0"`
- Move filter `<div class="card …">` → `<div class="card filter-bar-card p-0">` + inner `.filter-bar`

#### `expense/index.php`
- Same filter-bar migration
- Date inputs: remove `style="…"` → use `.form-control` (height already standardized)

#### `activity_log/index.php`
- Filter selects: remove `style="width:140px"` → use `class="filter-select"`
- Date inputs: remove `style="width:140px"` → same

#### `coa/index.php`
- Already uses `.filter-bar` — verify `.filter-select` usage is correct

---

## Phase 3 — Salary Module Pages (advance, monthly, employees, ledger)

**Deliverable:** 4 PHP files  
`modules/salary/advance.php` · `modules/salary/monthly.php`  
`modules/salary/employees.php` · `modules/salary/ledger.php`

### Changes per file

#### `salary/advance.php`
- **Stat cards** (lines 97–110): Replace `<div class="card" style="flex:1;min-width:160px;padding:14px 18px">` → proper `.stat-card` structure:
  ```html
  <div class="stat-card stat-card--warn">
    <div class="stat-label">Pending Advances</div>
    <div class="stat-value" id="sumPendingCount">—</div>
    <div class="stat-sub" id="sumPendingAmt">—</div>
  </div>
  ```
- Wrap stat cards in `<div class="stats-row">` instead of raw flex div
- Filter selects: remove `style="width:110px"` → add class `w-110`
- Remove `style="margin:0"` on form-groups → class `m-0`

#### `salary/monthly.php`
- Filter selects: `style="width:110px"` → class `w-110`; `style="width:140px"` → class `w-140`
- Summary inline number inputs (days/leave/OT): `style="width:56px"` → class `w-80 form-control-sm` (smallest meaningful size)
- Month summary bar: `style="margin-left:auto;font-size:13px"` → classes `ml-auto fs-13`

#### `salary/employees.php`
- Filter bar: `style="margin:0;flex:1;min-width:200px"` → class `form-group m-0 flex-1`
- Revision form: `style="display:none;border-top:…;margin-top:16px;padding-top:16px"` → class `hidden divider-top mt-2 pt-2` (add `.pt-2` to utility classes)

#### `salary/ledger.php`
- **KPI cards** (lines 170–183): Replace raw `<div class="card" style="flex:1;min-width:140px;padding:14px 18px">` → `.stat-card` pattern with `<div class="stats-row">`
- Avatar circle: move `style="width:52px;height:52px;border-radius:50%…"` → new CSS class `.emp-avatar`
- Typography inline styles → use `.fs-12`, `.fs-13`, `.fw-700`, `.c-text2`, `.font-mono`

---

## Phase 4 — Supplier Ledger + Material + Resin

**Deliverable:** 5 PHP files  
`modules/supplier_ledger/index.php` · `modules/supplier_ledger/statement.php`  
`modules/material/index.php` · `modules/resin/index.php`  
`modules/stock_in/index.php`

### Changes per file

#### `supplier_ledger/statement.php`
- **Stat cards** (lines 62–75): Already uses `.stat-card` class — verify inner markup uses `.stat-label`, `.stat-value`, `.stat-sub`
- Wrap in `<div class="stats-row">` inside `<div class="card filter-bar-card">`
- Table column widths: keep `style="width:Npx"` on `<th>` — these are layout hints not cosmetic

#### `supplier_ledger/index.php`
- Filter bar: wrap selects/inputs in `<div class="filter-bar">` inside card
- Totals panel: `style="width:260px;font-size:13px"` → class `fs-13` + CSS `.totals-panel { width: 260px; }`
- Modal width: already uses `.modal-xl`, `.modal-lg`, `.modal-sm` — **no change needed**

#### `material/index.php`
- Filter: `style="width:140px"` on select → class `w-140`
- Remove button: `style="width:36px;height:36px;padding:0"` → class `btn-icon-only`

#### `resin/index.php`
- Inline type input: `style="width:200px"` → class `w-200`
- Filter select: `style="width:140px"` → class `w-140`

#### `stock_in/index.php`
- Audit and remove any remaining inline form-group margin/flex overrides

---

## Phase 5 — Work Order + Quotation + Settings (high inline-style count)

**Deliverable:** 3 PHP files  
`modules/work_order/index.php` · `modules/quotation/index.php`  
`modules/settings/index.php`

These are the 3 highest inline-style-count files (129, 90, 74 occurrences).

### Changes per file

#### `quotation/index.php`
- **Critical:** Two modals use raw inline `style="background:var(--surface);border-radius:12px;max-width:900px…"` instead of `.modal-backdrop` + `.modal.modal-xl` pattern. Replace with standard modal structure:
  ```html
  <!-- BEFORE -->
  <div id="qModal" class="modal-scroll-wrap drawer-overlay">
    <div style="background:var(--surface);border-radius:12px;max-width:900px;…">
  
  <!-- AFTER -->
  <div id="qModal" class="modal-backdrop" style="display:none">
    <div class="modal modal-xl">
  ```
- Remove the third mini-modal (`style="background:var(--surface);border-radius:10px;padding:20px;…"`) → `.modal.modal-sm`
- Delete item table `style="width:100%;border-collapse:collapse;font-size:12px"` → class `data-table` inside `table-wrap`
- Totals container: `style="width:220px;font-size:13px"` → CSS class `.q-totals-panel`

#### `work_order/index.php`
- Filter controls: migrate to `.filter-bar` pattern
- Inline button divs: `style="display:flex;gap:8px"` → `.page-header-actions`
- Scattered inline font-size/color → use utility classes

#### `settings/index.php`
- Color swatch buttons: inline `style="width:28px;height:28px;…"` → CSS class `.color-swatch` (already exists in CSS — apply it)
- SVG icons inline: `style="width:14px;height:14px;stroke:currentColor;…"` → use existing icon classes
- Card spacing: `style="margin-top:16px"` → class `mt-2`
- Section dividers: replace inline styles with `.divider-top.mt-4.pt-4`

---

## Phase 6 — Users + Profile + Billing Statement (polish pass)

**Deliverable:** 4 PHP files  
`modules/users/index.php` · `modules/users/profile.php`  
`modules/billing/statement.php` · `modules/billing/print_invoice.php`

### Changes per file

#### `users/index.php`
- Avatar: `style="width:36px;height:36px;border-radius:50%;object-fit:cover;border:2px solid var(--border)"` → class `.user-avatar` (new CSS)
- Avatar initials: same inline styles → `.user-avatar.user-avatar--initials`
- Modal body: `style="padding:20px 24px"` → remove (`.modal-body` already has padding)

#### `users/profile.php`
- Profile grid: `style="display:grid;grid-template-columns:280px 1fr;gap:24px;max-width:900px"` → CSS class `.profile-grid`
- Avatar: `style="width:110px;height:110px;border-radius:50%;…"` → class `.profile-avatar`
- Card padding overrides: `style="padding:28px 20px"` → class `.card-profile-sidebar`, `.card-profile-main`

#### `billing/statement.php`
- Stat cards: already uses `.stat-card` from `pages.css` — migrate definition into app.css, remove duplicate from pages.css
- Grand total box: `.grand-total-box` / `.gt-inner` already defined — verify usage

---

## Phase 7 — `app.css` Final Cleanup + `pages.css` Consolidation

**Deliverable:** Updated `assets/css/app.css` + `assets/css/pages.css`

### 7.1 Merge relevant `pages.css` rules into `app.css`

Move into `app.css` (under new `/* ── Shared page components ── */` section):
- `.stat-card` (currently duplicated in `pages.css` with simplified version — remove duplicate)
- `.stat-label`, `.stat-value` from pages.css if not already in app.css
- `.inv-item-row`, `.pmt-row`, `.grand-total-box` block — keep in pages.css (billing-specific)

### 7.2 Add new component classes used in phases 2–6

```css
/* ── User avatar ─────────────────────────────── */
.user-avatar {
  width: 36px; height: 36px;
  border-radius: 50%;
  object-fit: cover;
  border: 2px solid var(--border);
  flex-shrink: 0;
}
.user-avatar--initials {
  background: var(--accent);
  color: #fff;
  display: flex; align-items: center; justify-content: center;
  font-weight: 700; font-size: .85rem;
}

/* ── Profile page grid ───────────────────────── */
.profile-grid {
  display: grid;
  grid-template-columns: 280px 1fr;
  gap: 24px;
  max-width: 900px;
}
@media (max-width: 700px) {
  .profile-grid { grid-template-columns: 1fr; }
}
.profile-avatar {
  width: 110px; height: 110px;
  border-radius: 50%;
  object-fit: cover;
  border: 3px solid var(--accent);
}

/* ── Employee avatar ─────────────────────────── */
.emp-avatar {
  width: 52px; height: 52px;
  border-radius: 50%;
  background: var(--accent);
  color: #fff;
  display: flex; align-items: center; justify-content: center;
  font-weight: 700; font-size: 1.1rem;
  flex-shrink: 0;
}

/* ── Padding utilities (new) ─────────────────── */
.pt-2  { padding-top: 16px; }
.pb-2  { padding-bottom: 16px; }
.px-4  { padding-left: 16px; padding-right: 16px; }
.ml-auto { margin-left: auto; }
```

### 7.3 Remove / replace dead patterns in app.css

- Remove the `/* legacy alias */` comment on `.text-muted` — consolidate to `.c-text3`
- Document which classes are deprecated with a `/* @deprecated use .c-text3 */` note
- Remove duplicate `.mt-2 = .mt-4 = 16px` ambiguity (already fixed in Phase 1)

---

## Component Standard Reference (use this in code review)

### ✅ Standard Filter Bar

```html
<div class="card filter-bar-card">
  <div class="filter-bar">
    <div class="form-group m-0 flex-1">
      <label class="form-label">Search</label>
      <input type="text" class="form-control" placeholder="…">
    </div>
    <div class="form-group m-0">
      <label class="form-label">Status</label>
      <select class="form-control filter-select">…</select>
    </div>
    <div class="form-group m-0">
      <label class="form-label">From</label>
      <input type="date" class="form-control w-140">
    </div>
    <button class="btn btn-ghost align-self-end">Refresh</button>
  </div>
</div>
```

### ✅ Standard KPI / Stat Row

```html
<div class="stats-row">
  <div class="stat-card stat-card--green">
    <div class="stat-label">Total Paid</div>
    <div class="stat-value" id="kpiPaid">—</div>
    <div class="stat-sub">this month</div>
  </div>
  <div class="stat-card stat-card--orange">
    <div class="stat-label">Pending</div>
    <div class="stat-value" id="kpiPending">—</div>
  </div>
</div>
```

### ✅ Standard Modal (small)

```html
<div class="modal-backdrop" id="myModal" style="display:none">
  <div class="modal modal-sm">
    <div class="modal-header">
      <h3 class="modal-title">Title</h3>
      <button class="modal-close" id="myModalClose" title="Close">…</button>
    </div>
    <div class="modal-body">
      <div class="grid-2">…</div>
    </div>
    <div class="modal-footer">
      <button class="btn btn-ghost" id="myModalClose2">Cancel</button>
      <button class="btn btn-primary" id="btnSave">Save</button>
    </div>
  </div>
</div>
```

Modal sizes: `.modal-sm` (480px) · `.modal-md` (600px) · `.modal-lg` (760px) · `.modal-xl` (960px)

### ✅ Standard Page Header

```html
<div class="page-header">
  <div>
    <h2 class="page-title">Module Name</h2>
    <p class="page-subtitle">Short description</p>
  </div>
  <div class="page-header-actions">
    <button class="btn btn-ghost">Export</button>
    <button class="btn btn-primary">+ New</button>
  </div>
</div>
```

### ✅ Standard Form Row (in modal)

```html
<div class="grid-2">
  <div class="form-group">
    <label class="form-label">Field Name</label>
    <input type="text" class="form-control" id="fieldId">
  </div>
  <div class="form-group">
    <label class="form-label">Another Field</label>
    <select class="form-control" id="anotherField">…</select>
  </div>
</div>
```

---

## File Change Inventory by Phase

| Phase | Files Changed | Focus |
|---|---|---|
| 1 | `assets/css/app.css` | Token additions, utility classes, input height |
| 2 | `billing/index`, `expense/index`, `activity_log/index`, `coa/index` | Filter bars, page-header-actions |
| 3 | `salary/advance`, `salary/monthly`, `salary/employees`, `salary/ledger` | Stat cards, filter inputs, spacing |
| 4 | `supplier_ledger/index`, `supplier_ledger/statement`, `material/index`, `resin/index`, `stock_in/index` | Filter selects, stat cards |
| 5 | `work_order/index`, `quotation/index`, `settings/index` | Modal patterns, high inline-style count |
| 6 | `users/index`, `users/profile`, `billing/statement` | Avatar classes, profile grid |
| 7 | `assets/css/app.css` (final), `assets/css/pages.css` | Cleanup, new component CSS, deduplication |

**Total files touched: ~20 PHP + 2 CSS**  
**No DB schema changes in any phase.**  
**Each phase's output is a drop-in ZIP replacement.**

---

## Rules for All Future Code

1. **Never write `style=` on a form-control for width** — use `.w-80`, `.w-110`, `.w-140`, `.w-200`, or `.filter-select`
2. **Never write `style="display:flex;gap:Xpx"` on a filter container** — use `.filter-bar` inside `.filter-bar-card`
3. **Never use raw `.card` for a KPI number block** — use `.stat-card` + `.stat-card--{color}`
4. **Never write `style="max-width:Xpx"` on a modal inner div** — use `.modal-sm/md/lg/xl`
5. **Never write `style="margin:0"` on a form-group** — use `.m-0`
6. **Never write `style="margin-top:16px"` on a card** — use `.mt-2`
7. **Inline SVG icon attributes** (`width`, `height`, `stroke`) — keep only when truly one-off; prefer `.icon` + size modifier

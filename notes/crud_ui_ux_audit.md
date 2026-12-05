# Suplain — CRUD / UI-UX Audit

Date: 2026-12-05 · Branch: `feat/crud-ux-audit` (from `feat/supplier-qa` @ `5e9cfd0`)

## 1. Design direction
Modern + minimalist + premium + clean, commerce-oriented. Reuses the existing
design tokens in `lib/styles/style.dart` (teal `#075E54` primary, mint accents,
8pt grid, Plus Jakarta Sans / Inter). No new palette, no new dependencies.

Reference: a clean centered-form profile screen (clean form surface, clear
header, compact hierarchy, subtle borders, prominent Save + visible Cancel +
separated destructive action). Translated to mobile: scrollable form pages for
complex forms, centered dialogs only for short forms.

## 2. CRUD form inventory (complete)

| # | Form | File | HTTP op | Outcome |
|---|------|------|---------|---------|
| 1 | Create Product | `pages/products/create_product_page.dart` | POST `/products` | Redesigned + price-parse fixed |
| 2 | Edit Product | `pages/products/edit_product_page.dart` | PUT `/products/:code` | Redesigned + price-parse fixed |
| 3 | Update Stock | `pages/products/inventory_page.dart` | PATCH `/products/:code/stock` | Audited (already uses design system) |
| 4 | Toggle availability | `pages/products/supplier_products_page.dart` | PUT `/products/:code` | Relabeled (Ubah/Nonaktifkan) |
| 5 | Deactivate (soft delete) | `pages/products/supplier_products_page.dart` | DELETE `/products/:code` | Menu label deduped + destructive dialog clarified |
| 6 | Personal profile edit | `components/profile/profile_edit_form.dart` | PUT profile | Audited (Cancel + Save already present) |
| 7 | Business profile edit | `pages/profile/profile_page.dart` | POST/PUT business-profile | Actions converted to `AppButtonBuilder` |
| 8 | Order notes edit | `pages/orders/order_detail_page.dart` | PATCH `/orders/:id/notes` | Audited (short dialog, acceptable) |
| 9 | Order item qty | `pages/orders/order_detail_page.dart` | PATCH `/orders/items/:id` | Audited (functional) |
| 10 | Order status / cancel | `pages/orders/order_detail_page.dart` | PATCH `/orders/:id/status` `/cancel` | Audited (role-aware bottom actions, design-system) |

Counts: **10 forms discovered · 6 redesigned/refined · 4 audited-and-kept.**

## 3. Root-cause: reported runtime error
`type 'String' is not a subtype of type 'num?' in type cast`
- All raw `as num?` / `as Map` / `as List?` casts in supplier pages were already
  replaced with safe `parseNum`/`parseInt` + `is` guards in the prior
  `feat/supplier-qa` commit `5e9cfd0` (inventory, supplier dashboard, order detail).
- Remaining crash vector found and fixed **this pass**: product create/edit used
  `double.parse(...)` / `int.parse(...)` on submit. The validators used `tryParse`
  but the submit path used the throwing `parse` → `FormatException` when a field
  was empty or partially valid. Replaced with `NumberFormat.parseNumericInput`
  (non-throwing) + `int.tryParse`.

## 4. Changes made (this audit)
- `lib/utils/formatter_number.dart`: new `NumberFormat.parseNumericInput` (non-throwing, tolerates comma grouping, 0.0 on empty/garbage).
- `lib/pages/products/create_product_page.dart` / `edit_product_page.dart`:
  - safe price/stock/moq parsing (no crash);
  - price validator no longer strips `.` from decimals;
  - added a visible **Batal** (secondary) action next to the primary;
  - localized labels + success/error snackbars to Indonesian.
- `lib/pages/products/supplier_products_page.dart`:
  - action menu now reads **Ubah / Nonaktifkan / Hapus** (no duplicate "Deactivate");
  - delete confirmation dialog clearly destructive + localized; snackbars localized.
- `lib/pages/profile/profile_page.dart`: business-form action row uses
  `AppButtonBuilder` (outline Cancel + primary Save with loading state).
- `lib/components/home/supplier_home_dashboard.dart` + `components/dashboard_shell.dart`:
  - "Stok & Inventaris" quick action now routes to the Inventory tab (was a TODO that
    pointed at Products). New `onNavigateToInventory` callback.
- `lib/pages/products/products_page.dart` (Owner catalogue):
  - localized header/search to Indonesian; raw `TextField` search → shared `AppSearchField`;
  - "All" chip → "Semua". Kept as a pure discovery/purchase experience (no supplier controls).
- `test/formatter_test.dart`: 5 new tests for `parseNumericInput`.

## 5. What was NOT changed
- `lib/api/` (read-only) and backend — untouched.
- Payment — not implemented (deferred).
- Personal-profile form (`profile_edit_form.dart`) labels — kept (self-contained
  shared component; Cancel+Save already correct; re-localizing it would be
  scope creep with owner-profile regression risk).
- Order-detail dialog fields — kept as raw `TextField` (spec allows centered
  dialogs for short forms; conversion was low value / higher risk).
- No new packages added; reused `image_picker`, `AppTextField`, `AppButton`,
  `AppSectionHeader`, `AppSearchField`.

## 6. Verification
- `flutter analyze`: 0 issues.
- `flutter test`: 48/48 passing (46 baseline + 5 new).
- `flutter build apk --debug`: succeeded.
- **Runtime-on-device / keyboard testing: BLOCKED** — no Android emulator or
  device available in this environment (only Windows/Chrome/Edge). Verified via
  analyzer + unit/widget tests + debug build instead.

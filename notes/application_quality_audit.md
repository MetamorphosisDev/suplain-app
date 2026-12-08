# Suplain — Application Quality Audit

Date: 2026-12-05 · Branch: `feat/crud-ux-audit`

Companion to `crud_ui_ux_audit.md`. Covers the whole-app reliability review
beyond the CRUD forms.

## 1. Auth & role-based routing
- `main.dart` reads token → routes to `home` or `welcome`. `ConnectionHandler`
  guards offline state.
- Role-aware `DashboardShell` + `NavigationMenu`: supplier = 6 tabs (Products,
  Orders, Home, Inventory, Notifications, Profile), owner = 5 tabs. Verified.
- `RoleService` decodes JWT (`role`, `userId`), cached; `clearCache()` on login/logout.

## 2. Data-layer safety (numeric + cast handling)
Central helpers in `lib/utils/api_helpers.dart` are non-throwing:
`parseNum`, `parseInt`, `parseString`, `getBool`, `parseListResponse`.
`lib/utils/formatter_number.dart`: `rupiahFormat` / `formatStock` /
`formatDecimal` all use `double.tryParse` (safe); new `parseNumericInput`
(this audit) is also non-throwing.

Findings fixed across this and the prior `feat/supplier-qa` pass:
- Inventory / supplier-dashboard stock & MOQ now use `parseNum`/`parseInt`
  (no `as num?`).
- Order-detail order/payment lookups guarded with `is Map` before
  `Map<String,dynamic>.from`.
- Product create/edit submit path no longer uses throwing `double.parse`/`int.parse`.

Residual (acceptable, low-risk): `product_selection_sheet.dart` casts
`_selectedProduct as Map` — validated as `Map` before assignment, so safe.

## 3. Supplier homepage & analytics
- `SupplierHomeDashboard` computes stats from real API data only:
  active-products count, pending-orders count, low-stock count.
- No revenue/turnover charted → **nothing is fabricated**; no chart library used.
- All numeric conversions go through `parseNum`.
- Loading / empty / error states present (`EmptyState`, `ErrorState`, skeletons).
- "Stok & Inventaris" quick action now correctly opens the Inventory tab.

## 4. Owner product experience
- Owner catalogue (`ProductsPage` + `ProductSection` + `ProductCard`) is a
  discovery/purchase flow. No supplier management controls are exposed to Owner.
- Consistent cards, real images via `CachedNetworkImage`, out-of-stock styling.

## 5. Orders
- `OrderPage`: role-aware (owner "Pesanan Saya" / supplier "Pesanan Masuk"),
  status filter chips, item-count + total rendering.
- `OrderDetailPage`: items with images + pricing, status-history timeline,
  payment status, role-gated bottom actions (Owner: notes/add/cancel;
  Supplier: reject/confirm on pending, complete on confirmed).

## 6. Notifications
- `NotificationsPage`: local read tracking via `SharedPreferences`
  (no backend mark-as-read endpoint). Order-type items navigate to detail.

## 7. State / async hygiene
- Controllers disposed in `dispose()` across form pages.
- `mounted` checks after every `await` before `setState`.
- Duplicate-submit guarded by `_isSubmitting` / `isProcessing` flags.

## 8. QA results
- `flutter analyze`: 0 issues.
- `flutter test`: 48/48 (46 baseline + 5 new parse tests).
- `flutter build apk --debug`: success.
- **On-device / keyboard runtime testing: not performed** — no Android device
  or emulator in this environment. Documented as a limitation.

## 9. Known limitations (carried from backend, unchanged)
- No pagination/filtering on list endpoints (client-side handling).
- No notification mark-as-read (local tracking).
- No stock-movement creation endpoint (auto-generated only).
- Banking info exposed in business-profile reads (shown read-only in UI).

## 10. Explicit confirmations
- `lib/api/` not modified.
- Backend not modified.
- Payment not implemented.
- No new dependencies added.
- No unrelated files staged.

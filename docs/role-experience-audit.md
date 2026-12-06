# Role-Specific Experience Audit

## Objective
Restore correct Owner/Supplier role separation in the Suplain Flutter app:
- **Owner experience** must match `feat/order-pages` (authoritative reference).
- **Supplier experience + feature-first folder architecture** must match `refactor/feature-first-architecture` (authoritative reference, = current branch).
- No UI redesigns, no API changes, no destructive git ops.

## Scope
The reorg branch is `feat/order-pages` + 2 commits:
- `842e62d` refactor: reorganize codebase to feature-first architecture
- `72aa80b` Chore: navigation

All owner-side deviations trace to these two commits. That delta is the fix scope.

## Findings & Fixes

### 1. owner_order_detail_page.dart — add-item flow (functional defect)
- **Before:** `_showAddItemSheet()` was a placeholder (TODO comment, "Fitur tambah item belum tersedia" toast, no `_addOrderItem` method).
- **After:** Restored `showModalBottomSheet` + `ProductSelectionSheet` + `OrderService.createOrderItems` per reference `feat/order-pages:lib/pages/orders/order_detail_page.dart` lines 337–380. Also guarded `_showUpdateItemQuantityDialog` and `_deleteOrderItem` with `!_isOwner` checks.

### 2. owner_order_page.dart — filter chips removed
- **Before:** Had `_statusFilters` list, `selectedStatusFilter` state, `_buildFilterChips()`, `_filteredOrders()` — none present in the owner reference.
- **After:** Removed all chip-related code. Restored plain `ListView.builder` from reference. Owner order list now matches `feat/order-pages:lib/pages/orders/order_page.dart`.

### 3. owner_catalog_page.dart — search widget + labels
- **Before:** `AppSearchField` with Indonesian labels (`'Cari produk...'`, `'Semua'`, `'Produk'`, `'Temukan bahan baku untuk kebutuhan bisnismu.'`).
- **After:** Reverted to raw `TextField` with English labels (`'Search products...'`, `'All'`, `'Products'`, `'Find the raw materials your business needs.'`) per reference.

### 4. owner_home_content.dart — labels
- **Before:** Indonesian (`'Selamat Datang!'`, `'Baru'`, `'Lihat Semua'`, `'Bisnis'`).
- **After:** English (`'Welcome!'`, `'New'`, `'View all'`, `'Business'`) per reference.

### 5. owner_product_detail_page.dart — infoRows + toasts
- **Before:** Indonesian labels (`'Kategori'`, `'Stok Tersedia'`, `'Tersedia'`/`'Tidak Tersedia'`, toasts in Indonesian).
- **After:** English labels (`'Category'`, `'Available stock'`, `'Available'`/`'Unavailable'`, `'This product is unavailable.'`, `'Only N available.'`, `'Minimum order: N.'`) per reference.

### 6. owner_profile_page.dart — labels + businessName
- **Before:** Indonesian section titles/toasts (`'Informasi Pribadi'`, `'Nama Lengkap'`, `'Pemilik'`, etc.). No `businessName` loading — `ProfileHeader` received `businessName: null`.
- **After:** English labels (`'Personal Information'`, `'Full Name'`, `'Owner'`, `'Active'`, `'Logout'`, etc.). Restored `_loadBusinessName()` method, `businessName` state field, `ProfileHeader(businessName: businessName)`, and `_onRefresh` re-loads business name.

### 7. navigation_menu.dart — dead code cleanup
- **Before:** Had `userRole` field, `isSupplier` getter, and a dead `homeIndex = isSupplier ? 2 : 2` ternary (introduced by `72aa80b`).
- **After:** Removed role-branching, restored static `icons` list and constant `homeIndex=2` matching reference `feat/order-pages:lib/components/navigation_menu.dart`.

### 8. dashboard_shell.dart — caller update
- Removed the now-unnecessary `userRole: currentUserRole` argument from the `NavigationMenu(...)` call. The shell's own `isSupplier`/`isOwner` getters (used for tab logic) remain intact.

### 9. supplier_products_page.dart — unused import
- Removed unused `import '.../core/widgets/navigation/app_bar.dart'` that was flagged by `flutter analyze` (pre-existing in the refactor branch; no `Appbar` usage in this file).

## Verification
| Check | Result |
|---|---|
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ 51/51 tests passed |
| `flutter build web --release` | ✅ Built successfully |
| Supplier files vs `refactor/feature-first-architecture` | ✅ Only unused-import removal (matches authoritative) |
| Owner files vs `feat/order-pages` | ✅ Labels, widgets, and add-item flow match |

## Files Changed
```
lib/core/routing/dashboard_shell.dart
lib/core/widgets/navigation/navigation_menu.dart
lib/features/owner/catalog/pages/owner_catalog_page.dart
lib/features/owner/catalog/pages/owner_product_detail_page.dart
lib/features/owner/dashboard/components/owner_home_content.dart
lib/features/owner/orders/pages/owner_order_detail_page.dart
lib/features/owner/orders/pages/owner_order_page.dart
lib/features/owner/profile/pages/owner_profile_page.dart
lib/features/supplier/products/pages/supplier_products_page.dart
macos/Flutter/GeneratedPluginRegistrant.swift  (pre-existing, user's change preserved)
```

# Joreman Food — Flutter App

Full Flutter implementation of the Joreman Food Figma design: a food-ordering
app with two roles (**Customer** and **Admin**), backed by a local **SQLite**
database (via `sqflite`).

## Demo admin account

```
Email:    admin@joremanfood.com
Password: admin123
```

This account is seeded automatically the first time the app runs (see
`lib/data/database/db_helper.dart`). You can add more admin accounts by
inserting rows into the `admins` table, or by extending `DBHelper._seed`.

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.x+ (Dart ≥ 3.0). No extra native setup is needed —
`sqflite` works out of the box on Android/iOS. If you run on desktop/web,
swap `sqflite` for `sqflite_common_ffi` (desktop) or a REST backend (web),
since plain `sqflite` is mobile-only.

## Folder structure

```
lib/
├── main.dart                     # App entry point, providers, theme
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       # Design system colors (dark + green)
│   │   └── formatters.dart       # Rupiah currency formatter
│   └── theme/
│       └── app_theme.dart        # Global ThemeData
├── data/
│   ├── models/                   # Plain Dart data classes
│   │   ├── product.dart
│   │   ├── cart_item.dart
│   │   ├── order.dart
│   │   └── notification_item.dart
│   ├── database/
│   │   └── db_helper.dart        # SQLite schema + seed data (admin, menu)
│   └── repositories/             # CRUD access on top of db_helper
│       ├── product_repository.dart
│       ├── order_repository.dart
│       └── auth_repository.dart
├── providers/                    # App state (Provider/ChangeNotifier)
│   ├── cart_provider.dart
│   ├── auth_provider.dart
│   └── notification_provider.dart
├── widgets/                      # Shared/reusable UI pieces
│   ├── product_card.dart
│   ├── category_chip.dart
│   └── primary_button.dart
└── screens/
    ├── splash/splash_screen.dart
    ├── role_selection/role_selection_screen.dart      # Customer / Admin picker
    ├── customer/
    │   ├── home/home_screen.dart                       # Offers, categories, grid
    │   ├── search/search_screen.dart                   # Search + suggestions
    │   ├── product_detail/product_detail_screen.dart
    │   ├── cart/cart_screen.dart
    │   ├── checkout/
    │   │   ├── place_order_screen.dart
    │   │   ├── checkout_screen.dart                     # Table + payment
    │   │   ├── payment_method_screen.dart                # Cash / QRIS
    │   │   └── order_success_screen.dart
    │   ├── rating/rating_screen.dart                     # Star rating popup
    │   └── notifications/notification_screen.dart
    └── admin/
        ├── login/admin_login_screen.dart
        ├── products/
        │   ├── admin_product_list_screen.dart            # Dashboard + FAB
        │   ├── add_product_screen.dart
        │   └── edit_product_screen.dart                  # Save / Delete
        └── orders/
            ├── admin_orders_screen.dart                  # All customer orders
            └── customer_order_detail_screen.dart         # Update order status
```

## Database (SQLite via `sqflite`)

Tables created on first launch (`db_helper.dart`):

| Table           | Purpose                                              |
|-----------------|-------------------------------------------------------|
| `admins`        | Admin login accounts (email + hashed password)        |
| `products`      | Menu items: name, description, price, category, stock |
| `orders`        | Placed orders: items (JSON), table, payment, status    |
| `notifications` | Notification feed shown on the bell icon               |

Passwords are hashed with SHA-256 before being stored/compared
(`DBHelper.hashPassword`) — never stored in plain text.

## Functional flows implemented

- **Role selection** → Customer or Admin.
- **Customer**: browse by category (Offers/Burger/Pizza/Donut/Drink), search
  with live suggestions, view product detail, adjust quantity, add to cart,
  edit cart quantities, checkout (table number + payment method), place
  order (persisted to SQLite), success screen, rate the order (1–5 stars),
  and view notifications.
- **Admin**: log in with the seeded account, browse/manage the menu by
  category, add a new product, edit or delete an existing product, view all
  customer orders, and advance an order's status
  (`Waiting for food` → `Order ready for pickup` → `Completed`).

All buttons are wired to real navigation/state actions — nothing is a dead
placeholder.

## State management

`provider` is used for three pieces of shared state:

- `CartProvider` — in-memory shopping cart (per app session).
- `AuthProvider` — current logged-in admin session.
- `NotificationProvider` — notification feed loaded from SQLite.

Product and order data itself lives in SQLite and is fetched on demand via
the repository classes, so it survives app restarts.

## Extending this further

- Replace the icon-based product "images" (`Icons.lunch_dining`, etc.) with
  real photos by adding an `imagePath`/`imageUrl` and an `Image.asset` /
  `Image.network` in `ProductCard` and `ProductDetailScreen`.
- Add a customer login/registration table alongside `admins` if you need
  multiple customer accounts instead of the single "Joreman" placeholder
  name used at checkout.
- Swap `sqflite` for a remote backend (REST/Firebase) by keeping the same
  repository interfaces — only the internals of `ProductRepository`,
  `OrderRepository`, and `AuthRepository` would need to change.

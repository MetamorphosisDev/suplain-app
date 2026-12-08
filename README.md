# Suplain Application

<div align="center">
  <img src="assets/images/imagelogo-suplain.png" alt="Suplain Logo" width="180" />

  <h1>Suplain Application</h1>

  <p>
    Flutter Mobile Application for Suplain — A Raw Material Procurement Platform
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Dio-0175C2?style=for-the-badge&logo=dio&logoColor=white" alt="Dio" />
    <img src="https://img.shields.io/badge/GoRouter-4285F4?style=for-the-badge&logo=flutter&logoColor=white" alt="GoRouter" />
    <img src="https://img.shields.io/badge/REST%20API-075E54?style=for-the-badge&logo=fastapi&logoColor=white" alt="REST API" />
    <img src="https://img.shields.io/badge/JWT-007ACC?style=for-the-badge&logo=jsonwebtokens&logoColor=white" alt="JWT" />
    <img src="https://img.shields.io/badge/Cloudinary-287DFA?style=for-the-badge&logo=cloudinary&logoColor=white" alt="Cloudinary" />
    <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
    <img src="https://img.shields.io/badge/Material%20Design-757575?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material Design" />
  </p>

  <p>
    <strong>Project:</strong> Suplain Application - Raw Material Procurement Platform
    <br />
    <strong>Framework:</strong> Flutter
    <br />
    <strong>Language:</strong> Dart
    <br />
    <strong>Architecture:</strong> Feature-Based Application Structure
    <br />
    <strong>Backend:</strong> Express.js REST API
    <br />
    <strong>Documentation:</strong> English
  </p>
</div>

---

## Table of Contents

- [1. Overview](#1-overview)
- [2. Technology Stack](#2-technology-stack)
- [3. Project Structure](#3-project-structure)
- [4. Application Architecture](#4-application-architecture)
- [5. Getting Started](#5-getting-started)
- [6. Configuration](#6-configuration)
- [7. Application Features](#7-application-features)
- [8. Authentication](#8-authentication)
- [9. Navigation and Routing](#9-navigation-and-routing)
- [10. API Integration](#10-api-integration)
- [11. State and Data Management](#11-state-and-data-management)
- [12. UI and Design System](#12-ui-and-design-system)
- [13. Payment Integration](#13-payment-integration)
- [14. Error Handling](#14-error-handling)
- [15. Testing](#15-testing)
- [16. Development Conventions](#16-development-conventions)
- [17. Build and Deployment](#17-build-and-deployment)

---

## 1. Overview

Suplain Application is a Flutter-based mobile application designed to connect MSME (Micro, Small, and Medium Enterprises) owners with raw material suppliers.

The application provides a digital procurement experience that helps business owners discover products, purchase raw materials, and monitor their orders. Suppliers can manage their business profiles, product catalogs, inventory, and incoming orders.

The application communicates with the Suplain REST API to retrieve and manage application data.

**Application Architecture:** Feature-based Flutter application with shared core services and reusable UI components.

### Main User Roles

| Role | Description |
|---|---|
| `owner` | MSME owners who browse products and purchase raw materials. |
| `supplier` | Suppliers who manage products, inventory, business information, and incoming orders. |

### Key Characteristics

- Role-based application experience.
- JWT-based authentication.
- REST API integration using Dio.
- Centralized API client and request handling.
- Declarative navigation using GoRouter.
- Reusable UI components and design tokens.
- Product catalog and business profile management.
- Purchase order management.
- Inventory and stock monitoring.
- Payment integration with Midtrans.
- Image upload and remote image handling.
- API response caching for selected public endpoints.
- Loading, empty, and error states.

---

## 2. Technology Stack

| Layer | Technology | Purpose |
|---|---|---|
| Framework | Flutter | Cross-platform mobile application development. |
| Language | Dart | Main application programming language. |
| Navigation | GoRouter | Declarative routing and navigation. |
| HTTP Client | Dio | REST API communication. |
| API Cache | dio_cache_interceptor | Caching selected API responses. |
| Authentication | JWT | Authenticated API requests. |
| Local Storage | Token Storage | Persisting authentication tokens. |
| Image Selection | image_picker | Selecting images from the device. |
| Image Loading | cached_network_image | Loading and caching remote images. |
| Animation | Lottie | Rendering animated assets. |
| Navigation UI | CurvedNavigationBar | Dashboard bottom navigation. |
| Date Formatting | intl | Date, number, and currency formatting. |
| Payment Gateway | Midtrans | Payment processing integration. |

> Package versions are managed through `pubspec.yaml` and `pubspec.lock`.

---

## 3. Project Structure

The project follows a feature-based structure that separates application infrastructure, shared components, and individual application features.

```text
suplain_application/
├── android/                         # Android native project
├── ios/                             # iOS native project
├── linux/                           # Linux desktop project
├── macos/                           # macOS desktop project
├── web/                             # Web platform configuration
├── windows/                         # Windows desktop project
├── assets/
│   ├── animations/                  # Lottie animation files
│   ├── fonts/                       # Application fonts
│   └── images/                      # Images, icons, and logos
│
├── lib/
│   ├── main.dart                    # Application entry point
│   │
│   ├── api/
│   │   ├── client/
│   │   │   ├── api_client.dart      # Centralized Dio API client
│   │   │   └── api_cache.dart       # API cache configuration
│   │   │
│   │   └── services/
│   │       ├── auth_service.dart
│   │       ├── business_service.dart
│   │       ├── product_service.dart
│   │       ├── order_service.dart
│   │       └── ...                  # Other API services
│   │
│   ├── core/
│   │   ├── constants/               # Application constants
│   │   ├── routes/
│   │   │   ├── app_routes.dart      # Route definitions
│   │   │   └── dashboard_shell.dart
│   │   │
│   │   ├── theme/
│   │   │   └── app_style.dart       # Design tokens and styling
│   │   │
│   │   ├── utils/
│   │   │   ├── token_storage.dart
│   │   │   ├── api_helpers.dart
│   │   │   ├── formatter_number.dart
│   │   │   └── connection_handler.dart
│   │   │
│   │   └── widgets/
│   │       ├── buttons/             # Reusable buttons
│   │       ├── cards/               # Reusable cards
│   │       ├── inputs/              # Form components
│   │       ├── loading/             # Skeleton loading widgets
│   │       ├── navigation/          # Navigation components
│   │       └── status/               # Status and state widgets
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── pages/               # Welcome, login, registration
│   │   │   └── supplier_data/       # Supplier onboarding
│   │   │
│   │   ├── owner/
│   │   │   ├── catalog/             # Product discovery and details
│   │   │   ├── orders/              # Owner purchase orders
│   │   │   ├── payments/             # Owner payment features
│   │   │   ├── notifications/        # Owner notifications
│   │   │   └── profile/              # Owner profile
│   │   │
│   │   └── supplier/
│   │       ├── home/                 # Supplier dashboard
│   │       ├── products/             # Product management
│   │       ├── inventory/            # Stock management
│   │       ├── orders/               # Incoming orders
│   │       ├── notifications/        # Supplier notifications
│   │       └── profile/              # Supplier business profile
│   │
│   └── shared/
│       └── ...                       # Shared application components
│
├── test/                             # Automated tests
├── analysis_options.yaml             # Dart analyzer configuration
├── pubspec.yaml                      # Dependencies and asset configuration
├── pubspec.lock                      # Locked dependency versions
└── README.md
```

> The directory tree represents the application's main architectural organization. Individual files and feature subdirectories may vary as development progresses.

---

## 4. Application Architecture

Suplain uses a feature-based architecture with a centralized API layer and shared application infrastructure.

### Architecture Diagram

```mermaid
flowchart TD
    A["Flutter Application"] --> B["Presentation Layer"]

    B --> C["Owner Features"]
    B --> D["Supplier Features"]
    B --> E["Authentication"]

    C --> F["API Services"]
    D --> F
    E --> F

    F --> G["API Client (Dio)"]
    G --> H["JWT Token Storage"]
    G --> I["API Cache"]
    G --> J["Suplain REST API"]

    J --> K["Backend Services"]
    K --> L[("PostgreSQL")]
    K --> M["Cloudinary"]
    K --> N["Midtrans"]

    style A fill:#075E54,color:#ffffff,stroke:#075E54
    style J fill:#DDF3EC,color:#183D37,stroke:#0F8B78
    style L fill:#DDF3EC,color:#183D37,stroke:#0F8B78
    style M fill:#DDF3EC,color:#183D37,stroke:#0F8B78
    style N fill:#DDF3EC,color:#183D37,stroke:#0F8B78
```

### Layer Responsibilities

| Layer | Responsibility |
|---|---|
| Presentation | Displays application screens and handles user interactions. |
| Features | Organizes owner, supplier, and authentication functionality. |
| API Services | Provides feature-specific API operations. |
| API Client | Handles HTTP requests, headers, authentication, and responses. |
| Core | Contains routing, styling, utilities, and reusable components. |
| Shared | Contains components and functionality shared across features. |
| Assets | Stores images, fonts, and animation resources. |

---

## 5. Getting Started

### Prerequisites

Make sure the following tools are installed:

- Flutter SDK.
- Dart SDK (included with Flutter).
- Android Studio or Visual Studio Code.
- Android SDK and an Android emulator or physical device.
- Git.
- Access to the Suplain REST API.

### Verify Flutter Installation

```bash
flutter doctor
```

Check Flutter and Dart versions:

```bash
flutter --version
dart --version
```

### Installation

**1. Clone the repository**

```bash
git clone <repository-url>
cd suplain_application
```

**2. Install dependencies**

```bash
flutter pub get
```

**3. Configure application settings**

Review the API configuration in:

```text
lib/api/client/api_client.dart
```

The current production API base URL is configured as:

```dart
static const String _baseUrl =
    'https://suplain-api-two.vercel.app/api';
```

For local backend development, update the base URL according to the development environment.

For Android emulators, the host machine is commonly accessible through:

```text
http://10.0.2.2:8080/api
```

For physical devices, use the development machine's reachable local network IP address.

**4. Run the application**

```bash
flutter run
```

### Useful Development Commands

```bash
# Install dependencies
flutter pub get

# Run the application
flutter run

# Analyze source code
flutter analyze

# Run automated tests
flutter test

# Check outdated dependencies
flutter pub outdated

# Format Dart source files
dart format lib test
```

---

## 6. Configuration

### Application Configuration

The main API configuration is managed by `APIClient`.

| Configuration | Location | Description |
|---|---|---|
| API Base URL | `api/client/api_client.dart` | Backend REST API address. |
| API Headers | `api/client/api_client.dart` | JSON and authorization headers. |
| Cache Settings | `api/client/api_cache.dart` | API response cache configuration. |
| Token Storage | `core/utils/token_storage.dart` | Authentication token persistence. |
| Application Theme | `core/theme/app_style.dart` | Colors, typography, spacing, and styling. |
| Route Configuration | `core/routes/app_routes.dart` | Application navigation definitions. |

### API Base URL

The application communicates with the backend through the following base URL:

```text
https://suplain-api-two.vercel.app/api
```

All API requests are constructed relative to this address.

### Authentication Header

Authenticated requests automatically include:

```http
Authorization: Bearer <JWT_TOKEN>
```

Public requests do not require an authorization token.

### Asset Configuration

Application assets and fonts are registered through `pubspec.yaml`.

Example:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/animations/
```

> Keep the asset paths consistent with the actual project directory and `pubspec.yaml` configuration.

---

## 7. Application Features

Suplain provides different application experiences depending on the authenticated user's role.

### 7.1 Authentication

- User registration.
- User login.
- Role selection.
- JWT-based session management.
- Supplier onboarding.
- Logout.

### 7.2 Business Owner Features

| Feature | Description |
|---|---|
| Home Dashboard | Displays the owner application overview. |
| Product Catalog | Browses available raw materials. |
| Product Details | Displays product information and supplier details. |
| Search and Categories | Helps discover relevant products. |
| Purchase Orders | Creates and monitors procurement orders. |
| Order Details | Displays purchase order information. |
| Payments | Handles order payment through the payment integration. |
| Notifications | Displays relevant application notifications. |
| Profile | Manages owner account information. |

### 7.3 Supplier Features

| Feature | Description |
|---|---|
| Home Dashboard | Displays business information, products, and incoming orders. |
| Product Management | Creates, edits, and manages products. |
| Inventory | Monitors product stock and stock movements. |
| Incoming Orders | Displays purchase orders from business owners. |
| Order Management | Processes incoming orders and updates their statuses. |
| Business Profile | Manages supplier business information. |
| Notifications | Displays relevant application notifications. |

### Role-Based Experience

```mermaid
flowchart TD
    A["Open Application"] --> B{"Authenticated?"}

    B -->|No| C["Welcome / Login"]
    B -->|Yes| D["Read User Role"]

    C --> E["Authenticate"]
    E --> D

    D --> F{"User Role"}

    F -->|owner| G["Owner Dashboard"]
    F -->|supplier| H["Supplier Dashboard"]

    style G fill:#DDF3EC,color:#183D37
    style H fill:#075E54,color:#ffffff
```

---

## 8. Authentication

Suplain uses JSON Web Tokens (JWT) to authenticate users and authorize API requests.

### Authentication Flow

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter Application
    participant Auth as AuthService
    participant API as REST API
    participant Storage as TokenStorage

    User->>App: Enter login credentials
    App->>Auth: Submit login data
    Auth->>API: POST /auth/login
    API-->>Auth: Authentication response
    Auth->>Storage: Save JWT token
    Storage-->>Auth: Token saved
    Auth-->>App: Login successful
    App->>App: Determine user role
    App-->>User: Display role-specific dashboard
```

### Token Management

Token operations are centralized in the token storage utility.

| Operation | Description |
|---|---|
| Save Token | Stores the authentication token after login. |
| Get Token | Retrieves the stored token for API requests. |
| Delete Token | Removes the stored token during logout. |

### Logout

The logout process performs the following operations:

1. Deletes the currently stored authentication token.
2. Clears the API response cache.
3. Returns the user to the welcome or authentication screen.

### Role Management

Suplain supports two user roles:

| Role | Application Experience |
|---|---|
| `owner` | Product discovery, procurement, orders, and payments. |
| `supplier` | Business management, products, inventory, and incoming orders. |

The application determines the user's role using the authenticated session information.

---

## 9. Navigation and Routing

Suplain uses GoRouter for declarative navigation.

The routing configuration is centralized in:

```text
lib/core/routes/app_routes.dart
```

### Main Navigation Structure

The application separates the owner and supplier experiences.

**Owner Navigation**

- Home
- Catalog
- Orders
- Notifications
- Profile

**Supplier Navigation**

- Inventory
- Orders
- Home
- Notifications
- Profile

The dashboard navigation shell manages the role-specific navigation experience.

### Navigation Responsibilities

| Component | Responsibility |
|---|---|
| `app_routes.dart` | Defines application routes and route names. |
| `dashboard_shell.dart` | Manages dashboard navigation and role-specific pages. |
| Navigation Widgets | Provide reusable navigation UI components. |

### Navigation Principles

- Use centralized route definitions.
- Keep navigation logic separate from feature UI.
- Use named routes where appropriate.
- Preserve authenticated user access rules.
- Maintain separate owner and supplier navigation experiences.

---

## 10. API Integration

The Flutter application communicates with the Suplain backend through a centralized REST API client.

### API Architecture

```mermaid
flowchart TD
    A["Feature Page"] --> B["API Service"]
    B --> C["APIClient"]
    C --> D["Request Headers"]
    C --> E["Cache Policy"]
    C --> F["Dio HTTP Client"]

    F --> G["Suplain Backend"]

    G --> H["API Response"]
    H --> I["Response Handling"]
    I --> J["Feature UI"]

    style C fill:#075E54,color:#ffffff
    style G fill:#DDF3EC,color:#183D37
```

### API Client

Main file:

```text
lib/api/client/api_client.dart
```

The API client provides centralized handling for:

- GET requests.
- POST requests.
- Multipart POST requests.
- PUT requests.
- Multipart PUT requests.
- PATCH requests.
- DELETE requests.
- Authorization headers.
- API response handling.
- Connection error handling.
- Cache invalidation.

### API Services

Feature-specific API operations are organized in the services directory.

```text
lib/api/services/
├── auth_service.dart
├── business_service.dart
├── product_service.dart
├── order_service.dart
└── ...
```

Each service is responsible for communicating with the corresponding backend endpoints.

### API Response Handling

The application processes API responses through centralized request handling and reusable response utilities.

Successful responses return the API response body.

Unsuccessful responses are converted into exceptions that can be handled by the presentation layer.

### Cache Strategy

The application uses `dio_cache_interceptor` with an in-memory cache store.

Selected public/reference GET endpoints can use caching.

User-specific and transactional endpoints bypass the cache to prevent stale account-specific data.

The cache is also cleared during authentication transitions and after successful mutations.

---

## 11. State and Data Management

Suplain uses Flutter's StatefulWidget lifecycle and asynchronous service operations to manage screen data.

### Data Loading

Feature pages retrieve their data through API services.

Typical operations include:

1. Initialize the screen.
2. Request data from the corresponding API service.
3. Process the API response.
4. Update the widget state.
5. Display the retrieved information.

### UI States

The application provides reusable widgets for different loading and response conditions.

| State | Description |
|---|---|
| Loading | Displays skeleton loading placeholders while retrieving data. |
| Success | Displays successfully retrieved information. |
| Empty | Displays an appropriate message when no data is available. |
| Error | Displays an error message and provides a retry action. |
| No Connection | Handles network connectivity problems. |

### Cache and Session Management

The application separates public reference data from private account-specific data.

Examples:

- Categories and product units may use caching.
- Supplier products and business profiles should retrieve data for the active account.
- Order and transaction data should not rely on shared cached responses.

This approach helps maintain data consistency when users switch accounts.

---

## 12. UI and Design System

Suplain follows a modern minimalist and professional visual direction.

The design system is centralized to maintain consistency across application screens.

### Design Principles

- Modern minimalist interface.
- Clear visual hierarchy.
- Consistent spacing and typography.
- Reusable components.
- Purposeful use of colors.
- Responsive layouts.
- Accessible interaction elements.
- Consistent loading and error states.

### Theme Configuration

Main file:

```text
lib/core/theme/app_style.dart
```

The application uses centralized design tokens for:

- Primary and secondary colors.
- Background colors.
- Text colors.
- Typography.
- Spacing.
- Border radius.
- Icon sizes.
- Component dimensions.

### Color Palette

| Token | Color | Purpose |
|---|---|---|
| Primary | `#075E54` | Main brand color. |
| Secondary | `#0F8B78` | Supporting brand color. |
| Mint | `#DDF3EC` | Soft accent surfaces. |
| Background | `#F7F9F7` | Main application background. |
| Accent | `#F2B544` | Highlight and attention elements. |
| Text Primary | `#26332F` | Main text. |
| Text Secondary | `#64716C` | Supporting text. |
| Border | `#DCE5E0` | Dividers and outlines. |

### Reusable Components

Shared widgets are organized in:

```text
lib/core/widgets/
```

Examples include:

- Buttons.
- Cards.
- Input fields.
- Loading skeletons.
- Status badges.
- Navigation components.
- Empty states.
- Error states.

### Typography

The application uses Plus Jakarta Sans and Inter as its primary typography direction, subject to the fonts registered in the project assets.

---

## 13. Payment Integration

Suplain integrates with Midtrans for payment processing.

The Flutter application communicates with the backend payment endpoints rather than directly accessing private payment credentials.

### Payment Flow

```mermaid
sequenceDiagram
    actor Owner
    participant App as Flutter Application
    participant API as Suplain Backend
    participant Midtrans as Midtrans

    Owner->>App: Select order payment
    App->>API: Request payment transaction
    API->>Midtrans: Create payment transaction
    Midtrans-->>API: Payment information
    API-->>App: Return payment response
    App-->>Owner: Display payment information
    Owner->>Midtrans: Complete payment
    Midtrans->>API: Payment notification
    API->>API: Verify notification signature
    API-->>App: Updated payment status
```

### Payment Responsibilities

| Component | Responsibility |
|---|---|
| Flutter Application | Displays payment information and payment status. |
| Suplain Backend | Creates and manages payment transactions. |
| Midtrans | Processes payment transactions and sends notifications. |

Sensitive payment credentials must remain on the backend and must not be embedded in the Flutter application.

---

## 14. Error Handling

The application uses centralized API request handling and reusable UI state components.

### API Errors

The API client handles:

- HTTP error responses.
- Connection errors.
- Connection timeouts.
- Request failures.
- Backend validation messages.

### Connection Handling

The application uses `ConnectionHandler` to manage network connection problems.

### UI Error States

Feature pages should provide clear feedback when:

- Data cannot be loaded.
- A request fails.
- No data is available.
- An operation cannot be completed.
- Network connectivity is unavailable.

Retry actions should reload the relevant data without unnecessarily rebuilding unrelated application sections.

---

## 15. Testing

Flutter's testing framework is used to support application quality and reliability.

### Testing Strategy

| Test Type | Recommended Tool | Purpose |
|---|---|---|
| Unit Testing | flutter_test | Test individual utilities and functions. |
| Widget Testing | flutter_test | Test UI components and screen behavior. |
| Integration Testing | integration_test | Test complete application workflows. |
| Static Analysis | flutter analyze | Identify code issues and potential errors. |
| Manual Testing | Physical Device / Emulator | Verify actual application behavior. |
| API Testing | Bruno / Postman | Verify backend communication. |

### Important Test Scenarios

- User registration and authentication.
- Role-specific dashboard access.
- JWT token persistence.
- Logout and account switching.
- Product catalog retrieval.
- Product management.
- Supplier inventory updates.
- Purchase order creation.
- Order status updates.
- Payment flow.
- Business profile management.
- Image upload.
- Network failure handling.
- Loading, empty, and error states.

### Run Tests

```bash
flutter test
```

### Analyze Source Code

```bash
flutter analyze
```

---

## 16. Development Conventions

The project follows a feature-based organization with centralized shared infrastructure.

### Directory Responsibilities

| Directory | Responsibility |
|---|---|
| `api/` | API clients, caching, and backend services. |
| `core/` | Routing, themes, utilities, and reusable widgets. |
| `features/` | Feature-specific application screens and functionality. |
| `shared/` | Shared application components and functionality. |
| `assets/` | Images, fonts, and animations. |
| `test/` | Automated application tests. |

### Development Guidelines

- Keep feature-specific functionality inside its corresponding feature directory.
- Use centralized API services for backend communication.
- Avoid duplicating HTTP request logic across pages.
- Reuse existing shared UI components.
- Keep application styling centralized in `AppStyle`.
- Use GoRouter for application navigation.
- Handle asynchronous operations safely.
- Check widget mounting before updating state after asynchronous operations.
- Keep user-specific data separate between authenticated sessions.
- Avoid storing sensitive credentials in application source code.
- Maintain consistent naming conventions.
- Run `flutter analyze` after significant code changes.
- Keep dependencies and asset declarations synchronized with `pubspec.yaml`.

---

## 17. Build and Deployment

### Development

Run the application in development mode:

```bash
flutter run
```

### Android Debug Build

```bash
flutter build apk --debug
```

### Android Release APK

```bash
flutter build apk --release
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS Build

```bash
flutter build ios --release
```

> iOS builds require macOS and Xcode.

### Production Recommendations

- Configure the production API base URL.
- Verify backend availability before releasing.
- Ensure authentication and session handling work correctly.
- Verify payment integration with the intended environment.
- Test on multiple Android screen sizes.
- Check image loading and upload behavior.
- Run static analysis and automated tests.
- Use release builds for distribution.
- Avoid exposing private API credentials or secrets.
- Verify application permissions and platform configurations.

---

<div align="center">
  <p>
    <strong>Suplain Application</strong>
  </p>
  <p>
    Your Business Supplies, Made Easier.
  </p>
  <sub>
    Built to simplify raw material procurement and support growing MSMEs.
  </sub>
</div>
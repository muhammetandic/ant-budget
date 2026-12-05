# Smart Budget Tracker Architecture

This document describes the architecture decisions and patterns used in the Smart Budget Tracker app.

---

## Core Principles

### 1. Clean Architecture
The app follows Clean Architecture principles with clear separation of concerns:

```
presentation -> domain -> data -> framework
```

- **Presentation**: UI components, Riverpod providers, navigation
- **Domain**: Business logic, use cases, value objects, repositories
- **Data**: Implementation details (DAOs, mappers, repositories)
- **Framework**: External dependencies (Drift, Flutter, ML Kit)

### 2. Single Responsibility
Each class has one well-defined purpose:
- Use cases represent user actions
- Repositories abstract data sources
- DAOs own SQL queries
- Mappers translate between DTOs and domain entities

### 3. Explicit Dependencies
All dependencies are injected via constructors. No global state except:
- `AppDatabase`: Single instance for the app lifetime
- `ProviderContainer`: Managed by Riverpod

---

## Technology Decisions

### State Management: Flutter Riverpod
- **Why**: Type-safe, testable, supports both async and sync state
- **Pattern**: Use case providers expose behavior, not data sources
- **Derived State**: Calculated via `@riverpod` providers that auto-invalidate

### Persistence: Drift (SQLite)
- **Why**: Type-safe SQL, first-class support for Dart
- **Pattern**: 
  - DAOs contain all SQL statements
  - Mappers handle row-to-entity conversion
  - In-place additive migrations only

### Navigation: GoRouter
- **Centralized**: All routes in `app_routes.dart` and `app_router.dart`
- **Pattern**: Bottom shell navigation for main tabs, push routes for modals

### Money Handling
- **Why**: Integer minor units (kuruş) avoid floating-point errors
- **Pattern**: `Money` value object with `AmountMinorUnits` field
- **Currency**: Single-currency (TRY) - no conversion logic

---

## Code Organization

```
lib/
├── app/                  # Navigation and shell
├── core/                 # Shared values and errors
│   ├── error/           # Result, Failure patterns
│   ├── values/          # Domain value objects
│   ├── data/            # Database and persistence
│   └── presentation/    # Shared UI components
├── features/            # Feature modules
│   ├── dashboard/
│   ├── transactions/
│   ├── budget/
│   ├── categories/
│   ├── debts/
│   ├── reports/
│   └── receipt_scan/
└── l10n/                # Localization files
```

---

## Error Handling Pattern

### Result Type
```
Result<S, F extends Failure>
├── Ok<S> (success)
└── Err<F> (failure)
```

**Usage**:
- `Result.attemptAsync()` for boundary code (converts exceptions to Failures)
- `Result.fold()` for consumption
- `Result.map()` / `flatMap()` for composition

### Failure Types
- `NotFoundFailure`: Entity not found
- `ValidationFailure`: Invalid user input
- `StorageFailure`: Database errors
- `OcrFailure`: ML Kit errors
- `CameraFailure`: Camera access errors
- `ParseFailure`: Receipt parsing errors

---

## Testing Strategy

### Unit Tests
- Use `NativeDatabase.memory()` for in-memory DB
- Mock repositories where needed
- Test use cases in isolation

### Widget Tests
- Test presentation components with Riverpod
- Use `ProviderContainer` for state management

### Golden Tests
- Navigation bar layout and appearance

---

## Migration Strategy

All migrations are **additive only**:
- No table drops or renames
- No column type changes
- Backwards compatible schema changes

Migration order:
1. v1 → v2: Category budgets table
2. v2 → v3: Debts/claims tracking
3. v3 → v4: Category kind (income/expense)
4. v4 → v5: Single-currency (TRY only)

---

## Performance Considerations

### Database
- Single `AppDatabase` instance shared across features
- `Stream`-based queries auto-dispose when not listened to
- Aggregations computed by SQLite (not in Dart)

### State
- Derived state via `@riverpod` providers (cached automatically)
- No manual memoization needed

### Memory
- `StreamSubscription` auto-cancelled when provider unlistened
- No memory leaks from Riverpod usage

---

## Known Limitations

1. **Single Currency**: Only Turkish Lira (TRY) supported
2. **No Multi-Device Sync**: Local-only storage
3. **On-Device OCR**: Receipt parsing only on device

---

## Development Guidelines

### Adding a New Feature
1. Create feature directory under `lib/features/`
2. Define domain entities and repositories
3. Implement use cases for user actions
4. Add DAOs for data access
5. Create presentation components with Riverpod providers
6. Add tests for each layer

### Schema Changes
1. Add new migration version constant
2. Update `currentSchemaVersion`
3. Add migration logic in `onUpgrade`
4. Increment `versionCode` in Android manifest
5. Ensure backwards compatibility

---

Last updated: 2024

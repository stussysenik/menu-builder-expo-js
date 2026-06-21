# sync

## ADDED Requirements

### Requirement: Convex system-of-record with per-restaurant ownership
The system SHALL use Convex as the authoritative store, where every menu, category, and item belongs to a
restaurant tenant, and every server query and mutation SHALL be scoped to the authenticated caller's restaurant.

#### Scenario: Tenant isolation
- **WHEN** a user authenticated for restaurant A requests menus
- **THEN** only restaurant A's menus are returned, never restaurant B's

### Requirement: Offline-capable local mirror
The app SHALL maintain a local on-device mirror (SwiftData) of the user's menus so that menus can be read and
edited with no network connection.

#### Scenario: Edit while offline
- **WHEN** the device is offline and the user edits a menu item
- **THEN** the edit is applied and persisted locally and visible immediately

### Requirement: Durable mutation queue with replay
Offline writes SHALL be recorded in a durable queue that survives app restarts and SHALL replay to Convex on
reconnect, resolving conflicts last-write-wins per field using timestamps.

#### Scenario: Reconnect replays queued edits
- **WHEN** edits made offline are pending and the device reconnects
- **THEN** the queued mutations are sent to Convex and the local and server states converge

### Requirement: Live subscriptions
The UI SHALL update reactively when server-side menu data changes, via Convex subscriptions.

#### Scenario: Server change propagates to UI
- **WHEN** a menu item is changed on the server by another session
- **THEN** the subscribed UI reflects the change without a manual refresh

### Requirement: OIDC authentication mapped to ownership
Authentication SHALL use an OIDC provider (Clerk by default) where one restaurant maps to one organization, and
the issued token SHALL carry the restaurant id used for data scoping.

#### Scenario: Sign-in scopes data
- **WHEN** a user signs in and their token carries `restaurantId`
- **THEN** all subsequent reads and writes are scoped to that restaurant

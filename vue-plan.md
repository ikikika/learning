# TaskFlow: Vue Learning Project Plan

A Kanban and team collaboration app (Trello/Jira Lite) built phase by phase to learn modern Vue.

## Goals

- Learn Vue 3 by building a realistic, non-trivial app.
- Use Copilot for each phase, then review and refactor by hand.
- Finish each phase with working, tested code.

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Vue 3, TypeScript, Composition API, `<script setup>` |
| Build | Vite and `create-vue` |
| Styling/UI | SCSS and Vuetify |
| Routing | Vue Router |
| State | Composables and Vue reactivity first; Pinia for shared state |
| Forms | VeeValidate and Zod |
| Backend | Mock Service Worker (MSW) with persistent mock data; optional NestJS, PostgreSQL, and WebSocket backend |
| Drag and drop | `vue-draggable-plus` |
| Charts | Chart.js with `vue-chartjs` |
| Testing | Vitest, Vue Test Utils, and Playwright |
| CI/CD | GitHub Actions and Docker |

## Target features

- Login, registration, and roles: admin, member, viewer
- Boards, lists, and cards with drag and drop, labels, due dates, comments, and checklists
- Real-time updates across tabs and users
- Dashboard with burndown, tasks per user, and overdue items
- Dark/light theme, search, filters, and notifications

## Target folder structure

```text
src/
  assets/
  components/       # reusable UI components
  composables/      # reusable stateful logic
  features/
    auth/
    boards/
    cards/
    dashboard/
    settings/
  router/
  services/         # API client and external integrations
  stores/           # Pinia stores
  types/
  App.vue
  main.ts
```

## Phases and tasks

### Phase 1: Scaffold

**Learn:** Vue project setup, single-file components, and Vite configuration.

- [ ] Create the app with `npm create vue@latest`, selecting TypeScript, Vue Router, Pinia, ESLint, Prettier, and Vitest.
- [ ] Add Vuetify and SCSS support.
- [ ] Create the folder structure above and configure path aliases.
- [ ] Build an app shell with a toolbar, navigation drawer, and `<RouterView>`.
- [ ] Configure development and production environment variables using Vite's `import.meta.env`.

### Phase 2: Auth

**Learn:** composables, forms, router guards, and API clients.

- [ ] Set up MSW handlers for a mock API and persist mock users and session data across reloads.
- [ ] Create an auth store with `user`, `isLoggedIn`, and `role`.
- [ ] Build login and registration pages with VeeValidate and Zod.
- [ ] Add a shared API client that attaches the mock session token and handles errors with notifications.
- [ ] Add Vue Router navigation guards for authentication and roles.
- [ ] Persist and restore the mock session on startup.
- [ ] Clearly mark mock authentication as development-only; enforce authorization on the server when adding a real backend.

### Phase 3: Boards CRUD

**Learn:** reactivity, Pinia, lazy routes, and data fetching.

- [ ] Define `Board`, `List`, `Card`, `User`, and `Label` types.
- [ ] Create a boards store and API functions for board operations.
- [ ] Build a boards list page with create, rename, and delete dialogs.
- [ ] Add lazy-loaded `/boards` and `/boards/:id` routes.
- [ ] Fetch board data on navigation, handle missing boards, and set page titles from route metadata.
- [ ] Add loading and empty states using `v-if` and keyed `v-for`.
- [ ] Add a global loading indicator for API requests.

### Phase 4: Kanban UI

**Learn:** components, props, events, slots, and drag and drop.

- [ ] Display lists as columns in the board view.
- [ ] Enable dragging cards within and between lists, and reordering lists.
- [ ] Build a reusable card component with typed props and emitted events.
- [ ] Add a card detail dialog or side panel.
- [ ] Display labels and due dates.
- [ ] Persist ordering with optimistic updates and rollback on failure.

### Phase 5: Forms and validation

**Learn:** form composition, custom inputs, and validation.

- [ ] Build a card editor for title, description, assignee, due date, and labels.
- [ ] Add a dynamic checklist with add and remove controls.
- [ ] Implement synchronous and asynchronous validation.
- [ ] Create a reusable custom input, such as a label picker, using `v-model`.
- [ ] Add a comment thread to cards.

### Phase 6: Real-time updates and reactive workflows

**Learn:** watchers, computed state, cleanup, and async workflows.

- [ ] Create a real-time composable using `BroadcastChannel` for the mock or WebSocket for a real backend.
- [ ] Merge incoming events into board state.
- [ ] Implement debounced search and prevent stale responses from overwriting newer results.
- [ ] Combine search and filters with computed state.
- [ ] Clean up timers, channel listeners, and connections when no longer needed.
- [ ] Add presence indicators; treat mock presence as tab-level only.
- [ ] Add a notifications list and badge.

### Phase 7: Dashboard

**Learn:** computed state, charts, and async components.

- [ ] Create computed selectors for counts, overdue cards, and tasks per user.
- [ ] Track the history needed to calculate burndown.
- [ ] Build burndown, tasks-per-user, and status charts.
- [ ] Lazy-load chart components when they enter the viewport.
- [ ] Add a date range filter.
- [ ] Compare a composable-based store with Pinia and document the trade-offs.

### Phase 8: Polish and performance

**Learn:** accessibility, rendering performance, and advanced Vue features.

- [ ] Add a persisted light/dark theme using Vuetify theming.
- [ ] Review unnecessary renders and use computed values and stable keys appropriately.
- [ ] Add custom directives such as autofocus and click-outside.
- [ ] Add reusable formatting functions for relative time and initials.
- [ ] Add route and component transitions.
- [ ] Add virtual scrolling for long lists.
- [ ] Complete an accessibility pass: keyboard alternatives to dragging, ARIA, and focus management.
- [ ] Explore SSR and hydration as an optional extension, evaluating Nuxt or Vue's SSR tooling.
- [ ] Add internationalization as an optional extension.

### Phase 9: Testing, CI, and deployment

**Learn:** testing strategy and delivery.

- [ ] Add unit tests for stores, composables, formatting functions, and navigation guards.
- [ ] Add component tests with Vue Test Utils.
- [ ] Test API handling, including failures, using MSW.
- [ ] Add Playwright tests for login, board creation, card movement, and commenting.
- [ ] Create a GitHub Actions workflow for linting, type-checking, tests, build, and e2e.
- [ ] Add a Dockerfile and nginx configuration, including SPA route fallback.
- [ ] Analyze the production bundle and set appropriate size budgets.

### Optional Phase 10: Real backend

- [ ] Build a NestJS API with PostgreSQL and Prisma or TypeORM.
- [ ] Implement server-side authentication and role-based authorization.
- [ ] Add a WebSocket gateway for real-time updates and presence.
- [ ] Switch from the mock to the real API through environment configuration.
- [ ] Test authentication, authorization, persistence, and real-time behavior end to end.

## Copilot prompt template per phase

> Implement Phase N of the Vue TaskFlow plan. Follow the folder structure and use TypeScript, the Composition API, and `<script setup>`. After coding, explain each new file and why you chose that pattern. Add tests for the new logic.

## Learning checklist

After each phase:

- [ ] I can explain every file Copilot generated.
- [ ] I refactored at least one piece myself.
- [ ] I asked for an alternative approach and compared the two.
- [ ] Tests pass and lint is clean.
- [ ] I committed with a clear message.

## Definition of done

- [ ] Phases 1–9 are complete, except explicitly optional tasks.
- [ ] The production build and type-check pass.
- [ ] Unit and e2e tests pass in CI.
- [ ] The README documents setup, architecture, and lessons learned.

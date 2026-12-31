# TaskFlow: Angular Learning Project Plan

A Kanban and team collaboration app (Trello/Jira Lite) built phase by phase to learn modern Angular.

## Goals
- Learn Angular (v19+) by building one realistic, non-trivial app.
- Use Copilot for each phase, then review and refactor by hand.

## Tech stack
| Concern | Choice |
|---|---|
| Framework | Angular (latest), standalone components, signals |
| Styling/UI | SCSS, Angular Material + CDK |
| State | Signals first, then NgRx SignalStore (comparison) |
| Backend | Start with an in-memory mock API (HTTP interceptor) or `json-server`; optional upgrade to NestJS + PostgreSQL + WebSocket |
| Charts | ng2-charts (Chart.js) or ngx-echarts |
| Testing | Jest or Karma, CDK component harnesses, Playwright e2e |
| CI/CD | GitHub Actions, Docker |

## Target features
- Auth: login, register, roles (admin / member / viewer)
- Boards, lists, and cards with drag and drop, labels, due dates, comments, checklists
- Real-time updates across tabs and users
- Dashboard: burndown, tasks per user, overdue items
- Dark/light theme, search and filters, notifications

## Target folder structure
```
src/app/
  core/        # singletons: auth, interceptors, guards, layout shell
  shared/      # reusable ui, pipes, directives, form controls
  features/
    auth/
    boards/
    cards/
    dashboard/
    settings/
  app.routes.ts
  app.config.ts
```

## Phases and tasks

Each phase ends with working, tested code. Each task is a checkbox.

### Phase 1: Scaffold
**Learn:** CLI, standalone architecture, project config.
- [ ] Generate the app: `npx @angular/cli@latest new taskflow --directory . --style=scss --routing --skip-git`
- [ ] Add Angular Material (`ng add @angular/material`)
- [ ] Create the folder structure above, with path aliases (`@core`, `@shared`, `@features`) in `tsconfig.json`
- [ ] Build an app shell: toolbar, sidenav, `<router-outlet>`
- [ ] Add `environment` configs
- [ ] Add ESLint (`ng add angular-eslint`) and Prettier

### Phase 2: Auth
**Learn:** guards, interceptors, reactive forms, DI.
- [ ] Mock API: in-memory backend as an `HttpInterceptor` (or json-server)
- [ ] `AuthService` with signals (`user`, `isLoggedIn`, `role`)
- [ ] Login and register pages (reactive forms, validators)
- [ ] JWT interceptor (functional `HttpInterceptorFn`)
- [ ] Error interceptor with snackbar notifications
- [ ] `authGuard` and `roleGuard` (functional `CanActivateFn`)
- [ ] Persist the session in localStorage and restore it on startup (`APP_INITIALIZER` / `provideAppInitializer`)

### Phase 3: Boards CRUD
**Learn:** signal-based services, lazy routes, resolvers.
- [ ] Models: `Board`, `List`, `Card`, `User`, `Label`
- [ ] `BoardsService` using signals and `HttpClient`
- [ ] Boards list page with create, rename, and delete dialogs
- [ ] Lazy-loaded `/boards` and `/boards/:id` routes
- [ ] Board resolver and a `TitleStrategy`
- [ ] Loading and empty states (`@if`, `@for` with `track`)
- [ ] Loading interceptor and global progress bar

### Phase 4: Kanban UI
**Learn:** CDK drag-drop, dialogs, components, inputs and outputs.
- [ ] Board view with lists as columns
- [ ] CDK drag-drop for cards within and between lists, and for lists
- [ ] `CardComponent` using signal `input()`, `output()`, and `model()`
- [ ] Card detail dialog or side panel
- [ ] Labels and due-date display
- [ ] Persist ordering with optimistic updates and rollback on failure

### Phase 5: Forms and validation
**Learn:** advanced reactive forms.
- [ ] Card editor form (title, description, assignee, due date, labels)
- [ ] Checklist as a `FormArray` with add and remove
- [ ] Custom validators (sync and async)
- [ ] Custom `ControlValueAccessor` (label picker or rich-text-lite)
- [ ] Comment thread on cards

### Phase 6: Real-time and RxJS
**Learn:** RxJS operators, signal and observable interop.
- [ ] `RealtimeService` using a WebSocket, or `BroadcastChannel` across tabs for the mock
- [ ] Merge incoming events into the board state
- [ ] Search with `debounceTime`, `distinctUntilChanged`, `switchMap`
- [ ] Filters combined with `combineLatest`
- [ ] Use `toSignal` and `toObservable`
- [ ] Presence indicators ("who's viewing this board")
- [ ] Notifications stream and badge

### Phase 7: Dashboard
**Learn:** computed state, charts, `@defer`.
- [ ] Selectors using `computed()` (counts, overdue, per-user)
- [ ] Burndown, tasks-per-user, and status charts
- [ ] Lazy-load charts with `@defer (on viewport)`
- [ ] Date range filter
- [ ] Optionally re-implement the store with NgRx SignalStore and compare

### Phase 8: Polish and performance
**Learn:** UX, accessibility, rendering performance.
- [ ] Light/dark theme with Material theming and a persisted toggle
- [ ] `ChangeDetectionStrategy.OnPush` everywhere, and review zoneless mode
- [ ] Custom directives (`appAutofocus`, `appClickOutside`) and pipes (`timeAgo`, `initials`)
- [ ] Route and component animations
- [ ] Virtual scroll for long lists
- [ ] Accessibility pass (keyboard drag-drop, ARIA, focus management)
- [ ] SSR and hydration (`ng add @angular/ssr`)
- [ ] i18n (optional)

### Phase 9: Testing, CI, deployment
**Learn:** testing strategy and delivery.
- [ ] Unit tests for services, pipes, and guards
- [ ] Component tests using harnesses
- [ ] Interceptor tests with `HttpTestingController`
- [ ] Playwright e2e: login, create board, drag card, comment
- [ ] GitHub Actions workflow: lint, test, build, e2e
- [ ] Dockerfile and nginx config
- [ ] Bundle analysis and budgets

### Optional Phase 10: Real backend
- [ ] NestJS API with PostgreSQL (Prisma or TypeORM)
- [ ] JWT auth and role guards on the server
- [ ] WebSocket gateway
- [ ] Swap the mock for the real API through environment config

## Copilot prompt template per phase
> "Implement Phase N of PLAN.md. Follow the conventions in the folder structure. Use standalone components, signals, and OnPush. After coding, explain each new file and why you chose that pattern. Add tests for the new logic."

## Learning checklist (after each phase)
- [ ] I can explain every file Copilot generated
- [ ] I refactored at least one piece myself
- [ ] I asked for an alternative approach and compared the two
- [ ] Tests pass and lint is clean
- [ ] I committed with a clear message

## Definition of done (project)
- All phases 1–9 checked off
- `ng build` passes with no budget warnings
- Unit tests and e2e tests pass in CI
- README documents setup, architecture, and trade-offs learned

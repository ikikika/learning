# TaskFlow

A Vue 3 Kanban and team collaboration app built from the Vue learning plan.

## Features

- Development-only mock authentication with login, registration, roles, and session persistence
- Board, list, and card CRUD with optimistic drag-and-drop ordering
- Card labels, assignees, due dates, checklists, comments, search, and label filters
- Cross-tab real-time events through `BroadcastChannel`
- Dashboard metrics and lightweight burndown, status, and workload views
- Persisted light/dark theme and responsive app shell

## Stack

Vue 3, TypeScript, Composition API, Vite, Pinia, Vue Router, Vuetify, SCSS-ready styles, VeeValidate/Zod dependencies, vue-draggable-plus, and Vitest.

## Setup

```bash
npm install
npm run dev
```

Open `http://localhost:5173`. The login page is prefilled with `alex@taskflow.dev`; any password is accepted by the mock auth service.

## Commands

```bash
npm run dev
npm run type-check
npm run test:unit -- --run
npm run lint
npm run build
```

## Architecture

- `src/features` is reserved for domain modules; the current implementation keeps the core screens in `src/views`
- `src/stores` contains Pinia auth and board state
- `src/types` contains shared TypeScript models
- `src/composables/useRealtime.ts` encapsulates tab-level BroadcastChannel events
- Board data and sessions persist in `localStorage`

Mock authentication is intentionally not a security boundary. Replace it with server-issued sessions and enforce role authorization in the backend before production use.

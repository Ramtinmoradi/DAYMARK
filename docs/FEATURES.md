# DAYMARK — Implemented Screens & Workflows

## 1. Today Dashboard (`/today`)
- Displays formatted current date, greeting (`Good morning, Elena`), and notifications icon button with unread orange indicator dot.
- **Daily Productivity Card**: Live count (`X of Y tasks done`), percentage badge, `#D99155` progress bar, remaining count, and next active task time.
- **Completed-Day Banner**: Appears automatically when all today's tasks are completed.
- **Today's Tasks**: Sorted chronologically by due time; supports inline checkbox toggling and navigation to Task Details.
- **Upcoming Deadlines**: Active tasks due in the next 7 days (excluding today).
- **Quick Create FAB**: Navigates to `/tasks/create?returnTo=/today`.

## 2. All Tasks (`/tasks`)
- Live search across title, description, project name, date, priority, and status.
- Filter chips: `All (N)`, `Upcoming (N)`, `Completed (N)`.
- Sort toggle: `Due Date` vs. `Priority`.
- Grouped sections (`Overdue`, `Today · MMM D`, `Tomorrow · MMM D`, weekday groups, or `High/Medium/Low Priority`).

## 3. Task Details (`/tasks/:id`)
- Contextual header with back navigation and overflow menu (`Edit Task`, `Duplicate Task`, `Delete Task`).
- Handles missing/invalid task IDs with `Task Not Found` view and `Return to All Tasks` recovery button.
- Subtask checklist with live progress bar, toggle, delete, and inline `Add Subtask`.
- Sticky footer action toggling between `Mark Task Complete` and `Restore Completed Task`.

## 4. Create New Task (`/tasks/create`)
- Contextual close header with `Discard unsaved task?` confirmation dialog when dirty.
- Required title validation, optional description, dynamic project pills (`Unassigned` + all projects), date & time pickers, 3-level priority selector, and reminder toggle + offset (`15 min`, `30 min`, `1 hour`).
- Displays `Task saved.` banner with `View Task` and `All Tasks` links on success.

## 5. Projects (`/projects`)
- 3-up KPI row (`Total Tasks`, `Completed`, `Progress`).
- Category filter chips (`All`, `Product`, `Client`, `Internal`).
- Project overview cards with progress bar and due date.
- Project details sheet listing associated tasks, plus edit modal and delete confirmation (reassigning tasks to `Unassigned`).

## 6. Calendar (`/calendar`)
- Monthly calendar grid with `Today` shortcut and previous/next month navigation (synchronizing selected day when switching months).
- Day cells show up to 2 indicator dots (accent orange if any active High-priority task exists on that date).
- Displays tasks scheduled for the selected date with empty-state `Schedule a task` shortcut passing the selected date to Create New Task.

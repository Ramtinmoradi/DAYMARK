# DAYMARK — Implemented Screens & Empty-State Behavior

All six screens operate exclusively on live Hive data and display clean, intentional empty states when no user data exists:

## 1. Today Dashboard (`/today`)
- **Empty State**: Displays `0 of 0 tasks done`, `0%`, `0 remaining today`, `Next: No tasks`, hides the completed-day banner, shows `No tasks scheduled for today` with a `Create Task` action, shows `No upcoming deadlines in the next 7 days.`, and hides the notification badge dot.
- **Populated State**: Computes metrics, upcoming deadlines, and urgent notifications strictly from Hive tasks.

## 2. All Tasks (`/tasks`)
- **Empty State**: Displays `0 active · 0 completed`, `All (0)` / `Upcoming (0)` / `Completed (0)`, and `No tasks yet` with a `Create Task` action (or `Clear filters` when tasks exist but filters exclude them).

## 3. Task Details (`/tasks/:id`)
- Displays `Task Not Found` with `Return to All Tasks` for invalid/missing IDs. Never substitutes a random task.

## 4. Create New Task (`/tasks/create`)
- Defaults project selection to `Unassigned` when no projects exist, validates required title, and persists directly to Hive.

## 5. Projects (`/projects`)
- **Empty State**: Displays `0 active workspaces`, `0` Total Tasks / `0` Completed / `0%` Progress, and `No projects yet` with a `Create Project` action.
- **Deletion Policy**: Deleting a project safely moves all assigned tasks to `Unassigned` (`projectId = null`) in Hive.

## 6. Calendar (`/calendar`)
- Displays the real current month grid with zero task indicator dots when empty, and `No tasks scheduled for <Date>` with a `Schedule a task` shortcut.

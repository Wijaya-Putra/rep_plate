# All screens use shadcn_ui, not material_ui

The old UI had one crowded screen and was hard to navigate. We rebuild every screen with the `shadcn_ui` package in one spec, with 4 bottom tabs (Home, Food, Workout, Profile). We rejected a mixed UI (new tabs on shadcn_ui, inner screens on Material) because two widget systems make later UI tasks harder. The cost is a large diff, so the work splits into one task for each tab plus one for the inner screens.

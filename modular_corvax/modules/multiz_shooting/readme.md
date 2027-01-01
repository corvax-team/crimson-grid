## Multi-Z shooting

Module ID: MULTIZ_SHOOTING

### Description:

Projectiles can hit targets one z level above or below the shooter.

- The projectile goes up on the first open tile on its way, and goes down past the roof edge (`zPassOut()` and `zPassIn()`).
- The upper end of the shot may be no further from the roof edge than the lower end. The projectile counts tiles in flight, so this holds for anyone on its way.
- Projectiles tied to the shooter by a line have `crosses_z_levels = FALSE` and stay on their level.
- Automatic fire reaches other levels up to the edge of the screen.
- Scopes aim at the level shown on the screen, including the level below open space.
- Targets straight above or below no longer count as point blank.

### TG Proc/File Changes:

- `code/modules/projectiles/projectile.dm`: `aim_projectile`, `fire`, `process_movement`, `reflect`
- `code/modules/projectiles/gun.dm`: `process_burst`, `process_fire`
- `code/datums/components/fullauto.dm`: `on_mouse_down`, `process_shot`
- `code/datums/components/scope.dm`: `get_target`, `calculate_params`

### Modular Overrides:

- N/A

### Defines:

- N/A

### Included files that are not contained in this module:

- N/A

### Credits:

- Corvax team

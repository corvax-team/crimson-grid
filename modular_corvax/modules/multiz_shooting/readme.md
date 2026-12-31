## Multi-Z shooting

Module ID: MULTIZ_SHOOTING

### Description:

Projectiles can hit targets on connected z levels.

- The projectile changes level on the first open tile on its way (`zPassOut()` and `zPassIn()`).
- The upper end of the shot may be no further from the roof edge than the lower end. Otherwise the shot is blocked.
- Projectiles tied to the shooter by a line have `crosses_z_levels = FALSE` and stay on their level.
- Automatic fire reaches other levels up to the edge of the screen.
- Targets straight above or below no longer count as point blank.

### TG Proc/File Changes:

- `code/modules/projectiles/projectile.dm`: `aim_projectile`, `fire`, `process_movement`, `reflect`
- `code/modules/projectiles/gun.dm`: `process_burst`, `process_fire`
- `code/datums/components/fullauto.dm`: `on_mouse_down`, `process_shot`

### Modular Overrides:

- N/A

### Defines:

- N/A

### Included files that are not contained in this module:

- N/A

### Credits:

- Corvax team

const KEY_TO_BYOND: Record<string, string> = {
  DEL: 'Delete',
  DELETE: 'Delete',
  DOWN: 'South',
  ARROWDOWN: 'South',
  END: 'Southwest',
  HOME: 'Northwest',
  INSERT: 'Insert',
  LEFT: 'West',
  ARROWLEFT: 'West',
  PAGEDOWN: 'Southeast',
  PAGEUP: 'Northeast',
  RIGHT: 'East',
  ARROWRIGHT: 'East',
  ' ': 'Space',
  UP: 'North',
  ARROWUP: 'North',
  ESCAPE: 'Escape',
  TAB: 'Tab',
  ENTER: 'Enter',
  BACKSPACE: 'Back',
  SHIFT: 'Shift',
  CONTROL: 'Ctrl',
  ALT: 'Alt',
};

type KeyInput = Pick<KeyboardEvent, 'code' | 'key'>;

export class LobbyKeys {
  // Remembers the name a key was sent with, a layout switch can rename it before the release
  private held = new Map<string, string>();

  constructor(private send: (command: string) => void) {}

  down(e: KeyInput) {
    const id = e.code || e.key;
    if (!id || this.held.has(id)) return;
    const name = byondKey(e);
    this.held.set(id, name);
    this.send(`KeyDown "${name}" 0 0 0 0`);
  }

  up(e: KeyInput) {
    this.release(e.code || e.key);
  }

  releaseAll() {
    for (const id of [...this.held.keys()]) {
      this.release(id);
    }
  }

  private release(id: string) {
    const name = this.held.get(id);
    if (!name) return;
    this.held.delete(id);
    this.send(`KeyUp "${name}" 0 0 0 0`);
  }
}

// Modifiers go out as their own keys, the server builds the combinations
function byondKey(e: KeyInput): string {
  const physical = /^(?:Key|Digit)(.)$/.exec(e.code);
  if (physical) return physical[1];
  const upper = e.key.toUpperCase();
  return KEY_TO_BYOND[upper] || upper;
}

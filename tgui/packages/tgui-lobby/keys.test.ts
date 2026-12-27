import { beforeEach, describe, expect, it } from 'bun:test';

import { LobbyKeys } from './keys';

const ALT = { code: 'AltLeft', key: 'Alt' };
const SHIFT = { code: 'ShiftLeft', key: 'Shift' };

describe('LobbyKeys', () => {
  let held: Set<string>;
  let keys: LobbyKeys;

  beforeEach(() => {
    held = new Set();
    keys = new LobbyKeys((command) => {
      const [verb, name] = command.split(' ');
      if (verb === 'KeyDown') held.add(name);
      else held.delete(name);
    });
  });

  for (const [first, second] of [
    [ALT, SHIFT],
    [SHIFT, ALT],
  ]) {
    it(`leaves nothing held when ${first.key} is pressed and released before ${second.key}`, () => {
      keys.down(first);
      keys.down(second);
      expect(held.size).toBe(2);
      keys.up(first);
      keys.up(second);
      expect(held.size).toBe(0);
    });
  }

  it('releases a key under the name it was pressed with', () => {
    keys.down({ code: 'KeyX', key: 'x' });
    expect([...held]).toEqual(['"X"']);
    keys.up({ code: 'KeyX', key: 'ч' });
    expect(held.size).toBe(0);
  });

  it('releases everything when the window loses focus', () => {
    keys.down(ALT);
    keys.releaseAll();
    expect(held.size).toBe(0);
    keys.down(ALT);
    expect([...held]).toEqual(['"Alt"']);
  });
});

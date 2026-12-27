import './styles/main.scss';

import { loadMappings, loadStyleSheet } from 'common/assets';
import { createRoot, type Root } from 'react-dom/client';
import { assetMap } from './assets';
import { LobbyKeys } from './keys'; // CORVAX EDIT ADD - Stuck modifiers
import { LobbyMenu } from './LobbyMenu';
import { updateScaling } from './scaling';

let reactRoot: Root | null = null;

document.onreadystatechange = () => {
  if (document.readyState !== 'complete') return;

  updateScaling();

  window.addEventListener('resize', () => {
    updateScaling();
  });

  // CORVAX EDIT CHANGE START - Modifiers no longer stay held after Alt+Shift or Alt+Tab
  const keys = new LobbyKeys((command) => Byond.command(command));

  window.addEventListener('keydown', (e) => keys.down(e));
  window.addEventListener('keyup', (e) => keys.up(e));
  window.addEventListener('blur', () => keys.releaseAll());
  // CORVAX EDIT CHANGE END

  Byond.winget('mapwindow.map_lobby_selector').then(
    (info: { size: string }) => {
      Byond.winset('lobby_menu', { size: info.size });
    },
  );

  if (!reactRoot) {
    const root = document.getElementById('react-root');
    reactRoot = createRoot(root!);
  }

  reactRoot.render(<LobbyMenu />);

  Byond.subscribeTo('asset/stylesheet', loadStyleSheet);
  Byond.subscribeTo('asset/mappings', (payload: Record<string, string>) => {
    loadMappings(payload, assetMap);
  });
};

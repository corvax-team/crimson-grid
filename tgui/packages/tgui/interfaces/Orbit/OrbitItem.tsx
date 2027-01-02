import { Button, Icon, Stack, Tooltip } from 'tgui-core/components';
import { capitalizeFirst } from 'tgui-core/string';

import { useBackend } from '../../backend';
import { VIEWMODE } from './constants'; // CORVAX EDIT ADD - ORBIT_DEPARTMENTS
import { getDisplayColor, getDisplayName } from './helpers';
import { JobIcon } from './JobIcon';
import { OrbitTooltip } from './OrbitTooltip';
import type { Antagonist, Observable, OrbitData, ViewMode } from './types';

type Props = {
  item: Observable | Antagonist;
  realNameDisplay: boolean;
  viewMode: ViewMode;
  color: string | undefined;
};

// CORVAX EDIT ADD START - ORBIT_DEPARTMENTS
/** Black or white, whichever is read better on this #rrggbb color */
function readableTextColor(color: string): string {
  const [red, green, blue] = [1, 3, 5].map((start) =>
    Number.parseInt(color.slice(start, start + 2), 16),
  );
  return red * 0.299 + green * 0.587 + blue * 0.114 > 140 ? '#000' : '#fff';
}
// CORVAX EDIT ADD END

/** Each button on the observable section */
export function OrbitItem(props: Props) {
  const { item, realNameDisplay, viewMode, color } = props;
  const { full_name, icon_state, name, orbiters, ref } = item;

  const { data } = useBackend<OrbitData>();
  const { orbiting } = data;

  const selected = ref === orbiting?.ref;
  const validIcon = !!icon_state && icon_state !== 'hudunknown';

  // CORVAX EDIT ADD START - ORBIT_DEPARTMENTS
  const byDepartment = viewMode === VIEWMODE.Department;
  const departmentColor = byDepartment ? item.department_color : undefined;
  const awayFromKeyboard = 'client' in item && !item.client;
  // CORVAX EDIT ADD END

  const hasTooltip = item.health || item.extra;

  return (
    <Tooltip
      content={
        hasTooltip ? (
          <OrbitTooltip item={item} realNameDisplay={realNameDisplay} />
        ) : null
      }
    >
      <Stack g={0}>
        {validIcon && <JobIcon item={item} realNameDisplay={realNameDisplay} />}

        <Button
          // CORVAX EDIT CHANGE START - ORBIT_DEPARTMENTS. ORIGINAL: color={getDisplayColor(item, viewMode, color)}
          color={byDepartment ? 'grey' : getDisplayColor(item, viewMode, color)}
          backgroundColor={departmentColor}
          textColor={departmentColor && readableTextColor(departmentColor)}
          opacity={byDepartment && awayFromKeyboard ? 0.6 : 1}
          // CORVAX EDIT CHANGE END
          pl={validIcon && 0.5}
        >
          <Stack>
            <Stack.Item>
              {realNameDisplay
                ? capitalizeFirst(name || full_name)
                : capitalizeFirst(getDisplayName(full_name, name))}
            </Stack.Item>
            {!!orbiters && (
              <Stack.Item>
                <Icon name="ghost" />
                {orbiters}
              </Stack.Item>
            )}
          </Stack>
          {selected && <div className="OrbitItem__selected" />}
        </Button>
      </Stack>
    </Tooltip>
  );
}

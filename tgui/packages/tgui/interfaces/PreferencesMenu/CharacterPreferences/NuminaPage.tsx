import { useBackend } from 'tgui/backend';
import {
  Box,
  DmIcon,
  Icon,
  Section,
  Stack,
  Tooltip,
} from 'tgui-core/components';

import { LoadingScreen } from '../../common/LoadingScreen';
import type { NuminaInfo, PreferencesMenuData } from '../types';
import { useServerPrefs } from '../useServerPrefs';

type NuminaCardProps = {
  numina: NuminaInfo;
  level: number;
  pointsAvailable: number;
  pointsSpent: number;
  onDotClick: (position: number) => void;
};

function NuminaCard(props: NuminaCardProps) {
  const { numina, level, pointsAvailable, pointsSpent, onDotClick } = props;
  const pointsRemaining = pointsAvailable - pointsSpent;
  const maxLevel = numina.max_level || 5;

  return (
    <Box
      style={{
        width: '25%',
        minWidth: '130px',
        padding: '6px',
        boxSizing: 'border-box',
      }}
    >
      <Section>
        <Stack vertical align="center">
          {numina.icon && numina.icon_state && (
            <Stack.Item>
              <DmIcon
                icon={numina.icon}
                icon_state={numina.icon_state}
                height="64px"
                width="64px"
              />
            </Stack.Item>
          )}
          <Stack.Item>
            <Tooltip
              content={
                <>
                  {numina.desc.split('\n').map((line, i) => (
                    <Box key={i}>{line}</Box>
                  ))}
                </>
              }
            >
              <Box bold textAlign="center">
                {numina.name}
              </Box>
            </Tooltip>
          </Stack.Item>
          <Stack.Item>
            <Stack justify="center">
              {Array.from({ length: maxLevel }, (_, i) => {
                const position = i + 1;
                const filled = position <= level;
                const wouldIncrease = position > level;
                const canAfford = pointsRemaining >= position - level;
                const clickable = filled || canAfford;
                return (
                  <Stack.Item key={i}>
                    <Icon
                      name="circle"
                      color={
                        filled
                          ? 'white'
                          : wouldIncrease && !canAfford
                            ? 'rgba(255,255,255,0.07)'
                            : 'rgba(255,255,255,0.18)'
                      }
                      onClick={
                        clickable ? () => onDotClick(position) : undefined
                      }
                      style={{
                        cursor: clickable ? 'pointer' : 'not-allowed',
                        fontSize: '13px',
                        margin: '0 2px',
                      }}
                    />
                  </Stack.Item>
                );
              })}
            </Stack>
          </Stack.Item>
        </Stack>
      </Section>
    </Box>
  );
}

type NuminaInnerProps = {
  numina: Record<string, NuminaInfo>;
};

function NuminaInner(props: NuminaInnerProps) {
  const { numina } = props;
  const { act, data } = useBackend<PreferencesMenuData>();

  const numinaLevels = data.numina_levels || {};
  const availableNumina = new Set(data.available_numina || []);
  const pointsAvailable = data.numina_points_available ?? 0;
  const pointsSpent = data.numina_points_spent ?? 0;
  const pointsRemaining = pointsAvailable - pointsSpent;

  const handleDotClick = (
    path: string,
    position: number,
    currentLevel: number,
  ) => {
    const newLevel =
      position <= currentLevel ? (position === 1 ? 0 : position) : position;
    act('set_numina_level', { numina: path, level: newLevel });
  };

  const entries = Object.entries(numina).filter(
    ([path]) => availableNumina.has(path) || path in numinaLevels,
  );

  if (pointsAvailable === 0) {
    return (
      <Stack align="center" fill>
        <Stack.Item>
          <Box color="label" textAlign="center">
            Этот тип охотников не владеет Нуминой.
          </Box>
        </Stack.Item>
      </Stack>
    );
  }

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Box fontSize={1.5} bold textAlign="center">
          Нумина
        </Box>
      </Stack.Item>
      <Stack.Item>
        <Stack justify="center">
          {Array.from({ length: pointsAvailable }, (_, i) => {
            const filled = i < pointsRemaining;
            return (
              <Stack.Item key={i}>
                <Icon
                  name="circle"
                  color={
                    filled
                      ? pointsRemaining < 0
                        ? 'red'
                        : 'white'
                      : 'rgba(255,255,255,0.18)'
                  }
                  style={{ fontSize: '10px', margin: '0 1px' }}
                />
              </Stack.Item>
            );
          })}
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Box color="label" textAlign="center">
          Осталось точек: {pointsRemaining >= 0 ? pointsRemaining : 0} /{' '}
          {pointsAvailable}
        </Box>
      </Stack.Item>
      <Stack.Item>
        <Box color="label" textAlign="center">
          <i>
            Нумина — особые способности, доступные охотникам. Набор
            зависит от вашего типа. Наведите курсор на название, чтобы увидеть
            описание.
          </i>
        </Box>
      </Stack.Item>
      <Stack.Item grow overflowY="auto">
        {entries.length === 0 ? (
          <Box color="label" textAlign="center" mt={2}>
            Для этого типа охотников нумины пока не реализованы.
          </Box>
        ) : (
          <Box
            style={{
              display: 'flex',
              flexWrap: 'wrap',
              justifyContent: 'center',
              padding: '8px',
            }}
          >
            {entries.map(([path, info]) => {
              const level = numinaLevels[path] ?? 0;
              return (
                <NuminaCard
                  key={path}
                  numina={info}
                  level={level}
                  pointsAvailable={pointsAvailable}
                  pointsSpent={pointsSpent}
                  onDotClick={(position) =>
                    handleDotClick(path, position, level)
                  }
                />
              );
            })}
          </Box>
        )}
      </Stack.Item>
    </Stack>
  );
}

export function NuminaPage() {
  const serverData = useServerPrefs();

  if (!serverData) {
    return <LoadingScreen />;
  }

  return <NuminaInner numina={serverData.numina || {}} />;
}

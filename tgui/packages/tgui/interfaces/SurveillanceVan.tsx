import { useState } from 'react';
import {
  Box,
  Button,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { sanitizeText } from '../sanitize';

type Call = {
  frequency: string;
  label: string;
};

type SheetRecord = {
  id: number;
  /** City time of the first line. */
  started: string;
  label: string;
  /** Sheet number within one long recording. */
  sheet: number;
};

type Data = {
  calls: Call[];
  /** False right after a scan, until the equipment is ready again. */
  can_scan: BooleanLike;
  /** Frequency of the tapped call, null when none is tapped. */
  tapped: string | null;
  /** BYOND direction of the microphone, 0 when it is off. */
  mic_dir: number;
  /** Everything the van has recorded, the oldest first. */
  records: SheetRecord[];
  /** The open record with its text as HTML, null when none is open. */
  viewed: { id: number; text: string } | null;
  /** False right after printing. */
  can_print: BooleanLike;
};

/** BYOND directions laid out like a compass. 0 is the van itself. */
const COMPASS = [
  [
    { dir: 9, icon: 'arrow-up', rotation: -45, tooltip: 'Северо-запад' },
    { dir: 1, icon: 'arrow-up', rotation: 0, tooltip: 'Север' },
    { dir: 5, icon: 'arrow-up', rotation: 45, tooltip: 'Северо-восток' },
  ],
  [
    { dir: 8, icon: 'arrow-up', rotation: -90, tooltip: 'Запад' },
    { dir: 0, icon: 'power-off', rotation: 0, tooltip: 'Выключить' },
    { dir: 4, icon: 'arrow-up', rotation: 90, tooltip: 'Восток' },
  ],
  [
    { dir: 10, icon: 'arrow-up', rotation: -135, tooltip: 'Юго-запад' },
    { dir: 2, icon: 'arrow-up', rotation: 180, tooltip: 'Юг' },
    { dir: 6, icon: 'arrow-up', rotation: 135, tooltip: 'Юго-восток' },
  ],
];

export const SurveillanceVan = () => {
  const [showRecords, setShowRecords] = useState(false);

  return (
    <Window title="Прослушка" width={380} height={510} theme="ntos">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Tabs fluid textAlign="center">
              <Tabs.Tab
                icon="headphones"
                selected={!showRecords}
                onClick={() => setShowRecords(false)}
              >
                Эфир
              </Tabs.Tab>
              <Tabs.Tab
                icon="file-lines"
                selected={showRecords}
                onClick={() => setShowRecords(true)}
              >
                Записи
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>
          {showRecords ? (
            <>
              <Stack.Item height="170px">
                <RecordList />
              </Stack.Item>
              <Stack.Item grow>
                <RecordView />
              </Stack.Item>
            </>
          ) : (
            <>
              <Stack.Item grow>
                <CallList />
              </Stack.Item>
              <Stack.Item>
                <Microphone />
              </Stack.Item>
            </>
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};

const CallList = () => {
  const { act, data } = useBackend<Data>();
  const { calls, can_scan, tapped } = data;

  return (
    <Section
      fill
      scrollable
      title="Звонки поблизости"
      buttons={
        <Button icon="rotate" disabled={!can_scan} onClick={() => act('scan')}>
          Обновить
        </Button>
      }
    >
      {calls.length === 0 && <NoticeBox info>Эфир чист.</NoticeBox>}
      {calls.map((call) => {
        const isTapped = call.frequency === tapped;
        return (
          <Button
            key={call.frequency}
            fluid
            ellipsis
            mb={0.5}
            icon={isTapped ? 'headphones' : 'phone'}
            selected={isTapped}
            onClick={() =>
              isTapped ? act('stop') : act('tap', { frequency: call.frequency })
            }
          >
            {call.label}
          </Button>
        );
      })}
    </Section>
  );
};

const RecordList = () => {
  const { act, data } = useBackend<Data>();
  const { records, viewed } = data;

  return (
    <Section fill scrollable>
      {records.length === 0 && <NoticeBox info>Записей нет.</NoticeBox>}
      {records.toReversed().map(({ id, started, label, sheet }) => (
        <Button
          key={id}
          fluid
          ellipsis
          mb={0.5}
          icon="file-lines"
          selected={id === viewed?.id}
          onClick={() => act('view', { id })}
        >
          {`${started}${sheet > 1 ? `, лист ${sheet}` : ''} ${label}`}
        </Button>
      ))}
    </Section>
  );
};

const RecordView = () => {
  const { act, data } = useBackend<Data>();
  const { viewed, can_print } = data;

  return (
    <Section
      fill
      scrollable
      title="Просмотр"
      buttons={
        <Button
          icon="print"
          disabled={!viewed || !can_print}
          onClick={() => act('print')}
        >
          Распечатать
        </Button>
      }
    >
      {viewed ? (
        <Box
          style={{ overflowWrap: 'anywhere' }}
          dangerouslySetInnerHTML={{ __html: sanitizeText(viewed.text) }}
        />
      ) : (
        <NoticeBox info>Выберите запись.</NoticeBox>
      )}
    </Section>
  );
};

const Microphone = () => {
  const { act, data } = useBackend<Data>();
  const { mic_dir } = data;

  return (
    <Section title="Направленный микрофон">
      <Stack align="center" justify="center">
        <Stack.Item>
          {COMPASS.map((row) => (
            <Box key={row[0].dir}>
              {row.map(({ dir, icon, rotation, tooltip }) => (
                <Button
                  key={dir}
                  width="38px"
                  height="38px"
                  lineHeight="38px"
                  textAlign="center"
                  icon={icon}
                  iconRotation={rotation}
                  tooltip={tooltip}
                  disabled={dir === 0 && !mic_dir}
                  selected={dir !== 0 && dir === mic_dir}
                  onClick={() => (dir ? act('aim', { dir }) : act('stop'))}
                />
              ))}
            </Box>
          ))}
        </Stack.Item>
      </Stack>
    </Section>
  );
};

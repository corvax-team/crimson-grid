import { sortBy } from 'es-toolkit';
import { filter } from 'es-toolkit/compat';
import { useState } from 'react';
import { useBackend, useLocalState } from 'tgui/backend';
import {
  Box,
  Button,
  Input,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import { CRIMESTATUS2COLOR } from './constants';
import { isFound, PhoneLookup, SEARCH_MODES } from './PhoneLookup'; // CORVAX EDIT CHANGE - PHONE_MEDIA. ORIGINAL: import { isRecordMatch } from './helpers';
import type { SecurityRecord, SecurityRecordsData } from './types';

/** Tabs on left, with search bar */
export const SecurityRecordTabs = (props) => {
  const { act, data } = useBackend<SecurityRecordsData>();
  const { higher_access, records = [], station_z, phone_lookup } = data; // CORVAX EDIT CHANGE - PHONE_MEDIA. ORIGINAL: const { higher_access, records = [], station_z } = data;

  const errorMessage = !records.length
    ? 'Записи не найдены.'
    : 'Нет совпадений. Скорректируйте поиск.';

  const [search, setSearch] = useState('');

  // CORVAX EDIT CHANGE START - PHONE_MEDIA. ORIGINAL: filter(records, (record) => isRecordMatch(record, search)),
  const [modeIndex, setModeIndex] = useState(0);
  const mode = SEARCH_MODES[modeIndex];
  const byName = mode.id === 'endpost';
  const query = search.trim();
  // The answer is shown only beside the request it was given to
  const lookup =
    mode.id !== 'person' &&
    phone_lookup?.query === query &&
    !!phone_lookup.by_name === byName
      ? phone_lookup
      : null;

  const lookUpPhone = (value: string) => {
    setSearch(value);
    if (mode.id !== 'person' && value.trim()) {
      act('phone_lookup', { query: value, by_name: byName });
    }
  };

  const sorted = sortBy(
    filter(records, (record) => isFound(record, mode.id, query, lookup)),
    [(record) => record.name],
  );
  // CORVAX EDIT CHANGE END

  return (
    <Stack fill vertical>
      <Stack.Item>
        {/* CORVAX EDIT CHANGE START - PHONE_MEDIA. ORIGINAL: <Input fluid placeholder="Имя/Должность/Отпечатки" onChange={setSearch} expensive /> */}
        <Stack>
          <Stack.Item grow>
            <Input
              fluid
              placeholder={mode.placeholder}
              maxLength={64}
              onEnter={lookUpPhone}
              onChange={setSearch}
              expensive
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              icon={mode.icon}
              tooltip={mode.tooltip}
              tooltipPosition="bottom-end"
              onClick={() =>
                setModeIndex((modeIndex + 1) % SEARCH_MODES.length)
              }
            />
          </Stack.Item>
        </Stack>
        {/* CORVAX EDIT CHANGE END */}
      </Stack.Item>
      {/* CORVAX EDIT ADD START - PHONE_MEDIA */}
      {!!lookup && (
        <Stack.Item>
          <PhoneLookup lookup={lookup} />
        </Stack.Item>
      )}
      {mode.id !== 'person' && !!query && !lookup && !sorted.length && (
        <Stack.Item>
          <Button fluid icon="search" onClick={() => lookUpPhone(search)}>
            {mode.ask}
          </Button>
        </Stack.Item>
      )}
      {/* CORVAX EDIT ADD END */}
      <Stack.Item grow>
        <Section fill scrollable>
          <Tabs vertical>
            {!sorted.length
              ? (mode.id === 'person' || !query) && (
                  <NoticeBox>{errorMessage}</NoticeBox>
                ) // CORVAX EDIT CHANGE - PHONE_MEDIA. ORIGINAL: <NoticeBox>{errorMessage}</NoticeBox>
              : sorted.map((record, index) => (
                  <CrewTab record={record} key={index} />
                ))}
          </Tabs>
        </Section>
      </Stack.Item>
      <Stack.Item align="center">
        <Stack fill>
          <Stack.Item>
            <Button
              disabled
              icon="plus"
              tooltip="Вставьте фотографию метр-на-метр в терминал, чтобы добавить запись. Вам не нужно включать экран."
            >
              Создать
            </Button>
          </Stack.Item>
          {/* DARKPACK REMOVAL START - Security console and records */}
          {/* <Stack.Item>
            <Button.Confirm
              content="Очистить"
              disabled={!higher_access || !station_z}
              icon="trash"
              onClick={() => act('purge_records')}
              tooltip="Очищает всю базу данных преступников."
            />
          </Stack.Item> */}
          {/* DARKPACK REMOVAL END */}
        </Stack>
      </Stack.Item>
    </Stack>
  );
};

/** Individual record */
const CrewTab = (props: { record: SecurityRecord }) => {
  const [selectedRecord, setSelectedRecord] = useLocalState<
    SecurityRecord | undefined
  >('securityRecord', undefined);

  const { act, data } = useBackend<SecurityRecordsData>();
  const { assigned_view } = data;
  const { record } = props;
  const { crew_ref, name, wanted_status } = record; // CORVAX EDIT CHANGE - PHONE_MEDIA. ORIGINAL: const { crew_ref, name, job_icon, wanted_status } = record;

  /** Chooses a record */
  const selectRecord = (record: SecurityRecord) => {
    if (selectedRecord?.crew_ref === crew_ref) {
      setSelectedRecord(undefined);
    } else {
      // See MedicalRecords/RecordTabs.tsx for explanation
      if (selectedRecord === undefined) {
        setTimeout(() => {
          act('view_record', {
            assigned_view: assigned_view,
            crew_ref: crew_ref,
          });
        });
      }
      setSelectedRecord(record);
      act('view_record', { assigned_view: assigned_view, crew_ref: crew_ref });
    }
  };

  const isSelected = selectedRecord?.crew_ref === crew_ref;

  return (
    <Tabs.Tab
      className="candystripe"
      onClick={() => selectRecord(record)}
      selected={isSelected}
    >
      <Box bold={isSelected} color={CRIMESTATUS2COLOR[wanted_status]}>
        {/* CORVAX EDIT CHANGE - PHONE_MEDIA: icons gave jobs away. ORIGINAL: <Icon name={job_icon || 'question'} /> {name} */}
        {name}
      </Box>
    </Tabs.Tab>
  );
};

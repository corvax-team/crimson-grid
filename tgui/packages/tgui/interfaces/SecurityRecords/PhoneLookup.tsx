// THIS IS A CRIMSON UI FILE
import { Box, Icon } from 'tgui-core/components';

import { isRecordMatch } from './helpers';
import type { SecurityRecord, SecurityRecordsData } from './types';

export type Lookup = NonNullable<SecurityRecordsData['phone_lookup']>;

/** What the search field looks for. The button beside it goes through these in a circle */
export const SEARCH_MODES = [
  {
    id: 'person',
    icon: 'user',
    placeholder: 'Имя или отпечатки',
    tooltip: 'Поиск по людям',
    ask: '',
  },
  {
    id: 'phone',
    icon: 'phone',
    placeholder: 'Номер телефона',
    tooltip: 'Поиск по номеру телефона',
    ask: 'Проверить номер',
  },
  {
    id: 'endpost',
    icon: 'bullhorn',
    placeholder: 'Ник в EndPost',
    tooltip: 'Поиск по нику в EndPost',
    ask: 'Найти по нику',
  },
] as const;

export type SearchMode = (typeof SEARCH_MODES)[number]['id'];

/** Whether a record stays in the list. An EndPost name is known only to the server, so its answer picks the record */
export const isFound = (
  record: SecurityRecord,
  mode: SearchMode,
  query: string,
  lookup: Lookup | null,
) => {
  if (!query) return true;
  switch (mode) {
    case 'phone': {
      const digits = query.replace(/\D/g, '');
      return !!digits && !!record.phone?.includes(digits);
    }
    case 'endpost':
      return !!lookup && record.crew_ref === lookup.crew_ref;
    default:
      return isRecordMatch(record, query);
  }
};

/** What the carrier or EndPost answered about the number or name typed into the search */
export const PhoneLookup = (props: { lookup: Lookup }) => {
  const { number, owner, note } = props.lookup;
  return (
    <Box
      p={0.75}
      style={{
        display: 'flex',
        alignItems: 'center',
        gap: '8px',
        border: '1px solid #4a72a0',
        borderRadius: '3px',
        wordBreak: 'break-word',
      }}
    >
      <Icon name="phone" color="label" />
      <Box>
        {!!number && <Box color="label">{number}</Box>}
        <Box bold={!!owner}>{owner || note}</Box>
      </Box>
    </Box>
  );
};

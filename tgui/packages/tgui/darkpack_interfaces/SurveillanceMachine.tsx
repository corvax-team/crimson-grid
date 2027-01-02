// THIS IS A CRIMSON UI FILE
import { type ReactNode, useEffect, useRef, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, Button, Icon, Input, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

type SurveillanceCall = {
  id: number;
  caller: string | null;
  callee: string | null;
  first_time: string;
  last_time: string;
  /** Nobody has hung up yet */
  live: BooleanLike;
  /** Lines in the log */
  count: number;
  flagged: BooleanLike;
};

type SurveillanceLine = {
  id: number;
  time: string;
  /** Number of the phone the line was said into, null for cameras */
  from: string | null;
  /** How the speaker looked to others, null for cameras */
  speaker: string | null;
  text: string;
  flagged: BooleanLike;
};

type SurveillanceJob = {
  id: number;
  kind: 'erase' | 'print';
  /** Records erased or sheets printed */
  count: number;
  /** Seconds */
  duration: number;
  elapsed: number;
  /** Started by whoever is looking, so they may stop it */
  mine: BooleanLike;
};

export type SurveillanceData = {
  /** What cameras saw is shown in place of the calls */
  cameras: BooleanLike;
  /** Page of the list of calls, newest first. Empty while anything else is shown */
  calls: SurveillanceCall[];
  open_call: SurveillanceCall | null;
  /** Page of the opened call, oldest first, or of what cameras saw, newest first */
  lines: SurveillanceLine[];
  /** Calls or lines the current view has, on all pages */
  found: number;
  page: number;
  pages: number;
  /** Part of a phone number the list of calls is searched for */
  search: string;
  flagged_only: BooleanLike;
  /** Erasing or printing under way */
  job: SurveillanceJob | null;
};

type Props = {
  act: (action: string, params?: Record<string, unknown>) => void;
  data: SurveillanceData;
};

const FLAG_COLOR = '#d9534f';
const CALLER_COLOR = '#4a90e2';
const CALLEE_COLOR = '#3f9d58';

const Flag = () => <Icon name="flag" color={FLAG_COLOR} />;

const callTime = (call: SurveillanceCall) =>
  call.first_time === call.last_time
    ? call.first_time
    : `${call.first_time} - ${call.last_time}`;

const CallNumbers = (props: { call: SurveillanceCall }) => (
  <>
    <Box as="span" bold color={CALLER_COLOR}>
      {props.call.caller || 'Без номера'}
    </Box>
    <Icon name="arrow-right" mx={1} opacity={0.5} />
    <Box as="span" bold color={CALLEE_COLOR}>
      {props.call.callee || 'Без номера'}
    </Box>
  </>
);

/** A row of a list with a tick box. The rest of the row opens it, or ticks it when there is nothing to open */
const Row = (props: {
  picked: boolean;
  onPick: () => void;
  onOpen?: () => void;
  children: ReactNode;
}) => {
  const { picked, onPick, onOpen, children } = props;
  return (
    <Box
      px={0.5}
      py={onOpen ? 0.75 : 0.5}
      backgroundColor={picked ? 'rgba(74, 144, 226, 0.25)' : undefined}
      style={{
        display: 'flex',
        gap: '8px',
        cursor: 'pointer',
        borderBottom: '1px solid #8883',
      }}
      onClick={onOpen || onPick}
    >
      <div
        onClick={(event) => {
          event.stopPropagation();
          onPick();
        }}
      >
        <Icon name={picked ? 'check-square-o' : 'square-o'} />
      </div>
      {children}
    </Box>
  );
};

type SpeechGroup = {
  from: string | null;
  speaker: string | null;
  /** The number is written only where the phone changes */
  showNumber: boolean;
  lines: SurveillanceLine[];
};

/** Joins what one person said in a row into the same phone. Anybody else speaking up starts a new group */
const groupSpeech = (lines: SurveillanceLine[]) => {
  const groups: SpeechGroup[] = [];
  for (const line of lines) {
    const last = groups[groups.length - 1];
    if (last && last.from === line.from && last.speaker === line.speaker) {
      last.lines.push(line);
    } else {
      groups.push({
        from: line.from,
        speaker: line.speaker,
        showNumber: last?.from !== line.from,
        lines: [line],
      });
    }
  }
  return groups;
};

/** One person's lines: into the caller's phone on the left, into the other one on the right */
const Speech = (props: {
  group: SpeechGroup;
  fromCaller: boolean;
  picked: number[];
  onPick: (id: number) => void;
}) => {
  const { group, fromCaller, picked, onPick } = props;
  const color = fromCaller ? CALLER_COLOR : CALLEE_COLOR;
  return (
    <Box
      px={1}
      pt={group.showNumber ? 1 : 0.5}
      style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: fromCaller ? 'flex-start' : 'flex-end',
      }}
    >
      {group.showNumber && (
        <Box bold color={color} mb={0.25}>
          {group.from || 'Без номера'}
        </Box>
      )}
      <Box
        py={0.5}
        maxWidth="75%"
        backgroundColor={
          fromCaller ? 'rgba(74, 144, 226, 0.18)' : 'rgba(63, 157, 88, 0.18)'
        }
        style={{ borderRadius: '6px', wordBreak: 'break-word' }}
      >
        <Box px={1} bold opacity={0.75}>
          {group.speaker}
        </Box>
        {group.lines.map((line) => (
          <Box
            key={line.id}
            px={1}
            py={0.25}
            backgroundColor={
              picked.includes(line.id) ? 'rgba(74, 144, 226, 0.4)' : undefined
            }
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              gap: '8px',
              cursor: 'pointer',
            }}
            onClick={() => onPick(line.id)}
          >
            <span>{line.text}</span>
            <Box opacity={0.6} fontSize="0.85em" style={{ flexShrink: 0 }}>
              {!!line.flagged && <Flag />} {line.time}
            </Box>
          </Box>
        ))}
      </Box>
    </Box>
  );
};

/** Progress of erasing or printing. The bar runs by itself: the server tells only when the job starts and ends */
const JobProgress = (props: { job: SurveillanceJob; onCancel: () => void }) => {
  const { job, onCancel } = props;
  // What was left when the bar appeared. Later updates of the same job must not restart it
  const [{ done, left }] = useState({
    done: Math.min(job.elapsed / job.duration, 1),
    left: Math.max(job.duration - job.elapsed, 0),
  });
  const [running, setRunning] = useState(false);
  useEffect(() => {
    const timer = setTimeout(() => setRunning(true), 30);
    return () => clearTimeout(timer);
  }, []);
  const erasing = job.kind === 'erase';
  return (
    <Stack align="center">
      <Stack.Item>
        <Icon name={erasing ? 'trash' : 'print'} mr={1} />
        {erasing
          ? `Стирание, записей: ${job.count}`
          : `Печать, листов: ${job.count}`}
      </Stack.Item>
      <Stack.Item grow>
        <Box
          height="14px"
          backgroundColor="#8884"
          style={{ borderRadius: '3px', overflow: 'hidden' }}
        >
          <Box
            height="100%"
            backgroundColor={erasing ? FLAG_COLOR : CALLER_COLOR}
            style={{
              width: running ? '100%' : `${done * 100}%`,
              transition: `width ${left}s linear`,
            }}
          />
        </Box>
      </Stack.Item>
      {!!job.mine && (
        <Stack.Item>
          <Button icon="times" onClick={onCancel}>
            Прервать
          </Button>
        </Stack.Item>
      )}
    </Stack>
  );
};

/** The log with its search and buttons: in the machine's own window and on the FBI's computers */
export const SurveillanceLog = (props: Props) => {
  const { act, data } = props;
  const { cameras, calls, open_call, lines, found, page, pages } = data;
  const { flagged_only, job } = data;
  const [picked, setPicked] = useState<number[]>([]);
  const list = useRef<HTMLDivElement>(null);

  const rows = open_call || cameras ? lines : calls;
  const allPicked =
    !!rows.length && rows.every((row) => picked.includes(row.id));
  const searchable = !open_call && !cameras;
  const filtered = searchable && (!!data.search || !!flagged_only);
  const what = picked.length
    ? `выбранные (${picked.length})`
    : open_call
      ? 'весь разговор'
      : `${filtered ? 'найденные' : 'все'} (${found})`;

  // A conversation opens at its end and stays there while people talk
  const lastLine = lines[lines.length - 1]?.id;
  useEffect(() => {
    if (list.current) {
      list.current.scrollTop = open_call ? list.current.scrollHeight : 0;
    }
  }, [open_call?.id, open_call ? lastLine : page, cameras]);

  /** What is ticked belongs to the view, so going to another one clears it */
  const go = (action: string, params?: Record<string, unknown>) => {
    setPicked([]);
    act(action, params);
  };

  /** With nothing ticked the server takes everything the view has */
  const run = (action: string) => go(action, { ids: picked });

  const toggle = (id: number) =>
    setPicked(
      picked.includes(id)
        ? picked.filter((other) => other !== id)
        : [...picked, id],
    );

  const togglePage = () => {
    const ids = rows.map((row) => row.id);
    setPicked(
      allPicked
        ? picked.filter((id) => !ids.includes(id))
        : [...new Set([...picked, ...ids])],
    );
  };

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Stack align="center">
          <Stack.Item>
            <Button
              icon="phone"
              selected={!cameras}
              onClick={() => go('cameras', { cameras: false })}
            >
              Звонки
            </Button>
          </Stack.Item>
          <Stack.Item>
            <Button
              icon="video"
              selected={!!cameras}
              onClick={() => go('cameras', { cameras: true })}
            >
              Камеры
            </Button>
          </Stack.Item>
          {searchable && (
            <>
              <Stack.Item grow>
                <Input
                  fluid
                  expensive
                  placeholder="Номер телефона"
                  value={data.search}
                  maxLength={64}
                  onChange={(search) => go('search', { search })}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="flag"
                  selected={!!flagged_only}
                  onClick={() => go('flagged')}
                >
                  Подозрительные
                </Button>
              </Stack.Item>
            </>
          )}
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center">
          <Stack.Item>
            <div
              title="Выбрать всю страницу"
              style={{ cursor: 'pointer', paddingLeft: '6px' }}
              onClick={togglePage}
            >
              <Icon name={allPicked ? 'check-square-o' : 'square-o'} />
            </div>
          </Stack.Item>
          {open_call ? (
            <>
              <Stack.Item>
                <Button icon="arrow-left" onClick={() => go('open_call')}>
                  К списку
                </Button>
              </Stack.Item>
              <Stack.Item grow>
                <CallNumbers call={open_call} />
              </Stack.Item>
              <Stack.Item opacity={0.7}>
                {open_call.live ? 'идёт сейчас' : callTime(open_call)}
              </Stack.Item>
            </>
          ) : (
            <Stack.Item grow opacity={0.7}>
              {cameras ? 'Записи камер' : 'Разговоры'}
            </Stack.Item>
          )}
        </Stack>
      </Stack.Item>
      <Stack.Item
        grow
        basis={0}
        style={{ minHeight: 0, borderBlock: '1px solid #8884' }}
      >
        <div ref={list} style={{ height: '100%', overflowY: 'auto' }}>
          {!rows.length && (
            <Box p={2} textAlign="center" opacity={0.6}>
              {filtered ? 'Ничего не найдено.' : 'Записей нет.'}
            </Box>
          )}
          {calls.map((call) => (
            <Row
              key={call.id}
              picked={picked.includes(call.id)}
              onPick={() => toggle(call.id)}
              onOpen={() => go('open_call', { call: call.id })}
            >
              <Box style={{ flexShrink: 0, width: '7.5em' }} opacity={0.7}>
                {callTime(call)}
              </Box>
              <Box style={{ flexGrow: 1 }}>
                <CallNumbers call={call} />
              </Box>
              {!!call.live && <Box color={CALLEE_COLOR}>идёт сейчас</Box>}
              {!!call.flagged && <Flag />}
              <Box
                opacity={0.7}
                textAlign="right"
                style={{ flexShrink: 0, width: '6em' }}
              >
                Фраз: {call.count}
              </Box>
              <Icon name="chevron-right" opacity={0.5} />
            </Row>
          ))}
          {!!open_call &&
            groupSpeech(lines).map((group) => (
              <Speech
                key={group.lines[0].id}
                group={group}
                fromCaller={group.from === open_call.caller}
                picked={picked}
                onPick={toggle}
              />
            ))}
          {!open_call &&
            lines.map((line) => (
              <Row
                key={line.id}
                picked={picked.includes(line.id)}
                onPick={() => toggle(line.id)}
              >
                <Box style={{ flexShrink: 0 }} opacity={0.7}>
                  {line.time}
                </Box>
                <Box style={{ flexGrow: 1, wordBreak: 'break-word' }}>
                  {line.text}
                </Box>
                {!!line.flagged && <Flag />}
              </Row>
            ))}
        </div>
      </Stack.Item>
      <Stack.Item>
        {job ? (
          <JobProgress key={job.id} job={job} onCancel={() => act('cancel')} />
        ) : (
          <Stack align="center">
            <Stack.Item>
              <Button
                icon="chevron-left"
                disabled={page <= 1}
                onClick={() => act('page', { page: page - 1 })}
              />
            </Stack.Item>
            <Stack.Item>
              {page} из {pages}
            </Stack.Item>
            <Stack.Item grow>
              <Button
                icon="chevron-right"
                disabled={page >= pages}
                onClick={() => act('page', { page: page + 1 })}
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="print"
                disabled={!found}
                onClick={() => run('print')}
              >
                Печать: {what}
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Button.Confirm
                icon="trash"
                color="bad"
                confirmContent="Точно стереть?"
                disabled={!found}
                onClick={() => run('erase')}
              >
                Стереть {what}
              </Button.Confirm>
            </Stack.Item>
          </Stack>
        )}
      </Stack.Item>
    </Stack>
  );
};

export const SurveillanceMachine = () => {
  const { act, data } = useBackend<SurveillanceData>();
  return (
    <Window width={760} height={560}>
      <Window.Content>
        <SurveillanceLog act={act} data={data} />
      </Window.Content>
    </Window>
  );
};

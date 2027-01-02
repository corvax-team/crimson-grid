// THIS IS A CRIMSON UI FILE
import { useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Icon, Input } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import {
  AdminName,
  type EndpostPost,
  Post,
  TextBox,
} from '../Telephone/ScreenEndpostFeed';
import { useProgram } from './useProgram';

type Account = {
  id: number;
  /** EndPost name, or the phone number while there is none */
  name: string;
  admin: BooleanLike;
};

type ProgramData = {
  accounts: Account[];
  /** Id of the account in use */
  active: number | null;
  /** Name of the account in use, null when it has none */
  username: string | null;
  signing_in: BooleanLike;
  code_sent: BooleanLike;
  admin_available: BooleanLike;
  can_moderate: BooleanLike;
  pending_number: string | null;
  error: string | null;
};

type Act = (action: string, params?: Record<string, unknown>) => void;

/** One field and a button, for a phone number, a code or a name */
const Step = (props: {
  label: string;
  button: string;
  maxLength: number;
  onSubmit: (value: string) => void;
}) => {
  const { label, button, maxLength, onSubmit } = props;
  const [value, setValue] = useState('');
  return (
    <>
      <Box mb={0.5}>{label}</Box>
      <Input
        fluid
        autoFocus
        value={value}
        maxLength={maxLength}
        onChange={setValue}
        onEnter={onSubmit}
      />
      <Button
        fluid
        mt={0.5}
        color="blue"
        textAlign="center"
        disabled={!value.trim()}
        onClick={() => onSubmit(value)}
      >
        {button}
      </Button>
    </>
  );
};

/** A signed-in account. A click switches to it, the cross shown under the mouse signs it out */
const AccountRow = (props: {
  account: Account;
  active: boolean;
  onPick: () => void;
  onSignOut: () => void;
}) => {
  const { account, active, onPick, onSignOut } = props;
  const [hovered, setHovered] = useState(false);
  return (
    <Box
      px={0.75}
      py={0.5}
      backgroundColor={active ? '#cfe0f5' : hovered ? '#dfe9f6' : undefined}
      style={{
        display: 'flex',
        alignItems: 'center',
        cursor: 'pointer',
        borderRadius: '3px',
      }}
      onMouseEnter={() => setHovered(true)}
      onMouseLeave={() => setHovered(false)}
      onClick={onPick}
    >
      <Icon name="user" mr={0.75} color={active ? '#4a90e2' : '#8a9bb0'} />
      <Box
        bold={active}
        style={{ flexGrow: 1, minWidth: 0, wordBreak: 'break-word' }}
      >
        {account.admin ? <AdminName name={account.name} /> : account.name}
      </Box>
      <div
        title="Выйти из аккаунта"
        style={{
          visibility: hovered ? 'visible' : 'hidden',
          padding: '0 4px',
          color: '#8a4040',
        }}
        onClick={(event) => {
          event.stopPropagation();
          onSignOut();
        }}
      >
        <Icon name="times" />
      </div>
    </Box>
  );
};

const AccountPanel = (props: {
  act: Act;
  data: ProgramData;
  onSignOut: (account: Account) => void;
}) => {
  const { act, data, onSignOut } = props;
  const { accounts, active, username, signing_in, code_sent, error } = data;
  return (
    <>
      <Box style={{ flex: '0 1 auto', overflowY: 'auto' }}>
        {accounts.map((account) => (
          <AccountRow
            key={account.id}
            account={account}
            active={account.id === active}
            onPick={() => act('switch_account', { account: account.id })}
            onSignOut={() => onSignOut(account)}
          />
        ))}
      </Box>
      <Box mt={1} style={{ flexGrow: 1 }}>
        {signing_in ? (
          <>
            {code_sent ? (
              <Step
                key="code"
                label={`Код отправлен на ${data.pending_number}.`}
                button="Войти"
                maxLength={4}
                onSubmit={(code) => act('login_code', { code })}
              />
            ) : (
              <Step
                key="login"
                label="Войдите по номеру телефона. Мы пришлём на него код."
                button="Получить код"
                maxLength={20}
                onSubmit={(number) => act('login_number', { number })}
              />
            )}
            {(!!code_sent || !!accounts.length) && (
              <Button
                fluid
                mt={0.5}
                textAlign="center"
                onClick={() => act('login_cancel')}
              >
                {code_sent ? 'Другой номер' : 'Отмена'}
              </Button>
            )}
          </>
        ) : (
          !username && (
            <Step
              key="register"
              label="К этому номеру не привязан аккаунт. Придумайте имя."
              button="Зарегистрироваться"
              maxLength={14}
              onSubmit={(name) => act('register', { username: name })}
            />
          )
        )}
        {!!error && (
          <Box mt={0.5} color="#c62828">
            {error}
          </Box>
        )}
      </Box>
      {!!data.admin_available && (
        <Button
          fluid
          mt={1}
          icon="shield-halved"
          onClick={() => act('admin_login')}
        >
          Админский доступ
        </Button>
      )}
      {!signing_in && (
        <Button
          fluid
          mt={0.5}
          icon="right-to-bracket"
          onClick={() => act('login_start')}
        >
          Войти в аккаунт
        </Button>
      )}
    </>
  );
};

/** Asks before signing an account out */
const SignOutDialog = (props: {
  account: Account;
  onConfirm: () => void;
  onCancel: () => void;
}) => {
  const { account, onConfirm, onCancel } = props;
  return (
    <Box
      position="absolute"
      backgroundColor="rgba(0, 0, 0, 0.35)"
      style={{
        inset: 0,
        zIndex: 5,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
      }}
    >
      <Box
        p={1.5}
        width="260px"
        backgroundColor="#fff"
        style={{ border: '1px solid #4a90e2', borderRadius: '4px' }}
      >
        <Box mb={1.5} style={{ wordBreak: 'break-word' }}>
          Выйти из аккаунта <b>{account.name}</b>?
        </Box>
        <Box style={{ display: 'flex', gap: '6px', justifyContent: 'end' }}>
          <Button color="bad" onClick={onConfirm}>
            Выйти
          </Button>
          <Button onClick={onCancel}>Отмена</Button>
        </Box>
      </Box>
    </Box>
  );
};

export const PcEndpost = (props: { programId: string }) => {
  const program = useProgram(props.programId, undefined);
  const act: Act = program.act;
  const data = program.data as ProgramData;
  const { username } = data;
  const feed = useBackend<{ endpost_feed?: EndpostPost[] }>().data.endpost_feed;
  const [body, setBody] = useState('');
  const [leaving, setLeaving] = useState<Account | null>(null);
  const [smileyBox, setSmileyBox] = useState<string | null>(null);

  // The feed is sent when it changes, so a window that has just opened asks for it
  useEffect(() => {
    act('endpost_open');
  }, []);

  return (
    <Box
      height="100%"
      position="relative"
      backgroundColor="#fff"
      textColor="#000"
      style={{ display: 'flex', fontSize: '12px' }}
    >
      {!!leaving && (
        <SignOutDialog
          account={leaving}
          onCancel={() => setLeaving(null)}
          onConfirm={() => {
            act('sign_out', { account: leaving.id });
            setLeaving(null);
          }}
        />
      )}
      <Box
        p={1}
        width="190px"
        backgroundColor="#eef3fa"
        style={{
          flexShrink: 0,
          display: 'flex',
          flexDirection: 'column',
          borderRight: '1px solid #c8d4e6',
        }}
      >
        <Box bold fontSize="16px" color="#4a90e2" mb={1}>
          <Icon name="bullhorn" mr={0.5} />
          EndPost
        </Box>
        <AccountPanel act={act} data={data} onSignOut={setLeaving} />
      </Box>
      <Box
        style={{
          display: 'flex',
          flexDirection: 'column',
          flexGrow: 1,
          minWidth: 0,
        }}
      >
        {!!username && (
          <Box
            p={1}
            backgroundColor="#f5f5f5"
            style={{ borderBottom: '1px solid #ddd' }}
          >
            <TextBox
              value={body}
              setValue={setBody}
              smileyBox={smileyBox}
              setSmileyBox={setSmileyBox}
              placeholder="Что у вас нового?"
            >
              <Button
                color="blue"
                disabled={!body.trim()}
                onClick={() => {
                  act('submit_post', { body });
                  setBody('');
                }}
              >
                Опубликовать
              </Button>
            </TextBox>
          </Box>
        )}
        <Box style={{ flex: '1 1 0', overflowY: 'auto' }}>
          {feed?.length ? (
            [...feed]
              .reverse()
              .map((post) => (
                <Post
                  key={post.id}
                  post={post}
                  act={act}
                  username={username}
                  canModerate={!!data.can_moderate}
                  smileyBox={smileyBox}
                  setSmileyBox={setSmileyBox}
                />
              ))
          ) : (
            <Box p={2} textAlign="center" color="#999">
              {feed ? 'Постов пока нет.' : 'Загрузка...'}
            </Box>
          )}
        </Box>
      </Box>
    </Box>
  );
};

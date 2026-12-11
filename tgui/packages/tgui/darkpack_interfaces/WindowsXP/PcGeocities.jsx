import { useMemo, useState } from 'react';
import {
  Box,
  Button,
  Input,
  Section,
  Stack,
  Tabs,
  TextArea,
} from 'tgui-core/components';
import { homepageDocument } from './homepageDocument';
import { useProgram } from './useProgram';

const readInput = (a, b) => {
  if (typeof a === 'string' || typeof a === 'number') return String(a);
  if (typeof b === 'string' || typeof b === 'number') return String(b);
  if (a && typeof a === 'object' && a.target != null)
    return String(a.target.value ?? '');
  return '';
};


const STARTER = `<center>
<h1><font color="yellow">~* Welcome to my Homepage *~</font></h1>
<marquee>Thanks for visiting!! Sign my guestbook!!</marquee>
<hr>
<p><font color="lime">This page is under construction.</font></p>
<table border="1" cellpadding="6"><tr><td>About me</td><td>Hobbies</td></tr></table>
</center>`;

// CORVAX EDIT CHANGE START - SECURITY_FIXES: isolate user pages from the game UI.
const HtmlFrame = ({ html, bg, allowedHosts }) => {
  const source = useMemo(
    () => homepageDocument(html, bg, allowedHosts),
    [html, bg, allowedHosts],
  );
  return (
    <iframe
      title="Домашняя страница"
      sandbox=""
      referrerPolicy="no-referrer"
      srcDoc={source}
      style={{ width: '100%', height: '400px', border: 0 }}
    />
  );
};
// CORVAX EDIT CHANGE END

const Viewer = ({ page, allowedHosts }) => {
  if (!page) {
    return <Box p={2}>Pick a homepage from the list to visit it.</Box>;
  }
  return (
    <Box>
      <Box bold fontSize="14px" mb={0.5}>
        {page.title}
      </Box>
      <Box mb={1} style={{ fontSize: '11px' }}>
        by {page.char_name} · {page.visits} visits · updated {page.updated}
      </Box>
      <HtmlFrame html={page.html} bg={page.bg} allowedHosts={allowedHosts} />
    </Box>
  );
};

const Editor = ({ data, act }) => {
  const mine = data.mine;
  const [title, setTitle] = useState(mine?.title || 'My Homepage');
  const [bg, setBg] = useState(mine?.bg || '#000080');
  const [html, setHtml] = useState(mine?.html || STARTER);
  const [preview, setPreview] = useState(false);
  const cooldown = data.cooldown_left || 0;

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Box style={{ display: 'flex', gap: '6px', alignItems: 'center' }}>
          <Box>Title</Box>
          <Input
            width="260px"
            maxLength={data.max_title}
            value={title}
            onChange={(a, b) => setTitle(readInput(a, b))}
          />
          <Box>Background</Box>
          <input
            type="color"
            value={bg}
            onChange={(e) => setBg(e.target.value)}
            style={{ width: 32, height: 24, padding: 0, border: 'none' }}
          />
        </Box>
      </Stack.Item>
      <Stack.Item grow>
        {preview ? (
          <Section fill scrollable>
            <Viewer
              allowedHosts={data.allowed_hosts}
              page={{
                title,
                bg,
                html,
                char_name: data.my_name,
                visits: mine?.visits || 0,
                updated: 'preview',
              }}
            />
          </Section>
        ) : (
          <TextArea
            fluid
            height="100%"
            value={html}
            maxLength={data.max_html}
            onChange={(a, b) => setHtml(readInput(a, b))}
          />
        )}
      </Stack.Item>
      <Stack.Item>
        <Button
          icon={preview ? 'code' : 'eye'}
          onClick={() => setPreview(!preview)}
        >
          {preview ? 'Edit' : 'Preview'}
        </Button>
        <Button
          icon="upload"
          color="good"
          disabled={cooldown > 0}
          onClick={() => act('publish', { title, bg, html })}
        >
          {cooldown > 0 ? `Wait ${cooldown}s` : 'Publish'}
        </Button>
        <Button
          icon="file"
          onClick={() => setHtml(STARTER)}
          tooltip="Replace the editor contents with the starter template"
        >
          Template
        </Button>
        <Button
          icon="trash"
          color="bad"
          disabled={!mine}
          onClick={() => act('delete')}
        >
          Delete page
        </Button>
        <Box inline ml={1} style={{ fontSize: '10px' }}>
          {html.length}/{data.max_html} · one page per character ({data.my_name}
          )
        </Box>
        {!!data.message && (
          <Box inline ml={1} color="average" bold>
            {data.message}
          </Box>
        )}
      </Stack.Item>
    </Stack>
  );
};

export const PcGeocities = (props, context) => {
  const { act, data } = useProgram(props.programId, context);
  const sites = Array.isArray(data.sites) ? data.sites : [];
  const [tab, setTab] = useState('browse');
  const current = data.page ? data.page.key : null;

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Tabs>
          <Tabs.Tab
            selected={tab === 'browse'}
            onClick={() => setTab('browse')}
          >
            Browse
          </Tabs.Tab>
          <Tabs.Tab selected={tab === 'mine'} onClick={() => setTab('mine')}>
            My Homepage
          </Tabs.Tab>
        </Tabs>
      </Stack.Item>
      <Stack.Item grow>
        {tab === 'browse' ? (
          <Stack fill>
            <Stack.Item basis="230px" shrink={0}>
              <Section fill scrollable title="Who's online">
                {sites.length === 0 && (
                  <Box>No homepages from anyone present.</Box>
                )}
                {sites.map((s) => (
                  <Button
                    key={s.key}
                    fluid
                    mb={0.5}
                    selected={current === s.key}
                    onClick={() => act('view', { key: s.key })}
                  >
                    <Box bold>{s.title}</Box>
                    <Box style={{ fontSize: '10px' }}>
                      {s.owner} · {s.visits} visits
                    </Box>
                  </Button>
                ))}
                {!!data.message && (
                  <Box mt={1} color="average" bold>
                    {data.message}
                  </Box>
                )}
              </Section>
            </Stack.Item>
            <Stack.Item grow>
              <Section fill scrollable>
                <Viewer page={data.page} allowedHosts={data.allowed_hosts} />
              </Section>
            </Stack.Item>
          </Stack>
        ) : (
          <Editor data={data} act={act} key={data.mine ? data.my_key : 'new'} />
        )}
      </Stack.Item>
    </Stack>
  );
};

// THIS IS A CRIMSON UI FILE
import { resolveAsset } from 'tgui/assets';
import { Box } from 'tgui-core/components';

/** Pictures from /datum/asset/simple/endpost_smileys. Each one is written in a post as :name: */
const SMILEYS = [
  'smile',
  'biggrin',
  'yes',
  'hi',
  'mocking',
  'crazy',
  'shok',
  'mad',
  'dash2',
  'help',
  'drinks',
  'music',
  'telephone',
  'big_boss',
  'vinsent',
  'hang1',
  'russian_roulette',
  'vampire',
  'girl_werewolf',
  'wizard',
  'hunter',
];

/** Short codes people type out of habit */
const SHORT_CODES: Record<string, string> = {
  ':)': 'smile',
  ':D': 'biggrin',
};

const SMILEY_CODE = new RegExp(`:(${SMILEYS.join('|')}):|:\\)|:D(?!\\w)`, 'g');

/** Smileys drawn in one post or comment; codes past this stay text */
const MAX_SMILEYS = 10;

export type SmileyPart = { smiley: string; code: string };

/** Splits a post into plain text and smileys, in the order they are written */
export function splitSmileys(text: string): (string | SmileyPart)[] {
  const parts: (string | SmileyPart)[] = [];
  let plainFrom = 0;
  let drawn = 0;
  for (const match of text.matchAll(SMILEY_CODE)) {
    if (drawn === MAX_SMILEYS) {
      break;
    }
    drawn++;
    const code = match[0];
    if (match.index > plainFrom) {
      parts.push(text.slice(plainFrom, match.index));
    }
    parts.push({ smiley: match[1] ?? SHORT_CODES[code], code });
    plainFrom = match.index + code.length;
  }
  if (plainFrom < text.length) {
    parts.push(text.slice(plainFrom));
  }
  return parts;
}

/** The pictures differ in size, so each is fitted into the same box */
export const Smiley = (props: { name: string; code: string }) => (
  <img
    src={resolveAsset(`endpost_smiley_${props.name}.gif`)}
    alt={props.code}
    title={props.code}
    style={{
      width: '28px',
      height: '24px',
      objectFit: 'contain',
      verticalAlign: 'middle',
    }}
  />
);

export const SmileyPicker = (props: { onPick: (code: string) => void }) => (
  <Box style={{ border: '1px solid #ccc', borderRadius: '4px' }} mt={0.5}>
    <Box style={{ display: 'flex', flexWrap: 'wrap' }}>
      {SMILEYS.map((name) => (
        <Box
          key={name}
          p={0.5}
          style={{ cursor: 'pointer', lineHeight: 0 }}
          onClick={() => props.onPick(`:${name}:`)}
        >
          <Smiley name={name} code={`:${name}:`} />
        </Box>
      ))}
    </Box>
  </Box>
);

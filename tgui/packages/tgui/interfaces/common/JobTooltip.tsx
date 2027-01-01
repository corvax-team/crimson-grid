/// CORVAX FILE
import { Box } from 'tgui-core/components';

type JobTooltipProps = {
  description: string;
  /** Restriction key => text. */
  restrictions?: Record<string, string>;
  /** Keys of the restrictions that keep the character out of the job. */
  violations?: string[];
  prioritized?: boolean;
  unavailableReason?: string | null;
};

/// Shared job tooltip for the character setup and latejoin menus.
export function JobTooltip(props: JobTooltipProps) {
  const {
    description,
    restrictions,
    violations,
    prioritized,
    unavailableReason,
  } = props;
  const restrictionLines = Object.entries(restrictions ?? {});

  return (
    <Box>
      {!!prioritized && (
        <Box bold mb={0.5}>
          На эту роль срочно нужны люди!
        </Box>
      )}
      <Box mb={restrictionLines.length > 0 ? 0.5 : 0}>{description}</Box>
      {restrictionLines.length > 0 && (
        <Box>
          <Box bold>Ограничения:</Box>
          {restrictionLines.map(([key, restriction]) => {
            const violated = violations?.includes(key);
            return (
              <Box
                key={key}
                bold={violated}
                textColor={violated ? 'bad' : undefined}
              >
                • {restriction}
              </Box>
            );
          })}
        </Box>
      )}
      {!!unavailableReason && (
        <Box mt={0.5} italic>
          {unavailableReason}
        </Box>
      )}
    </Box>
  );
}

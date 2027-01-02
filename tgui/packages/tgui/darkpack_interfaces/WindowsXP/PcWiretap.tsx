// THIS IS A CRIMSON UI FILE
import { Box } from 'tgui-core/components';

import { type SurveillanceData, SurveillanceLog } from '../SurveillanceMachine';
import { useProgram } from './useProgram';

export const PcWiretap = (props: { programId: string }) => {
  const { act, data } = useProgram(props.programId, undefined);
  if (!data.lines) {
    return (
      <Box p={2} textAlign="center" color="#666">
        Нет связи с аппаратом прослушки.
      </Box>
    );
  }
  return (
    <Box p={1} height="100%" textColor="#000" style={{ fontSize: '12px' }}>
      <SurveillanceLog act={act} data={data as SurveillanceData} />
    </Box>
  );
};

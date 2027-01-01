import { useState } from 'react';
import { Tabs } from 'tgui-core/components';

type ChoiceGroupTabsProps = {
  groups: Record<string, string>;
  selectedGroup?: string;
  onSelect: (group?: string) => void;
};

/** Tabs of a choice grid. Choices without a group go to the first tab. */
export function ChoiceGroupTabs(props: ChoiceGroupTabsProps) {
  const { groups, selectedGroup, onSelect } = props;

  return (
    <Tabs fluid textAlign="center">
      {[undefined, ...new Set(Object.values(groups))].map((group) => (
        <Tabs.Tab
          key={group ?? ''}
          selected={group === selectedGroup}
          onClick={() => onSelect(group)}
        >
          {group ?? 'Основные'}
        </Tabs.Tab>
      ))}
    </Tabs>
  );
}

/**
 * Splits choices by group and opens on the group of the current value.
 * A search ignores the groups, so it finds a choice from any tab.
 */
export function useChoiceGroups(
  groups: Record<string, string> | undefined,
  currentValue: string,
  searchText: string,
) {
  const [selectedGroup, setSelectedGroup] = useState(groups?.[currentValue]);

  return {
    tabs: groups && !searchText && (
      <ChoiceGroupTabs
        groups={groups}
        selectedGroup={selectedGroup}
        onSelect={setSelectedGroup}
      />
    ),
    isInOpenGroup: (choice: string) =>
      !groups || !!searchText || groups[choice] === selectedGroup,
  };
}

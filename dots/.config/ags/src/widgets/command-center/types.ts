/**
 * Lunar Command Center - Type Definitions
 */

export type PageId = 
  | "wallpaper"
  | "settings"
  | "clipboard"
  | "config"
  | "apps";

export interface Page {
  id: PageId;
  label: string;
  icon: string;
  component: () => JSX.Element;
}

export interface NavigationPillProps {
  pages: Page[];
  activePage: PageId;
  onPageChange: (pageId: PageId) => void;
}

export interface SearchPillProps {
  visible: boolean;
  onSearch: (query: string) => void;
  placeholder?: string;
}
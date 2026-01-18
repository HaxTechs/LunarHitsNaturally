import { Accessor } from "ags";
import { Gtk } from "ags/gtk4";  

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
  searchable?: boolean; 
}

export interface SearchCoordinator {
  searchText: Accessor<string>;
  setSearchText: (text: string) => void;
  clearSearch: () => void;
  searchEntry?: Gtk.Entry;
}

export interface NavigationPillProps {
  pages: Page[];
  activePage: any; 
  onPageChange: (pageId: PageId) => void;
}

export interface SearchPillProps {
  visible: boolean;
  onSearch: (query: string) => void;
  placeholder?: string;
  coordinator?: any; 
}
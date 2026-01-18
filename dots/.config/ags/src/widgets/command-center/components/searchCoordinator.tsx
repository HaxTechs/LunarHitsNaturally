import { createState } from "ags";
import { Gtk } from "ags/gtk4";

export interface SearchCoordinator {
  searchText: ReturnType<typeof createState<string>>[0];
  setSearchText: (text: string) => void;
  clearSearch: () => void;
  searchEntry?: Gtk.Entry;
}

// Create singleton coordinator
let coordinatorInstance: SearchCoordinator | null = null;

export function getSearchCoordinator(): SearchCoordinator {
  if (!coordinatorInstance) {
    const [searchText, setSearchTextState] = createState("");
    
    coordinatorInstance = {
      searchText,
      searchEntry: undefined,
      
      setSearchText(text: string) {
        setSearchTextState(text);
      },
      
      clearSearch() {
        setSearchTextState("");
        if (coordinatorInstance?.searchEntry) {
          coordinatorInstance.searchEntry.set_text("");
        }
      }
    };
  }
  
  return coordinatorInstance;
}

export function resetSearchCoordinator() {
  if (coordinatorInstance) {
    coordinatorInstance.clearSearch();
  }
}
import { Gtk } from "ags/gtk4";
import { Page, PageId } from "../types";

interface ContentViewProps {
  pages: Page[];
  activePage: PageId;
}

/**
 * ContentView - Main content area with smooth page transitions
 */
export function ContentView({ pages, activePage }: ContentViewProps) {
  const currentPage = pages.find(p => p.id === activePage);
  
  if (!currentPage) {
    return (
      <box 
        cssClasses={["content-view", "empty"]}
        vexpand
        hexpand
        halign={Gtk.Align.CENTER}
        valign={Gtk.Align.CENTER}
      >
        <label label="No page selected" />
      </box>
    );
  }
  
  return (
    <box 
      cssClasses={["content-view", `page-${activePage}`]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
      hexpand
    >
      {/* Render active page */}
      {currentPage.component()}
    </box>
  );
}
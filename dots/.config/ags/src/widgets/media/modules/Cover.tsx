import { Gtk } from "ags/gtk4";
import type { Accessor } from "ags";

export function Cover({ coverPath }: { coverPath: string | Accessor<string> }) {
  return (
    <image
      cssClasses={["cover"]}
      overflow={Gtk.Overflow.HIDDEN}
      file={coverPath}
    />
  );
}

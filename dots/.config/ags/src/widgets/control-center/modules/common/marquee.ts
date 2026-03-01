import { Accessor, createComputed, createEffect, createState, onCleanup } from "ags";
import { interval, Timer } from "ags/time";

interface MarqueeOptions {
  width?: number;
  speedMs?: number;
  gap?: string;
}

export function createMarqueeText(
  source: Accessor<string>,
  options: MarqueeOptions = {},
) {
  const width = options.width ?? 18;
  const speedMs = options.speedMs ?? 220;
  const gap = options.gap ?? "   ";
  const [offset, setOffset] = createState(0);
  let timer: Timer | null = null;

  const stop = () => {
    if (timer) {
      timer.cancel();
      timer = null;
    }
    setOffset(0);
  };

  createEffect(() => {
    const current = source();
    stop();

    if (current.length <= width) {
      return;
    }

    const cycleLength = current.length + gap.length;
    timer = interval(speedMs, () => {
      setOffset((v) => (v + 1) % cycleLength);
    });
  });

  onCleanup(stop);

  return createComputed(() => {
    const text = source();
    if (text.length <= width) return text;

    const chunk = `${text}${gap}`;
    const loop = `${chunk}${chunk}`;
    const start = offset() % chunk.length;
    return loop.slice(start, start + width);
  });
}

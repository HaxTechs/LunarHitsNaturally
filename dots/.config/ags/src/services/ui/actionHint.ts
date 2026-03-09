import { createState } from "ags";

const [actionHoverHint, setActionHoverHintState] = createState<string | null>(
  null,
);

export { actionHoverHint };

export function setActionHoverHint(hint: string | null): void {
  setActionHoverHintState(hint);
}

export function clearActionHoverHint(expectedHint?: string): void {
  if (!expectedHint || actionHoverHint() === expectedHint) {
    setActionHoverHintState(null);
  }
}

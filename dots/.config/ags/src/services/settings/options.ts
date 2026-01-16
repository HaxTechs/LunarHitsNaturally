import GObject from "gi://GObject";
import { Accessor, createExternal } from "ags";

export interface OptionConfig {
  useCache?: boolean;
}

export class Option<T> extends GObject.Object {
  static {
    GObject.registerClass(
      {
        GTypeName: "Option",
        Properties: {
          value: GObject.ParamSpec.jsobject(
            "value",
            "Value",
            "The current value of this option",
            GObject.ParamFlags.READWRITE,
          ),
        },
        Signals: {
          changed: {},
        },
      },
      this,
    );
  }

  private _value: T;
  private _config: OptionConfig;
  private _external: Accessor<T>;

  constructor(initialValue: T, config: OptionConfig = {}) {
    super();
    this._value = initialValue;
    this._config = { useCache: true, ...config };

    // Create reactive accessor
    this._external = createExternal(initialValue, (set) => {
      const handler = () => set(this._value);
      const id = this.connect("changed", handler);
      return () => this.disconnect(id);
    });
  }

  get value(): T {
    return this._value;
  }

  set value(newValue: T) {
    if (this._value !== newValue) {
      this._value = newValue;
      this.notify("value");
      this.emit("changed");
    }
  }

  get config(): OptionConfig {
    return this._config;
  }

  // Get the reactive accessor directly
  get accessor(): Accessor<T> {
    return this._external;
  }

  // Peek current value without creating reactivity
  peek(): T {
    return this._value;
  }

  // Subscribe to changes
  subscribe(callback: (value: T) => void): () => void {
    const handler = () => callback(this._value);
    const id = this.connect("changed", handler);
    callback(this._value); // Call immediately with current value
    return () => this.disconnect(id);
  }

  // Transform and return reactive accessor
  as<R>(transform: (value: T) => R): Accessor<R> {
    return this._external((v) => transform(v));
  }
}
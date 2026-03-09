import { Gtk } from "ags/gtk4";
import { With } from "ags";
import {
  SettingItemProps,
  SettingToggleProps,
  SettingSelectProps,
  SettingDropdownProps,
  SettingSliderProps,
  SettingNumberProps,
  SettingInputProps,
  SettingSectionProps,
  InfoCardProps,
} from "./types";

export function SettingItem({ label, description, children }: SettingItemProps) {
  return (
    <box
      cssClasses={["setting-item"]}
      orientation={Gtk.Orientation.HORIZONTAL}
      spacing={16}
    >
      {/* Left side - Label and description */}
      <box
        cssClasses={["setting-item-info"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={4}
        hexpand
      >
        <label cssClasses={["setting-item-label"]} label={label} xalign={0} />
        {description && (
          <label
            cssClasses={["setting-item-description"]}
            label={description}
            wrap
            xalign={0}
          />
        )}
      </box>

      <box cssClasses={["setting-item-control"]} valign={Gtk.Align.CENTER}>
        {children}
      </box>
    </box>
  );
}

export function SettingToggle({
  label,
  description,
  value,
  onChange,
}: SettingToggleProps) {
  return (
    <SettingItem label={label} description={description}>
      <With value={value}>
        {(isEnabled) => (
          <switch
            cssClasses={["setting-toggle-switch"]}
            active={isEnabled as boolean}
            onNotifyActive={({ active }) => {
              const newValue = Boolean(active);
              if (newValue !== isEnabled) {
                onChange(newValue);
              }
            }}
          />
        )}
      </With>
    </SettingItem>
  );
}

export function SettingSelect<T extends string | number>({
  label,
  description,
  value,
  options,
  onChange,
}: SettingSelectProps<T>) {
  return (
    <SettingItem label={label} description={description}>
      <With value={value}>
        {(currentValue) => (
          <box cssClasses={["setting-select-container"]} spacing={6}>
            {options.map((option) => {
              const isSelected = currentValue === option.value;
              return (
                <button
                  cssClasses={[
                    "setting-select-button",
                    isSelected ? "selected" : "",
                  ]}
                  onClicked={() => {
                    if (!isSelected) {
                      onChange(option.value);
                    }
                  }}
                  tooltipText={option.description}
                >
                  <label label={option.label} />
                </button>
              );
            })}
          </box>
        )}
      </With>
    </SettingItem>
  );
}

export function SettingDropdown<T extends string | number>({
  label,
  description,
  value,
  options,
  onChange,
}: SettingDropdownProps<T>) {
  return (
    <SettingItem label={label} description={description}>
      <Gtk.DropDown
        model={Gtk.StringList.new(options.map((option) => option.label))}
        selected={value.as((currentValue: T) => {
          const selectedIndex = options.findIndex(
            (option) => option.value === currentValue,
          );
          return selectedIndex >= 0 ? selectedIndex : 0;
        })}
        onNotifySelected={({ selected }) => {
          const selectedOption = options[selected];
          if (!selectedOption) return;

          const currentValue = value();
          if (currentValue !== selectedOption.value) {
            onChange(selectedOption.value);
          }
        }}
        cssClasses={["setting-dropdown"]}
      />
    </SettingItem>
  );
}

export function SettingSlider({
  label,
  description,
  value,
  min,
  max,
  step = 1,
  onChange,
  showValue = true,
  suffix = "",
}: SettingSliderProps) {
  return (
    <SettingItem label={label} description={description}>
      <With value={value}>
        {(currentValue) => (
          <box
            cssClasses={["setting-slider-container"]}
            orientation={Gtk.Orientation.HORIZONTAL}
            spacing={12}
          >
            {/* Slider */}
            <Gtk.Scale
              cssClasses={["setting-slider"]}
              adjustment={new Gtk.Adjustment({
                lower: min,
                upper: max,
                step_increment: step,
                value: currentValue as number,
              })}
              drawValue={false}
              orientation={Gtk.Orientation.HORIZONTAL}
              widthRequest={200}
              onValueChanged={(scale) => {
                const numericValue = scale.adjustment.value;
                if (Number.isNaN(numericValue)) return;

                const snappedValue = Math.round(numericValue / step) * step;
                if (Math.abs(snappedValue - Number(currentValue)) >= step / 2) {
                  onChange(snappedValue);
                }
              }}
            />

            {/* Value display */}
            {showValue && (
              <label
                cssClasses={["setting-slider-value"]}
                label={`${currentValue}${suffix}`}
                // widthRequest={60}
              />
            )}
          </box>
        )}
      </With>
    </SettingItem>
  );
}

export function SettingNumber({
  label,
  description,
  value,
  min,
  max,
  step = 1,
  onChange,
  suffix = "",
}: SettingNumberProps) {
  const digits = Number.isInteger(step) ? 0 : String(step).split(".")[1]?.length || 0;

  return (
    <SettingItem label={label} description={description}>
      <With value={value}>
        {(currentValue) => (
          <box
            cssClasses={["setting-number-container"]}
            orientation={Gtk.Orientation.HORIZONTAL}
            spacing={8}
          >
            <Gtk.SpinButton
              cssClasses={["setting-number"]}
              adjustment={new Gtk.Adjustment({
                lower: min,
                upper: max,
                step_increment: step,
                page_increment: step * 4,
                value: Number(currentValue),
              })}
              digits={digits}
              numeric={true}
              wrap={false}
              onValueChanged={(spin) => {
                const rawValue = spin.get_value();
                if (Number.isNaN(rawValue)) return;

                const snappedValue = Math.round(rawValue / step) * step;
                if (!Object.is(snappedValue, Number(currentValue))) {
                  onChange(snappedValue);
                }
              }}
            />

            {suffix !== "" && (
              <label cssClasses={["setting-number-suffix"]} label={suffix} />
            )}
          </box>
        )}
      </With>
    </SettingItem>
  );
}


export function SettingInput({
  label,
  description,
  value,
  onChange,
  placeholder = "",
}: SettingInputProps) {
  return (
    <SettingItem label={label} description={description}>
      <With value={value}>
        {(currentValue) => (
          <entry
            cssClasses={["setting-input"]}
            text={currentValue as string}
            placeholderText={placeholder}
            onNotifyText={({ text }) => {
              const newValue = String(text ?? "");
              if (newValue !== currentValue) {
                onChange(newValue);
              }
            }}
          />
        )}
      </With>
    </SettingItem>
  );
}

export function SettingSection({
  title,
  description,
  children,
}: SettingSectionProps) {
  return (
    <box
      cssClasses={["setting-section"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={12}
    >
      {/* Section header */}
      <box
        cssClasses={["setting-section-header"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={4}
      >
        <label cssClasses={["setting-section-title"]} label={title} xalign={0} />
        {description && (
          <label
            cssClasses={["setting-section-description"]}
            label={description}
            wrap
            xalign={0}
          />
        )}
      </box>

      <box
        cssClasses={["setting-section-content"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={8}
      >
        {children}
      </box>
    </box>
  );
}

/**
 * SettingDivider - Visual separator between sections
 */
export function SettingDivider() {
  return <box cssClasses={["setting-divider"]} />;
}

export function InfoCard({ icon, title, items }: InfoCardProps) {
  return (
    <box cssClasses={["info-card"]} orientation={Gtk.Orientation.VERTICAL} spacing={12}>
      {/* Card header */}
      <box cssClasses={["info-card-header"]} spacing={12}>
        {icon && (
          <label cssClasses={["info-card-icon"]} label={icon} />
        )}
        <label cssClasses={["info-card-title"]} label={title} />
      </box>

      {/* Card content */}
      <box
        cssClasses={["info-card-content"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={8}
      >
        {items.map((item) => (
          <box cssClasses={["info-card-item"]} spacing={12}>
            <label
              cssClasses={["info-card-item-label"]}
              label={item.label}
              xalign={0}
              hexpand
            />
            <label
              cssClasses={["info-card-item-value"]}
              label={item.value}
              xalign={1}
            />
          </box>
        ))}
      </box>
    </box>
  );
}

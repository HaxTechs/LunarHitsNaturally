import { Gtk } from "ags/gtk4";
import { With } from "ags";
import {
  SettingItemProps,
  SettingToggleProps,
  SettingSelectProps,
  SettingSliderProps,
  SettingInputProps,
  SettingSectionProps,
  InfoCardProps,
} from "./types";

/**
 * SettingItem - Container for a single setting with label and description
 */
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

      {/* Right side - Control */}
      <box cssClasses={["setting-item-control"]} valign={Gtk.Align.CENTER}>
        {children}
      </box>
    </box>
  );
}

/**
 * SettingToggle - Toggle switch for boolean settings
 */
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
            // active={isEnabled}
            onNotify={(self) => {
              const newValue = self.get_active();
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

/**
 * SettingSelect - Button group selector for multiple options
 */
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

/**
 * SettingSlider - Slider for numeric range settings
 */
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
            {/* <scale
              cssClasses={["setting-slider"]}
              min={min}
              max={max}
              value={currentValue}
              step={step}
              drawValue={false}
              orientation={Gtk.Orientation.HORIZONTAL}
              widthRequest={200}
              onChangeValue={(self) => {
                const newValue = self.get_value();
                if (Math.abs(newValue - currentValue) >= step / 2) {
                  onChange(Math.round(newValue / step) * step);
                }
              }}
            /> */}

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

/**
 * SettingInput - Text input for string settings
 */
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
            // text={currentValue}
            placeholderText={placeholder}
            // widthRequest={10}
            $={(self) => {
              const newValue = self.get_text();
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

/**
 * SettingSection - Group related settings together
 */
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

      {/* Section content */}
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

/**
 * InfoCard - Display information in a card (for About page)
 */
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
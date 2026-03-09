export type SettingsCategoryId =
  | "bar"           
  | "connectivity"  
  | "appearance"    
  | "display"       
  | "performance"   
  | "input"         
  | "notifications" 
  | "advanced"      
  | "about";        

export interface SettingsCategory {
  id: SettingsCategoryId;
  label: string;
  icon: string;
  description: string;
  component: () => JSX.Element;
}

export interface SettingsNavPillProps {
  categories: SettingsCategory[];
  activeCategory: any; // Accessor<SettingsCategoryId>
  onCategoryChange: (categoryId: SettingsCategoryId) => void;
}

// Reusable Component Props
export interface SettingItemProps {
  label: string;
  description?: string;
  children: JSX.Element;
}

export interface SettingToggleProps {
  label: string;
  description?: string;
  value: any; // Accessor<boolean>
  onChange: (value: boolean) => void;
}

export interface SettingSelectProps<T> {
  label: string;
  description?: string;
  value: any; // Accessor<T>
  options: Array<{ label: string; value: T; description?: string }>;
  onChange: (value: T) => void;
}

export interface SettingDropdownProps<T extends string | number> {
  label: string;
  description?: string;
  value: any; // Accessor<T>
  options: Array<{ label: string; value: T; description?: string }>;
  onChange: (value: T) => void;
}

export interface SettingSliderProps {
  label: string;
  description?: string;
  value: any; // Accessor<number>
  min: number;
  max: number;
  step?: number;
  onChange: (value: number) => void;
  showValue?: boolean;
  suffix?: string;
}

export interface SettingNumberProps {
  label: string;
  description?: string;
  value: any; // Accessor<number>
  min: number;
  max: number;
  step?: number;
  onChange: (value: number) => void;
  suffix?: string;
}

export interface SettingInputProps {
  label: string;
  description?: string;
  value: any; // Accessor<string>
  onChange: (value: string) => void;
  placeholder?: string;
}

export interface SettingSectionProps {
  title: string;
  description?: string;
  children: JSX.Element | JSX.Element[];
}

// Info Card for About page
export interface InfoCardProps {
  icon?: string;
  title: string;
  items: Array<{ label: string; value: string }>;
}

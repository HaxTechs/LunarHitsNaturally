
export interface ClipboardItem {
  id: string;                    
  type: "text" | "image";        
  content: string;               
  preview: string;               
  thumbnailPath?: string;        
  originalPath?: string;         
  timestamp: number;             
  cliphistId?: string;           
  mimeType?: string;             
  size?: number;                 
  description?: string;          
}

export interface ClipboardCache {
  version: number;
  items: ClipboardItem[];
  lastCleanup: number;
}

export interface ClipboardCoordinatorState {
  items: ClipboardItem[];
  filteredItems: ClipboardItem[];
  searchText: string;
  isLoading: boolean;
  selectedIndex: number;
  errorMessage: string;
}
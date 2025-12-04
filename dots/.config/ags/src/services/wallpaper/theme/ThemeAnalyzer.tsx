import { execAsync } from "ags/process";

export interface ThemeProperties {
  tone: number;        // Brightness (0-100)
  chroma: number;      // Colorfulness (0-100)
  mode: "light" | "dark";
  scheme: "scheme-vibrant" | "scheme-neutral";
}

export interface ThemeAnalysisStrategy {
  canAnalyze(): boolean;
  analyze(imagePath: string): Promise<ThemeProperties | null>;
}

/**
 * Primary: Image-HCT Strategy
 * Uses image-hct for precise tone and chroma analysis
 */
class ImageHctStrategy implements ThemeAnalysisStrategy {
  canAnalyze(): boolean {
    try {
      // Check if image-hct is available by trying to run it
      return true; // Always try, let execAsync handle failures
    } catch {
      return false;
    }
  }

  async analyze(imagePath: string): Promise<ThemeProperties | null> {
    try {
      const toneOutput = await execAsync(`image-hct "${imagePath}" tone`);
      const chromaOutput = await execAsync(`image-hct "${imagePath}" chroma`);
      
      const tone = parseFloat(toneOutput.trim());
      const chroma = parseFloat(chromaOutput.trim());
      
      if (isNaN(tone) || isNaN(chroma)) {
        return null;
      }
      
      return {
        tone,
        chroma,
        mode: tone > 60 ? "light" : "dark",
        scheme: chroma < 20 ? "scheme-neutral" : "scheme-vibrant"
      };
    } catch (error) {
      console.error("Image-HCT analysis failed:", error);
      return null;
    }
  }
}

/**
 * Fallback: ImageMagick Strategy
 * Uses ImageMagick to analyze image properties
 */
class ImageMagickStrategy implements ThemeAnalysisStrategy {
  canAnalyze(): boolean {
    try {
      // Check if ImageMagick is available by trying to run it
      return true; // Always try, let execAsync handle failures
    } catch {
      return false;
    }
  }

  async analyze(imagePath: string): Promise<ThemeProperties | null> {
    try {
      // Get brightness using ImageMagick
      const brightnessOutput = await execAsync(
        `identify -format "%[fx:mean]" "${imagePath}"`
      );
      const brightness = parseFloat(brightnessOutput.trim()) * 100;
      
      // Get dominant colors to estimate chroma
      const colorsOutput = await execAsync(
        `convert "${imagePath}" -colors 8 -format "%c" histogram:info:`
      );
      
      // Parse colors and calculate color variance (rough chroma estimation)
      const colorLines = colorsOutput.split('\n').filter(line => line.trim());
      let colorVariance = 0;
      
      if (colorLines.length > 1) {
        // Simple variance calculation
        const rgbValues = colorLines.map(line => {
          const match = line.match(/\((\d+),\s*(\d+),\s*(\d+)\)/);
          if (match) {
            return [parseInt(match[1]), parseInt(match[2]), parseInt(match[3])];
          }
          return null;
        }).filter(rgb => rgb !== null) as number[][];
        
        if (rgbValues.length > 1) {
          const avg = rgbValues.reduce((acc, rgb) => 
            [acc[0] + rgb[0], acc[1] + rgb[1], acc[2] + rgb[2]], [0, 0, 0]
          ).map(sum => sum / rgbValues.length);
          
          colorVariance = Math.sqrt(rgbValues.reduce((acc, rgb) => {
            const variance = Math.pow(rgb[0] - avg[0], 2) + 
                           Math.pow(rgb[1] - avg[1], 2) + 
                           Math.pow(rgb[2] - avg[2], 2);
            return acc + variance;
          }, 0) / rgbValues.length);
        }
      }
      
      // Convert variance to chroma scale (0-100)
      const chroma = Math.min(100, (colorVariance / 100) * 50);
      
      return {
        tone: brightness,
        chroma: chroma,
        mode: brightness > 60 ? "light" : "dark",
        scheme: chroma < 20 ? "scheme-neutral" : "scheme-vibrant"
      };
    } catch (error) {
      console.error("ImageMagick analysis failed:", error);
      return null;
    }
  }
}

/**
 * Default Strategy
 * Provides sensible defaults when analysis fails
 */
class DefaultStrategy implements ThemeAnalysisStrategy {
  canAnalyze(): boolean {
    return true;
  }

  async analyze(imagePath: string): Promise<ThemeProperties | null> {
    console.warn("Using default theme analysis strategy");
    return {
      tone: 50,
      chroma: 40,
      mode: "dark",
      scheme: "scheme-vibrant"
    };
  }
}

/**
 * ThemeAnalyzer - Main class for wallpaper theme analysis
 * Uses multiple strategies with automatic fallback
 */
export class ThemeAnalyzer {
  private strategies: ThemeAnalysisStrategy[];

  constructor() {
    this.strategies = [
      new ImageHctStrategy(),
      new ImageMagickStrategy(),
      new DefaultStrategy()
    ];
  }

  async analyzeImage(imagePath: string): Promise<ThemeProperties> {
    for (const strategy of this.strategies) {
      if (strategy.canAnalyze()) {
        try {
          const result = await strategy.analyze(imagePath);
          if (result) {
            console.log(`🎨 Theme analysis successful using ${strategy.constructor.name}:`, result);
            return result;
          }
        } catch (error) {
          console.warn(`Strategy ${strategy.constructor.name} failed:`, error);
          continue;
        }
      }
    }
    
    // Fallback to default
    console.warn("All analysis strategies failed, using default theme");
    return {
      tone: 50,
      chroma: 40,
      mode: "dark",
      scheme: "scheme-vibrant"
    };
  }
}
**#IDEAS**
- When I switch to a workspace, there should be a visual feedback. 
  A giant workspace number or id shows up in the center of te screen with smooth a animation effect and glassy transparent vibe kinda thing.
- Alt + left arrow to go back, helpful for some workflow.

**#LunarSettings App**
- Add a feature for users to specify max workspace numbers.
- Instead of designing an individual settings app, everything will one and will beb selected with tabs in pils shape

.
├── app.ts
├── env.d.ts
├── error.log
├── forit.md
├── Notes.md
├── package.json
├── README.md
├── src
│   ├── global
│   │   ├── assets
│   │   │   ├── svg
│   │   │   │   └── navigation
│   │   │   │       ├── apps.svg
│   │   │   │       ├── clipboard.svg
│   │   │   │       ├── close.svg
│   │   │   │       ├── config.svg
│   │   │   │       ├── drag-handle.svg
│   │   │   │       ├── keybinds.svg
│   │   │   │       ├── refresh.svg
│   │   │   │       ├── search.svg
│   │   │   │       ├── settings.svg
│   │   │   │       └── wallpaper.svg
│   │   │   └── woff2-fonts
│   │   │       ├── MaterialRounded.woff2
│   │   │       ├── materialsymboloutline.woff2
│   │   │       └── MaterialSymbolsRounded.codepoints
│   │   └── components
│   │       └── Icon.tsx
│   ├── services
│   │   └── wallpaper
│   │       ├── index.tsx
│   │       ├── theme
│   │       │   ├── ThemeAnalyzer.tsx
│   │       │   └── ThemeApplicator.tsx
│   │       ├── ThemeManager.tsx
│   │       ├── ThumbnailCache.tsx
│   │       ├── types.tsx
│   │       ├── WallpaperCoordinator.tsx
│   │       └── WallpaperScanner.tsx
│   ├── style
│   │   ├── abstracts
│   │   │   ├── _index.scss
│   │   │   └── mixins
│   │   │       └── _layout.scss
│   │   ├── base
│   │   │   └── _index.scss
│   │   ├── components
│   │   │   ├── _bar.scss
│   │   │   ├── command-center
│   │   │   │   ├── _accessibility.scss
│   │   │   │   ├── _animations.scss
│   │   │   │   ├── index.scss
│   │   │   │   ├── _layout.scss
│   │   │   │   ├── _navigation-pill.scss
│   │   │   │   ├── pages
│   │   │   │   ├── _placeholders.scss
│   │   │   │   ├── _search-pill.scss
│   │   │   │   ├── _settings.scss
│   │   │   │   ├── _states.scss
│   │   │   │   ├── _thumbnails.scss
│   │   │   │   ├── _wallpaper-page.scss
│   │   │   │   └── _window.scss
│   │   │   ├── _command-center.scss
│   │   │   ├── _index.scss
│   │   │   ├── _notifications.scss
│   │   │   ├── wallpaper-picker
│   │   │   │   ├── _accessibility.scss
│   │   │   │   ├── _animations.scss
│   │   │   │   ├── _color-preview.scss
│   │   │   │   ├── _footer.scss
│   │   │   │   ├── _grid.scss
│   │   │   │   ├── _header.scss
│   │   │   │   ├── index.scss
│   │   │   │   ├── _search.scss.lunar
│   │   │   │   ├── _thumbnail.scss
│   │   │   │   └── _window.scss
│   │   │   ├── _wallpaper-picker.scss
│   │   │   └── _workspaces.scss
│   │   ├── index.scss
│   │   ├── layouts
│   │   │   └── _index.scss
│   │   ├── material
│   │   │   ├── colors.scss
│   │   │   ├── _index.scss
│   │   │   └── _variables.scss
│   │   ├── styles.css
│   │   └── styles.css.map
│   ├── utils
│   │   ├── compositor
│   │   │   └── hyprland.ts
│   │   ├── style
│   │   │   └── StyleReloader.tsx
│   │   └── thumpnailShapes.ts
│   └── widgets
│       ├── bar
│       │   ├── Bar.tsx
│       │   └── modules
│       │       ├── time.tsx
│       │       └── Workspaces.tsx
│       ├── command-center
│       │   ├── components
│       │   │   ├── contentView.tsx
│       │   │   ├── navigationPill.tsx
│       │   │   └── searchPill.tsx
│       │   ├── main.tsx
│       │   ├── pages
│       │   │   ├── apps.tsx
│       │   │   ├── clipboard.tsx
│       │   │   ├── config.tsx
│       │   │   ├── settings.tsx
│       │   │   └── wallpaper.tsx
│       │   └── types.ts
│       ├── index.tsx
│       └── wallpaper-picker
│           └── components
│               ├── ColorPreview.tsx
│               ├── pickerGrid.tsx
│               ├── pickerTabs.tsx
│               └── WallThumb.tsx
└── tsconfig.json


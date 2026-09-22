// applied by bin/firefox-theme
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.tabs.inTitlebar", 0);          // no titlebar; Hyprland draws no decorations
user_pref("browser.uidensity", 1);                 // compact
user_pref("browser.theme.dark-private-windows", true);
user_pref("ui.systemUsesDarkTheme", 1);
// use the built-in Dark theme as the base so chrome colours start dark,
// then userChrome.css paints the palette on top
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.tabs.tabMinWidth", 120);
user_pref("layout.css.prefers-color-scheme.content-override", 0);  // tell sites: dark
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("widget.use-xdg-desktop-portal.file-picker", 1);

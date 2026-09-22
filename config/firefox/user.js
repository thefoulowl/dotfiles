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

// Browser Toolbox: lets Ctrl+Shift+Alt+I inspect Firefox's own UI (tabs, URL
// bar), not just page content. Needed to write selectors against the chrome.
user_pref("browser.toolbars.bookmarks.visibility", "never");
user_pref("devtools.chrome.enabled", true);
user_pref("devtools.debugger.remote-enabled", true);
user_pref("devtools.debugger.prompt-connection", false);

// new tab: strip every widget — logo, top sites, weather, stories, sponsors
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.newtabpage.activity-stream.system.showWeather", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.feeds.snippets", false);
user_pref("browser.newtabpage.activity-stream.showSearch", false);
user_pref("browser.newtabpage.activity-stream.improvesearch.handoffToAwesomebar", true);

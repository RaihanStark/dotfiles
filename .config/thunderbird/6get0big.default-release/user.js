// Enable userChrome.css for suckless monochrome Thunderbird theme
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// Compact density; keep email content in clean light mode (UI stays dark via userChrome.css)
user_pref("mail.uidensity", 0);
user_pref("layout.css.prefers-color-scheme.content-override", 1);
user_pref("browser.display.background_color", "#ffffff");
user_pref("browser.display.foreground_color", "#000000");
// Don't download entire email archive; cap offline sync to most recent 30 days
user_pref("mail.server.default.offline_download", false);
user_pref("mail.server.default.autosync_max_age_days", 30);
// Disable Global Search Indexer (gloda) — stops 100%+ CPU UI freezes during IMAP sync
user_pref("mailnews.database.global.indexer.enabled", false);

# Changelog

## [1.2.1] - 2026-12-05 (test build)

- Added an **Apply to Party/Raid** checkbox beside each spell.
- When checked, that spell may whisper current group members; when unchecked, group members are excluded.
- The checkbox defaults to unchecked for new and existing character settings, preserving v1.2.0 group suppression unless opted in.
- The existing 10-second per-recipient cooldown still applies across spells, including ones opted into party/raid notifications.
- Kept all existing custom whisper messages, enabled spells, and previews.


## [1.2.0] - 2026-12-05 (test build)

- Removed Emote mode and its dropdown/button. Buff Alert again sends **whispers only**.
- Added a **10-second per-recipient cooldown**, shared by all configured spells, to reduce consecutive buff notifications.
- Suppresses whispers to recipients in your **current party or raid**.
- Previous enabled spells and custom messages remain saved per character; old Emote preferences are ignored.
- Kept local preview formatting and raid-marker icons.


## [1.1.2] - 2026-12-05 (test build)

- Fixed persistent protected-action errors when clicking the custom emote button.
- The **Prepare emote** button now opens WoW's own chat entry with the custom `/e` command prefilled; press **Enter** to send. No addon code directly sends custom emotes.
- Whisper behavior and both preview improvements are unchanged.


## [1.1.1] - 2026-12-05 (test build; awaiting in-game validation)

- Fixed the blocked interface action caused by automatic custom emotes on protected WoW chat APIs.
- Emote-configured spells now queue a **Send emote** button after a successful cast; click to announce. The prompt expires after 20 seconds and newer casts replace the pending text.
- Preview now distinguishes Whisper and Emote, including the player's name for emotes.
- Preview replaces supported raid target tokens (`{star}`, `{moon}`, `{rt1}`–`{rt8}`, etc.) with local icon textures.
- Existing character settings and message content remain unchanged.


## [1.1.0] - 2026-12-05 (public beta; awaiting in-game testing)

- Added a per-spell **Whisper / Emote** dropdown next to enabled spell entries.
- Whisper remains the default for existing configurations to preserve saved behavior.
- Emote sends a nearby custom text emote after the same successful-cast check; it does not privately message the target.
- Updated GUI instructions to mention whispers and emotes.
- Kept all character settings and existing spell messages intact.


## [1.0.1] - 2026-12-05 (public beta)

- Removed the redundant global **Enable notifications** toggle.
- Renamed **Show all candidates** to **Include unlearned spells**.
- Clarified the instructions displayed at the top of the configuration window.
- Updated the footer to document `%spell%`, `%target%`, and `%player%`, including a substitution example.
- Removed `%rank%` expansion and the “Direct recipient only” footer text.
- Retained per-character saved settings and existing notification behavior.

## [1.0.0] - 2026-12-05 (initial test build)

- Added class-aware spell lists for the nine original classes.
- Added opt-in per-spell checkboxes and custom message fields.
- Added direct-recipient whisper notifications on matched successful spellcasts.
- Added learned-spell filtering, message preview, and debug mode.
- Added per-character SavedVariables and slash commands `/ba` / `/buffalert`.

> Dates above reflect the initial public-beta publication period, not a historical Git tag. In-game testing has been most extensive on Druid; other classes remain beta coverage.

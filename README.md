# Buff Alert

**Class-aware, customizable spell whisper notifications for World of Warcraft: Forever**

**Author:** Dragonmancer  
**Version:** 1.2.1 (public beta)  
**Interface:** `16001`

Buff Alert sends a customizable **whisper to the direct target** of a supported spell after the game reports that the spell was successfully cast. It supports buffs, resurrections and utility spells across nine classes, with a simple in-game configuration window.

> **Public beta:** Core behavior and the Druid configuration have been tested in WoW: Forever. Other classes and selected special-purpose spells still need community verification. This is an unofficial community addon.

## Features

- Detects your character's class and presents a relevant spell list.
- Opt-in notifications per spell; **all spells start disabled** and messages are blank.
- Automatically whispers the direct recipient; custom Emote mode has been removed. Existing settings default to Whisper.
- Displays message editing fields only for selected spells.
- Keeps settings **per character**, not across your account.
- Supports spell ranks using the spell's name as the setting key.
- Waits for a matching `UNIT_SPELLCAST_SUCCEEDED` after `UNIT_SPELLCAST_SENT`, rather than whispering on macro attempts or failed casts.
- Does not whisper yourself.
- Whisper recipient is the **direct spell target only**. Group buffs do not whisper every affected group member.
- Offers a local **Preview** button with raid-marker textures, plus optional debug output.
- Suppresses repeat whispers to the same player for **10 seconds**, across all spells.
- By default, does not whisper members of your current party or raid. Enable **Apply to Party/Raid** on individual spells to allow group recipients.
- Includes an **Include unlearned spells** toggle for browsing spell candidates.
- No external libraries or UI framework dependency.

## Installation

1. Download the source ZIP from this repository using **Code → Download ZIP** (or download the [beta installation ZIP](https://github.com/Dragonmancer/BuffAlert/releases) when a release asset becomes available).
2. Place `BuffAlert.lua` and `BuffAlert.toc` together inside a folder named **BuffAlert** in `World of Warcraft/Interface/AddOns/BuffAlert/`. If using GitHub's repository ZIP, create that folder yourself rather than retaining the automatically generated repository folder name.
3. Remove or disable **Astral Courtesy** if you used it previously, to avoid duplicate Innervate whispers.
4. Restart the game and confirm **Buff Alert** appears in the AddOns list.
5. Type `/ba` to configure it.

Expected layout:

```text
Interface/
└── AddOns/
    └── BuffAlert/
        ├── BuffAlert.toc
        └── BuffAlert.lua
```

## Use

Open the configuration window with `/ba` or `/buffalert`. Check a spell, choose **Whisper** or **Emote**, and type a message in the field that appears. A checked spell with an empty message sends **nothing**. After a successful Emote-configured cast, click the **Prepare emote** button that appears for up to 20 seconds, then press **Enter** in the normal WoW chat box to send. WoW restricts sending custom emotes from addon spellcast events; they cannot be fully automatic. Emotes are visible to nearby players, not just the direct recipient. Only the most recent pending emote is shown. Changes save per character.

**Example message:**
```text
%player% casts %spell% on %target%!
```
For example, that might produce:
```text
Astra Dragonsong casts Mark of the Wild on Dominic Huntar!
```

Available variables:

| Variable | Replacement |
| --- | --- |
| `%spell%` | Spell name |
| `%target%` | Direct recipient's full name |
| `%player%` | Your character's full name |

WoW chat marker tokens such as `{star}` and `{moon}` can be entered directly. Their rendering in whispers depends on game-client behavior.

### Commands

| Command | Action |
| --- | --- |
| `/ba` | Open the window |
| `/buffalert` | Open the window |
| `/ba debug` | Toggle debug output |

## Supported class catalogs

The built-in candidates cover **Druid, Priest, Paladin, Shaman, Warlock, Mage, Warrior, Hunter, and Rogue**. The available spells depend on what exists in WoW: Forever and what your character has learned. Use **Include unlearned spells** to inspect the full candidate catalog.

Some spells may be unavailable in Forever, and unusual targeting systems (for example, Soulstone or summoning mechanics) are **not yet independently verified**. Please report any spell that is missing or behaves differently.

## How notifications work

The addon records a direct recipient and spellcast ID at `UNIT_SPELLCAST_SENT`, then whispers only if the matching cast ID and spell ID are reported by `UNIT_SPELLCAST_SUCCEEDED`. Unsuccessful attempts should not generate messages. The game may restrict or change event data; unreadable values are skipped rather than causing a whisper.

Messages are sent through the game's whisper API. Buff Alert does not transmit settings to an external service.

## Feedback / testing

Please open an [issue](https://github.com/Dragonmancer/BuffAlert/issues) for bugs and spell-coverage requests. Particularly useful reports include:

- Character class, spell and rank (where relevant)
- Whether the cast was on a mouseover, target, focus, or other unit
- Whether the cast happened in or out of combat
- Exact expected and actual behavior
- Lua errors or `/ba debug` output (redact names if needed)

**Avoid sending unsolicited test whispers to strangers.** Test with consenting group members.

## Version history

See [CHANGELOG.md](CHANGELOG.md).

## License

A distribution license has not been selected yet. Please contact Dragonmancer for redistribution/modification permissions until a license is published.

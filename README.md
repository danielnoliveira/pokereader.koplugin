# PokéReader

**Read a few pages. Encounter Pokémon. Complete your Pokédex.**

[🇧🇷 Português](README_PokeReader_PT.md)

PokéReader is an experimental plugin for
[KOReader](https://github.com/koreader/koreader) that turns reading
progress into a Pokémon-catching journey. As you move through a book,
encounters can happen at configurable page intervals, and your
collection grows while you read.

Your progress is stored locally on your device. The plugin code reviewed
for this release does not make network requests.

## What it does

-   **Encounters while you read.** After each configured number of pages
    advanced, PokéReader can trigger a Pokémon encounter.
-   **Automatic registration.** When a Pokémon appears, it is
    automatically added to your Pokédex. You do not need to leave your
    book to confirm the catch.
-   **Pokédex.** Browse the available Pokémon, see which entries you
    have registered, and open each Pokémon's details.
-   **Alternate forms.** The catalog distinguishes species and forms,
    allowing variants such as regional forms to be registered
    separately.
-   **Sprites.** Pokémon details display an image when a matching sprite
    is included in the plugin package.
-   **Types and stats.** View types, generation, and base stats: HP,
    Attack, Defense, Sp. Atk, Sp. Def, and Speed.
-   **Weighted encounters.** Pokémon selection uses the sum of base
    stats as an approximate rarity measure. Entries with higher totals
    receive lower selection weights. The encounter system also gradually
    reduces long streaks without higher-rarity encounters.
-   **Duplicate records.** Finding a Pokémon already in your Pokédex
    increases its recorded copy count.
-   **Reading and collection statistics.** Track counted pages,
    registered Pokémon, catches, duplicate copies, encounters,
    achievements, and pages remaining until the next encounter.
-   **Achievements.** Unlock achievements for catching milestones, pages
    read, completing the Pokédex, and completing the other achievements.
-   **Settings.** Adjust the page interval between encounters and choose
    a language preference in the plugin settings.


## Screenshots

Take a look at PokéReader in action:

| General Status | Pokédex |
|:---:|:---:|
| ![General Status](readme_images/general_status.png) | ![Pokédex](readme_images/pokedex.png) |
| **Pokémon Details** | **Achievements** |
| ![Pokémon Details](readme_images/pokemon_details.png) | ![Achievements](readme_images/achievements.png) |
| **Home** | **Settings** |
| ![PokéReader Home](readme_images/home.png) | ![Settings](readme_images/settings.png) |


## How it works

PokéReader listens to KOReader's page-update events while a document is
open.

1.  When you open a book, the plugin records the starting page.
2.  As you advance, counted pages are added to your progress.
3.  When the configured interval is reached, an encounter attempt takes
    place.
4.  If a Pokémon appears, it is automatically registered in your
    Pokédex. If no Pokémon appears, the interval progress resets and
    reading continues.

The default interval is **20 pages**. You can choose a value from **10
to 100 pages**, in increments of 10.

### Encounters and rarity

The catalog contains **1,207 entries**, representing **1,025 species**,
including alternate forms. Encounter selection uses the sum of base
stats as an approximate rarity measure: entries with higher totals have
lower selection weights.

The system also includes a small initial chance of an empty encounter.
This chance decreases after consecutive empty encounters. For Pokémon
with a base-stat total of 550 or higher, their selection weight
gradually increases after encounters without a Pokémon from that group.

> Rarity is a PokéReader-specific rule based on the catalog's base
> stats. It does not necessarily represent official encounter rates from
> Pokémon games.

## Installation

**Before you start:** KOReader must already be installed on your
e-reader. On a Kindle, this usually requires a jailbroken device with
KOReader installed.

1.  Download the PokéReader package from the repository's
    [Releases](../../releases). If you are installing from the source
    code, extract the `pokereader.koplugin` folder from the ZIP archive.
2.  Connect your e-reader to your computer.
3.  Copy the entire `pokereader.koplugin` folder into KOReader's
    `plugins` directory:
    -   **Kindle:** `koreader/plugins/`
    -   **Kobo:** `.adds/koreader/plugins/`
    -   **Android:** `koreader/plugins/` in internal storage
    -   **Other devices:** the `plugins` directory inside your KOReader
        folder
4.  Safely eject your device and restart KOReader.

After restarting, open KOReader's main menu and look for **PokéReader**
under **Tools**.

## Using PokéReader

Open **Tools → PokéReader**. The main menu provides:

-   **General status:** an overview of reading progress, collection,
    catches, duplicates, encounters, achievements, and pages remaining
    until the next encounter.
-   **Pokédex:** the Pokémon catalog. The `[OK]` indicator marks entries
    already registered in your collection. Select an entry to view its
    details.
-   **Settings:** plugin settings.
-   **Achievements:** a list of available achievements and their status.
    Select an achievement to view its unlock condition.
-   **Help:** a brief explanation of how the plugin works and how to
    back up its data.

### Changing the encounter interval

1.  Open **PokéReader → Settings**.
2.  Select **Encounter interval**.
3.  Choose an interval from 10 to 100 pages.

Your choice is saved automatically.

### Browsing the Pokédex

1.  Open **PokéReader → Pokédex**.
2.  Browse the catalog.
3.  Select a Pokémon to view its details, including its sprite (when
    available), number, form, types, and stats.
4.  Pokémon already registered also display collection information such
    as level, XP, and copy count.

### Achievements

Achievements include catch milestones (from 1 to 1,000 Pokémon), page
milestones (100, 1,000, and 5,000 pages), registering the entire
Pokédex, and unlocking all achievements.

## Languages

The package includes **62 localization files** in the `l10n` directory.
The interface uses KOReader's localization mechanism.

The plugin settings menu also provides a language preference list. In
the current version, this option saves the user's preference but does
not yet apply a language change to the interface. To change the
interface language, use KOReader's own language setting.

## Your data

Your progress is stored locally in KOReader's data directories:

-   `settings/pokereader.lua` --- plugin settings, such as the encounter
    interval and language preference.
-   `data/pokereader/pokemon_progress.lua` --- collection progress, team
    data, pages, XP, encounters, catches, duplicates, and achievements.

The Pokémon CSV catalog and sprites are stored inside the installed
`pokereader.koplugin/pokemon_data/` directory. These are plugin
resources and do not contain your personal progress.

The plugin code included in this package does not contain network
requests. Your reading and collection data remain in KOReader's local
files.

## Updating and backups

Your progress is not stored inside the plugin folder. Updating the
plugin files should therefore not require deleting your data.

**Before updating, back up these files:**

-   `koreader/settings/pokereader.lua`
-   `koreader/data/pokereader/pokemon_progress.lua`

Paths may vary depending on your device and KOReader installation.

**To update:**

1.  Close KOReader.
2.  Copy the two data files above to a safe location on your computer.
3.  Delete the old `pokereader.koplugin` folder from `plugins/`.
4.  Copy the new `pokereader.koplugin` folder into `plugins/`.
5.  Start KOReader.

**To move to another device:** install PokéReader on the new device,
then, with KOReader closed, copy the settings and progress files into
the corresponding directories in the new installation.

**If something goes wrong:** close KOReader and restore your backup
files.

## Resetting your progress

To delete your collection and start over:

1.  Open **PokéReader → Settings**.
2.  Select **Reset PokéReader**.
3.  Confirm the operation.

This deletes registered Pokémon, levels, XP, team data, and
achievements, along with the plugin's saved progress statistics. Back up
your data first if you want to keep it.

## Uninstalling

1.  Close KOReader.
2.  Delete the `pokereader.koplugin` folder from `plugins/`.
3.  To also remove PokéReader's saved data, delete:
    -   `settings/pokereader.lua`
    -   `data/pokereader/`

If you only want to remove the plugin and might restore your progress
later, do not delete the data files.

## Compatibility

PokéReader was developed as a KOReader plugin and uses KOReader's UI,
storage, and reading-event APIs.

The supplied package does not include a verified device or
KOReader-version test matrix. Compatibility should be confirmed on the
device and KOReader version you use. If you encounter a problem, open an
[Issue](../../issues) and include your KOReader version, device model,
and, if possible, `crash.log`.


## Roadmap

PokéReader is an experimental project, and there are many possibilities to expand the reading and collecting experience. Here are some ideas being considered for future updates.

### 🎨 User Interface
- [ ] UI and UX improvements across plugin menus and screens.
- [ ] More visual feedback for encounters, catches, and achievements.
- [ ] Additional customization options.

### ✨ Pokémon Variants
- [ ] Shiny Pokémon encounters, with their own sprites and rarity.
- [ ] Special encounters and collectible variants.

### 🌍 Dynamic Encounter System
- [ ] Time-based encounters: different Pokémon depending on the time of day.
- [ ] Weather-based encounters.
- [ ] Moon phase-based encounters.
- [ ] Special encounters during holidays, seasonal events, and specific dates.
- [ ] Additional encounter rules and conditions.

### ⚔️ Team and Progression System
- [ ] Pokémon team formation and management.
- [ ] Level and XP progression based on pages read.
- [ ] Different progression mechanics and team bonuses.
- [ ] More meaningful uses for collected Pokémon.

### 📚 Bookshelf Integration
- [ ] Integration with KOReader's bookshelf.
- [ ] Display favorite Pokémon as decorative ornaments on book covers or bookshelf elements.
- [ ] Customizable Pokémon decorations and placements.

### 🏆 Battle System (Long-term Idea)
- [ ] Explore the possibility of a turn-based battle system.
- [ ] Use collected Pokémon and team composition in battles.
- [ ] Introduce rewards and progression tied to battles.

> **Note:** This roadmap represents possible future directions, not confirmed features or release commitments. Priorities and scope may change as the project evolves.


## Known limitations

-   **Page counting is not the same as confirmed reading.** The plugin
    tracks page advances reported by KOReader; it cannot determine
    whether the text was actually read.
-   **Page jumps are capped.** To reduce artificial progress, each
    page-update event counts no more than three pages.
-   **Navigation may count.** Because progress is based on page
    advances, navigating through a book can contribute to the counter.
-   **Automatic registration.** The current version automatically
    registers encountered Pokémon; a manual catch system is not
    available yet.
-   **Team and XP features.** Team/XP data structures and routines exist
    in the code, but team management is not yet integrated into the main
    menu. These features should not be considered part of the normal
    user workflow in this version.
-   **Language preference.** The language option saves a preference but
    does not yet change the interface language.
-   **Approximate rarity.** Encounter probabilities are calculated from
    the catalog's base-stat totals, not official rarity data.
-   **Experimental project.** This plugin is under development. Back up
    your progress regularly.

## Support and contributions

Found a bug, have an idea, or want to contribute? Open an
[Issue](../../issues) in the repository. When reporting a problem,
include your KOReader version, device, and the steps needed to reproduce
it.

------------------------------------------------------------------------

Pokémon and related names are trademarks of their respective owners.
PokéReader is an independent, unofficial project and is not affiliated
with Nintendo, The Pokémon Company, or Game Freak.

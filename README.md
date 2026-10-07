[![Version](https://img.shields.io/badge/dynamic/json?color=lightgreen&label=Version&query=version&url=https%3A%2F%2Fopenplanet.dev%2Fapi%2Fplugin%2F727)](https://openplanet.dev/plugin/mapplaylist)
[![Total Downloads](https://img.shields.io/badge/dynamic/json?color=pink&label=Downloads&query=downloads&url=https%3A%2F%2Fopenplanet.dev%2Fapi%2Fplugin%2F727)](https://openplanet.dev/plugin/mapplaylist)
![Tags 1](https://img.shields.io/badge/dynamic/json?color=blue&label=Game&query=games%5B0%5D&url=https%3A%2F%2Fopenplanet.dev%2Fapi%2Fplugin%2F727)

# Map Playlist

Create a playlist of maps to play in solo. Switch to the next map on demand, when you obtain a specific medal, or after the timer is up.

You can save multiple playlist to use later, reorder the maps, randomize them, among many other features.

## Features

* Add maps from 10+ different sources
* Support for Race, Stunt, Platform, and Royal maps
* Randomize the map order
* Create multiple playlists
* Add / Remove tags to maps and playlists
* Max timer per map
* Goal medal
* Load maps in the editor
* Track PB / Session PB
* Hotkeys
* Support for [Warrior Medals](https://openplanet.dev/plugin/warriormedals)
* and a lot of customization settings!

## Sources

You can use the following sources:

* TMX map ID
* TMX mappack ID
* Map UID
* Favorites
* File files
* Folders
* Club campaign
* Seasonal campaign
* Weekly shorts
* Weekly grands
* TOTD month
* URLs
* Lists

For file and folder paths, you need to provide an absolute path!

For URLs, the plugin supports the following links:

* TMX map
* TMX mappack
* Trackmania.io map leaderboard
* Trackmania.io campaign (seasonal, weekly shorts / grands, and club)
* Trackmania.com track
* Trackmania.com club campaign
* Trackmania.com seasonal campaign

## Lists

The plugin supports loading a list of maps by their UID or TMX ID. The list needs to be a text file (`.txt`) or a JSON (`.json`), and can **only** contain IDs and UIDs.

For example, a text file containing the 5 most awarded TMX maps would look like this:

```
170211
141492
19387
280172
46951
```

You can also load them by their UIDs, like this:

```
DeepDip2__The_Storm_Is_Here
d1I0RQQLjvUJLOmy9kiZDGX5E4e
QleO8OiNAkIXrZs6r0YLSrLBjEi
naTs1987Q0pynO5MRo9ZwsgDrj3
Sdzu23n2L9zVrShaOMuvT5hjsjk
```

Similarly, a JSON file containing the map IDs would look like this:

```json
[
	170211,
	141492,
	19387,
	280172,
	46951
]
```

or with their UIDs:

```json
[
	"DeepDip2__The_Storm_Is_Here",
	"d1I0RQQLjvUJLOmy9kiZDGX5E4e",
	"QleO8OiNAkIXrZs6r0YLSrLBjEi",
	"naTs1987Q0pynO5MRo9ZwsgDrj3",
	"Sdzu23n2L9zVrShaOMuvT5hjsjk"
]
```

JSON files need to be an array containing the TMX IDs or map UIDs.

**Note:** The plugin might not respect the order when adding a list containing both map UIDs and TMX IDs!

## Credits

Thanks to Miss, Greep, and Xertrov for allowing to use their code for some of the plugin's features.

Thanks to ArEyeses for providing the logic for royal maps.

Thanks to Ezio for helping to test the plugin and for his valuable feedback.

Thanks to everyone who decides to use the plugin.

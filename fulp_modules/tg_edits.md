## List of all TG edits:

- .github/workflows/compile_changelogs.yml > Same as autoChangelog.js

- _maps/_basemap.dm > Adds our maps to the inclusion list

- README.md > Replaces it with our own readme

- tgui/packages/tgui/routes.tsx > Add custom routing so fulp-specific interfaces can be found and loaded

- tgstation.dme > Adds our files to be included when compiling

- tools/build/build.ts > Adds our folder to be read for changes when compiling.

- tools/pull_request_hooks/autoChangelog.js > Changes changelog folder to fulp_modules/data/html/changelogs, to preserve them across TGUs.

## All Fulp files not contained within /fulp_modules/

- code/__DEFINES/fulp_defines > Contains all of our defines
- tgui/packages/fulpui-patches > Adds all Fulp TGUI files

#### Maps & Shuttles
- _maps/map_files/Vampire/bomby_oakland.dmm
- _maps/map_files/Vampire/oakland_umbra.dmm
- _maps/bomby_oakland.json

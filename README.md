# Beyond Gravity

A short 3D platform-jumping game. Cross the floating islands, collect all three energy crystals, and reach the glowing portal to escape.

## Play

- **Move:** W, A, S, D
- **Jump:** Space
- **Look:** Mouse
- **Release or recapture the mouse:** Esc, then click the game
- **Restart after winning:** R

Falling returns the player to the starting platform.

## Open in Godot

Open this folder with Godot 4.7.2 or newer. The project uses the Compatibility renderer and has no external asset dependencies.

## Export for the web

1. Install the matching Godot 4.7.2 export templates from **Editor → Manage Export Templates**.
2. Open **Project → Export** and select the included **Web** preset.
3. Export the project. The preset writes the files to the build/web folder.
4. Keep all generated files together. For an itch.io browser build, upload a ZIP containing the contents of build/web, including index.html, and enable **This file will be played in the browser**.

The Web preset has thread support disabled so it can run on a standard HTTPS host without cross-origin isolation headers.

## GitHub

This folder is the complete local Git repository. To publish it, create an empty GitHub repository named beyond-gravity, then add that repository as origin and push the main branch. Do not add a second README on GitHub when creating it.

## itch.io

Create a new project, upload the web ZIP, and set the game to run in the browser. The public play page URL appears after you publish the project.
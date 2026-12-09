# BetaCups

Train your route reading on real World Cup boulders. BetaCups picks a random IFSC World Cup or World Championships boulder from the [OnlineObservation](https://onlineobservation.com/) 3D scan archive and gives you the observation time to read it. Then it plays the replay of that round from where the boulder starts.

- 233 World Cup and World Championship final boulders, 2017 to now, with the place, year, category and boulder number
- An observation timer, 2 minutes by default like a final
- A 1.75 m ghost climber next to the wall for scale
- A notes panel for your planned beta, and a "What I learned" box after the reveal
- A logbook of every boulder you've visited
- Full-round replays for most boulders, opening at the right moment. Press **Set timestamp** to save the moment for the rest

## Play online

Open the GitHub Pages link of this repository. Your logbook, notes and saved timestamps stay in your own browser.

## Run it locally (Windows)

1. Download the repository and double-click `start.bat`. It serves the folder on http://localhost:8080.
2. Optional: copy `config.example.json` to `config.json` and add a YouTube Data API key. With a key, boulders without a stored replay are searched on YouTube.

The local version saves to files in the folder (`betas.json`, `logbook.json`, `worldcup.json`). It also has the "Everything" category, with every boulder scan in the archive.

## Files

| File | What it is |
| --- | --- |
| `index.html` | The whole app |
| `archive.json` | Index of the OnlineObservation scans (rebuild with `build-archive.ps1`) |
| `worldcup.json` | The World Cup boulders, each with its replay video and start time |
| `betas.json` | Hand-saved replay timestamps |
| `finals.json` | Optional hand-made list of finals videos |
| `serve.ps1`, `start.bat` | The small local server |

## Credits

3D scans by [OnlineObservation](https://onlineobservation.com/), shown with the Sketchfab viewer. Replays are embedded from YouTube. Inspired by [Spin a Boulder](https://www.spinaboulder.com/).

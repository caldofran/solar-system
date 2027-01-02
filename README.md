# Whymu

**The Museum of Why · El museo de los porqués**

Whymu is an interactive science museum for iPad where children can touch everything. Start with a question, change something in a 3D scene and show someone what you discovered. Families can explore in **English and Spanish**.

## Explore today

The native review build starts at the museum entrance. Choose **Órbita** to move time forward and watch the Moon or **Anatomy** to explore a 3D body by layer, then bend a right elbow and compare its bones and muscles. Open the passport to revisit a discovery. Tap Pliegue, the paper bird, to try folding it into a sheet and back.

| Experience | Where to start |
| --- | --- |
| [Whymu for iPad and iPhone](docs/native.md) | Create local explorers, try the optional arm challenge, listen to fact cards, explore the sky or place the solar system on a table in AR. The app also includes eclipse reminders and an ISS widget. |
| [Órbita in the browser](#getting-started) | Run the web explorer locally. Tap **EN** or **ES** to switch languages without losing your view, date or current question. |

Both versions share questions, maps and events. Core exploration works without an account, API key or location permission. The ISS tracker uses the internet for recent orbital data.

## What comes next

**[Try the native Órbita pilot](docs/product/review/orbita/README.md)** · Open **Órbita → Missions → Experiments**. Turn Earth to make night fall, compare two views of the Moon or hide Saturn’s rings by changing your viewpoint. Saved findings reopen from Passport. The [30-level proposal](docs/product/orbita/README.md) remains a teaching plan. The three working lessons await [physical iPad and family checks](https://github.com/caldofran/Whymu/issues/35).

The [Laboratorio design guide](docs/design/README.md) defines the next iPad interface. Start with the [screen viewer](docs/design/boards.html), [design system](docs/design/index.html) and [interactive Saturn lesson](docs/design/saturn.html). Open the HTML files locally. The guide includes image previews for GitHub.

The [review checklist](docs/product/review/README.md) separates simulator results from the outstanding physical iPad, science and family checks. The [anatomy room](docs/product/anatomy/visit.md) has a static adult atlas with four layers. Only the separate right-arm model demonstrates movement. The [Moon comparison](docs/product/experiment.md) and third explanation depth are pilots.

- [Product vision](docs/product/vision.md) and [learning principles](docs/product/educational-principles.md)
- [Roadmap](docs/product/roadmap.md), [family beta requirements](docs/product/product-requirements.md) and [GitHub milestones](https://github.com/caldofran/Whymu/milestones)
- [Contributor instructions](AGENTS.md), [native guide](docs/native.md) and [web technical guide](docs/technical-guide.md)

## Getting started

Install Git, Node.js 22.17 or later and npm. Then run the following commands.

```sh
git clone https://github.com/caldofran/Whymu.git
cd Whymu
npm ci
```

For the iPad or iPhone app, install Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) on a Mac. Generate the project and run the **Whymu** scheme. See the [native guide](docs/native.md#build-the-native-app) for device setup.

```sh
npm run native:prepare
open Apps/iOS/Whymu.xcodeproj
```

For the Órbita web app, start Vite from the repository root.

```sh
npm run dev
```

Open the local address printed by Vite. The 3D view requires WebGL 2. On devices without WebGL 2, you can still read fact cards and play missions.

## Open on an iPad

These steps open the web app in Safari. To install the native app instead, follow [Build the native app](docs/native.md#build-the-native-app).

Connect your computer and iPad to the same trusted network. From the project folder on your computer, run the following command.

```sh
npm run ipad
```

On your iPad, open Safari and enter the **Network** address Vite shows for port 4173. If you see several addresses, choose the one for your computer’s Wi-Fi connection. Keep the computer awake and the process running while you explore. Press **Ctrl+C** to stop the server.

For permanent hosting, `npm run build` generates a static site in `dist/` that you can serve from the root of a domain. See the [deployment notes](docs/technical-guide.md#testing-and-deployment) for hosting under a subpath.

## Track the International Space Station

Tap **ISS** in the top bar or on Earth’s card. **Track ISS** shows the globe, the station and a map of its path over Earth’s surface. The yellow dot marks the point directly below the station. The distance to a reference city is measured along the surface from that point, excluding the station’s altitude. Tap the model or choose **See station** to rotate it and zoom in.

- **Estimated position** uses [satellite.js](https://github.com/shashwatak/satellite-js) and the SGP4 model to calculate the station’s position at the time shown on the clock. Orbital data for object 25544 comes from [CelesTrak](https://celestrak.org/NORAD/elements/), with [Where the ISS at?](https://wheretheiss.at/w/developer) as a backup. The date next to the source is the reference time for the data. The estimate can drift after maneuvers. The model’s size, altitude and lighting are illustrative.
- **Demo orbit** shows a circular orbit when the selected time falls outside the range of available data. Estimates cover 24 hours before to 72 hours after the reference time. The same limits apply to bundled and cached data. The app checks for updates when you visit the ISS and typically refreshes the data every four hours while the card stays open. If the download fails, it tries the backup provider.
- **ISS history** pairs the modern station model with three milestones. Explore the launch of Zarya, the arrival of the first crew and the arrival of the Cupola. The station is hidden before the 1998 launch. Learn more from NASA’s [ISS facts and figures](https://www.nasa.gov/international-space-station/space-station-facts-and-figures/) and [guide to station components](https://www.nasa.gov/international-space-station/international-space-station-assembly-elements/).
- **ISS missions** lets you play three questions from the station card. The same questions also appear in **Grand tour**.

## Play together

Open **Missions** to choose from four adventures with 32 distinct questions. If you miss a question, you get a hint and another try. Each correct answer earns a star and reveals an explanation. Finish an adventure to win a medal and play again.

| Adventure | Spanish name | Missions |
| --- | --- | ---: |
| Grand tour | Gran viaje | 14 |
| Planet trip | Viaje planetario | 6 |
| Mystery moons | Lunas misteriosas | 6 |
| Space detectives | Detectives del espacio | 6 |

Try reading a question in Spanish and tapping **EN** to read the hint or explanation in English. You can switch adventures or return to the map to look up an answer on a fact card. Each adventure keeps its stars and attempts until you reload or close the page.

## Three things to try

1. **What orbits what?** Tap Earth, set the clock to one day per second and watch the Moon. Try Jupiter next. Tap **Now** to return to real time.
2. **What blocks the Sun?** In **Events**, choose the solar eclipse of August 12, 2026. Identify the three bodies, advance one day and tap **Return to this moment**. Compare the Moon’s position with its position during the lunar eclipse of March 3, 2026.
3. **Where is the ice?** Visit Europa from the **Objects** menu, then find Saturn’s rings. What do they have in common? Try **Mystery moons** next.

## Controls

| Action | Touchscreen | Mouse, keyboard or trackpad |
| --- | --- | --- |
| Explore an object | Tap the object or its name | Click the object or use the Objects menu |
| Rotate the camera | Drag with one finger | Drag or use the arrow keys |
| Zoom | Pinch or use the + and − buttons | Scroll, pinch or press + and − |
| Pan the map | Drag with two fingers | Shift-drag or drag with the right mouse button |
| Recenter | Tap Reset view | Press 0 |
| Pause or resume | Tap the middle clock button | Press Space while the map has focus |
| Go back | Tap Solar system or Explore | Press Esc |

## How the simulation works

- The clock starts at your device’s current date and time. You can explore from 1900 through 2100. Dates and times appear in your browser’s time zone.
- [Astronomy Engine](https://github.com/cosinekitty/astronomy) calculates positions in the J2000 ecliptic frame. The orbit lines are osculating ellipses that approximate each path at the selected instant. The map includes the eight planets, the Sun, Pluto, Earth’s Moon and Jupiter’s four Galilean moons.
- The default map enlarges objects and compresses distances. **View → Proportional distances** uses one distance scale for the planets and Pluto while keeping the objects enlarged. Open a moon’s card to examine it even when its planet blocks the view.
- Lighting, surface orientation, the star field and the dots in the asteroid belt are illustrative. The simulation does not calculate phases, local shadows or how much of an eclipse is visible from a particular city.
- Alongside the three ISS milestones, the app includes 16 astronomical events. A dashed line connects the outermost objects in an alignment. The 3D positions follow the clock, while the card’s diagram shows the selected event at a fixed instant. Diagrams adjust sizes and distances for clarity. The eclipse view enlarges the Earth–Moon separation. Transit and conjunction views preserve the relative distances between the three bodies.

The fact cards and events draw on [NASA Science](https://science.nasa.gov/solar-system/), NASA’s [eclipse catalogs](https://eclipse.gsfc.nasa.gov/eclipse.html) and [Mercury transit catalog](https://eclipse.gsfc.nasa.gov/transit/catalog/MercuryCatalog.html), and [the 2020 great conjunction](https://www.timeanddate.com/astronomy/planets/great-conjunction). See [src/astro.ts](src/astro.ts) for sources by year.

## Tests

Follow the [native verification guide](docs/native.md#verification) for the iPad and iPhone app. The following checks cover the web explorer and shared content.

- `npm test` checks positions, rotations, orbits, events, ISS data retrieval and consistency between languages.
- `npm run build` checks TypeScript types and builds the site.
- `npm run test:ui` runs Playwright with an iPad touch profile in an installed copy of Chrome. Start the development server on port 5173 first. For a production build already running on port 4173, use `ORBITA_URL=http://localhost:4173/ npm run test:ui`.
- To test with WebKit, install it with `npx playwright install webkit` and run `BROWSER=webkit npm run test:ui` against the development server. Drag and pinch tests use the Chrome DevTools Protocol and run only in Chrome.

## Data and visual credits

The names and coordinates of the 243 reference cities in [src/cities.json](src/cities.json) come from the public domain [Natural Earth populated places dataset at 1:110m](https://www.naturalearthdata.com/downloads/110m-cultural-vectors/). The list is limited and distances are approximate.

- Planet, Moon, cloud and Sun maps come from [Solar System Scope](https://www.solarsystemscope.com/textures/) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with adjustments to color and lighting in 3D.
- Io, Europa and Callisto maps come from [USGS, JPL and Caltech](https://space.jpl.nasa.gov/tmaps/jupiter.html).
- The Pluto mosaic comes from [NASA/JHUAPL/SwRI](https://science.nasa.gov/resource/pluto-global-color-map/).
- The [Ganymede map](https://commons.wikimedia.org/wiki/File:Ganymede_map_by_Askaniy.png) is by Askaniy Anpilogov, USGS, Björn Jónsson, NASA/JPL-Caltech/SwRI/MSSS and Brian Swift. The JPEG conversion is distributed under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
- The artistic star field was generated for this project.

See [public/licenses.txt](public/licenses.txt) for third-party library notices.

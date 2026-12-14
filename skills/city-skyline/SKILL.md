---
name: city-skyline
description: Draw an animated city skyline as flat SVG in looping parallax layers, animated with CSS, with an optional night mode. Use when asked to draw a skyline, a city backdrop or hero illustration, a landmark, bridge or hillside, or to add another city to an existing skyline.
---

# City skyline

A playbook for drawing a city as a line illustration that pans slowly behind a page: flat SVG,
three parallax layers, a seamless CSS loop, and an optional night version. It comes from drawing
San Francisco, New York, Los Angeles and Tokyo this way. Most of the work is corrections, not
drawing, so the checklists below matter more than any code.

## Work with the user, not ahead of them

- Iterate in small rounds. After each change, take a screenshot and show it. The user usually
  knows the city; their eye catches what yours won't.
- Ask for reference photos of any landmark they care about, or look them up yourself before
  drawing it. Drawing from memory is where most mistakes start.
- Build on a preview page or a hidden route first. Only put the skyline on the live page once the
  user signs off.
- Match the page's existing style: its line color, background and motion. The skyline sits behind
  text, so it should stay quiet. Respect `prefers-reduced-motion` by stopping all animation.

## 1. Plan before drawing

- **Draw flat, not isometric.** An isometric building shows two faces and a roof, so a row of
  towers turns into a field of boxes. Drawn flat, as an elevation, a city reads right away by its
  silhouette.
- **Pick a vantage point.** Use the classic view people know (San Francisco from the bay, New York
  from Brooklyn). Landmarks keep their real left-to-right order from that point.
- **Plan three layers.** Closer layers are darker and move faster.
  - **Far:** pale background. Hills, distant towers, houses on the hillsides.
  - **Mid:** the downtown core and its signature towers.
  - **Near:** water, shoreline, bridges, piers, boats, wildlife. This layer can be wider than the
    others so bridges get open water between them.
- **List the landmarks** and rank them by how recognizable their silhouette is when small and
  pale. For each, write down its signature feature (the thing a local would name it by) before you
  draw it.
- **Spread them out.** Space landmarks across the whole layer. If they bunch into one half, the
  empty half becomes dead time in every loop. Leave low stretches where short landmarks can stand
  clear of the towers behind them.
- **Iconic beats accurate.** Simplify each landmark to the feature people recognize, and move
  landmarks closer together than they really are if that's what it takes to show them.

## 2. The seamless loop

Each layer is one tile, drawn once and shown twice side by side. CSS slides the pair left by
exactly one tile and starts over. The second copy is then where the first began, so the restart is
invisible.

```svg
<svg viewBox="0 0 2400 420" class="sky-layer-wrap">
  <defs><g id="mid-tile"><!-- one tile of the mid layer --></g></defs>
  <g class="sky-layer mid">
    <use href="#mid-tile" x="0" />
    <use href="#mid-tile" x="2400" />
  </g>
</svg>
```

```css
.sky-layer { animation: sky-pan var(--pan) linear infinite; }
@keyframes sky-pan { to { transform: translateX(-50%); } }
.far  { --pan: 560s; }
.mid  { --pan: 320s; }
.near { --pan: 300s; }
@media (prefers-reduced-motion: reduce) { .sky-layer { animation: none; } }
```

- Drawing the tile once and reusing it with `<use>` halves the markup compared with drawing it
  twice. Skylines get large fast, so check page weight as you go.
- Scale each layer's duration with its tile width so layers keep a steady on-screen speed.
- Anything generated along the tile (blocks of buildings, trees, waves) should start at 0 and run
  a little past the tile's width, so there's no gap at the seam.

## 3. Drawing landmarks

- **Silhouette first, detail second.** Get the outline right at small size, then add one layer of
  texture (floor bands, ribs, a window grid). If a shape isn't recognizable as a pale silhouette,
  more detail won't save it.
- **Draw the signature feature literally.** Salesforce Tower has straight sides that curve in near
  the top and end in a narrow flat crown, not a rounded tip. The Chrysler Building's crown is one
  tapering shape banded by nested arches, not a stack of arches on a box. The Brooklyn Bridge has
  pointed stone arches.
- **Break the flat rule only when a shape needs it.** Seen straight on, the Flatiron is just a
  narrow tower. Drawing it in slight perspective is what makes it the Flatiron.
- **Give each bridge its own structure.** Suspension, self-anchored and truss bridges look
  different side-on. Don't reskin one bridge as another. Keep the real order of spans and islands.
- **Write each landmark as a small function** that takes its x position (and a base y if it sits
  on a hill), with a comment saying what makes it recognizable.

### The floating checklist

The most common mistake is a part that floats. Before showing any landmark, check that every part
touches what it sits on:

- Spires and antennas start inside the roof or dome, not just above it.
- Each tier or crown stands on the one below, with no gaps between arches.
- Cables end at the tower leg they hang from, not at the tower's centerline.
- Bridge decks run into the shore, and anchorages are buried in the land. Draw more than you can
  see: let the deck continue into the hill and the towers continue below the waterline, then let
  the land and water cover them.
- Buildings and trees on a hill sit at the hill's real height at their x. Compute it from the hill
  outline instead of guessing.
- A tower standing in trees goes between a back row and a front row of trees, so its base is
  hidden.

## 4. Draw order is depth

In SVG, whatever is drawn later is in front. Get the order wrong and lines cut through shapes.

- Water fill, then waves, then the shoreline line, then everything standing in the water.
- Anything that goes under water (a dolphin mid-arc, a whale's body) is drawn before the water
  fill, so the water hides it. Splashes and spouts go after.
- Land that a bridge runs into is drawn after the bridge.
- Draw trees from back to front. Give each tree its own outline and merge only the ones that stand
  close together. One merged shape reads as a blob; two shades of green read as messy.

## 5. Variety

- Seed every random generator, so each render is identical. Server rendering, screenshots and
  before/after comparisons all depend on it.
- Repetition reads as a grid, or worse, a spreadsheet. Vary widths, heights, gaps, roof shapes and
  row counts. Let rows of houses on a hillside go ragged, and cover the slopes, not just the ridge.
- Mix tree sizes from small shrubs to large canopies, weighted toward small.
- Small local touches sell a city cheaply: water towers in New York, Victorians in San Francisco,
  ferries, tugboats, a plane towing a banner.
- Moving traffic on bridges is worth it, and it can follow real rules: trains only on the bridges
  that carry them, trucks off the bridges that ban them.

## 6. Night mode

- **Drive colors from CSS custom properties.** Every skyline rule reads a variable with the day
  color as the fallback, e.g. `fill: var(--night-mid-fill, #ebe5da)`. The night theme only
  redefines the variables. Selectors from the page root, like `html.dark .mid .building`, can't
  reach inside a `<use>` copy, so half the skyline would stay in daylight.
- **Pick the night palette on the real page.** Try a few dark backgrounds behind the actual
  drawing. Deep navy read as sky where near-black and charcoal didn't.
- **Light each landmark the way it's actually lit.** Look up a night photo: floodlit towers, LED
  crowns, lights along bridge cables, red aviation beacons, lit windows.
- **Don't paint glow over a landmark.** A glowing shape on top flattens it into a blob. Put the
  glow underneath and redraw the detail lines on top.
- **Floodlight fades with height.** A flat tint reads as a recolored building. Use a vertical
  gradient, brightest at the base.
- **Keep blinking slow,** well under three flashes a second, and stop it under reduced motion.
- **Memorials aren't decoration.** Ask the user before adding one or deciding when it shows.
- **Check that day mode didn't change:** every night-only element is hidden, and each layer
  renders the same as before.

## 7. Verify before calling it done

- **Each layer end to end, alone.** Hide the other layers and step the layer across its full
  width. Look for empty stretches, bunching and floating parts.
- **The seam.** Shift each layer to its tile boundary and check nothing jumps or gaps.
- **Real sizes.** A wide desktop, a laptop and a phone (around 390 px wide): no horizontal
  overflow, the text in front stays readable, and tall spires don't collide with the page's own
  elements. Fade the top of the skyline if they do.
- **Moving parts.** Freeze animations and step through them. Planes and boats should be fully off
  screen at the start and end of their loop, including with negative delays.
- **Shared code.** When you refactor something several cities use, compare their rendered markup
  before and after. Screenshots vary by a few pixel levels and can't prove nothing changed.

## Known pitfalls

- CSS `scale` is applied before `transform`, so scaling an animated element also scales its motion
  path. Size moving things with width and height instead.
- A polygon whose outline crosses itself fills as two triangles and lets the background show
  through. For mirrored shapes, walk down one side and back up the other.
- Styles that target elements through the layer's wrapper don't apply inside a `<use>` copy, which
  then renders with default black fills. Target the tile group itself or use custom properties.
- Anything animated inside a tile (blinking lights, traffic) has to pause and resume in the `<use>`
  copy too, or the copies drift apart and the loop visibly jumps.
- Changing a running CSS animation's duration makes it jump. To change speed, set the animation's
  `playbackRate` from JavaScript instead.
- SVG patterns and gradients defined inside a `display: none` element don't paint. Put shared
  definitions in a zero-size SVG instead of a hidden one.
- To compare renders, turn animation off with `animation: none`. Pausing with
  `document.getAnimations()` misses the `<use>` copies.

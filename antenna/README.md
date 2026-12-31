# Plane tracking antenna

A small directional antenna on a shelf learns where to point to hear passing planes best. Its brain is
200 spiking neurons. The simulation is written in [Blood](https://github.com/anomalyco/blood) and runs
live in a web page through WebAssembly. It is a package of its own, separate from the food seeker.

## Run it

Needs Blood 0.0.28, Clang 16+, `wasm-ld` and Python 3. Run these in this folder.

```sh
./build.sh                       # then open build/plane-tracker.html
blood test --release
blood build tracker.main -o tracker
./tracker learner 1 10 0 40      # kind, antennas, hours, room, planes an hour
```

## How it works

- **Sky.** Planes cross within 60 km in straight lines. A processor picks the nearest and tells the
  brain its bearing, as spikes.
- **Room.** Seen from above, a rectangle with a window, walls that weaken and reflect the signal, and a
  building across the street. Every path is traced with its own length at 1090 MHz, so paths add up or
  cancel out as the plane moves.
- **Brain.** 72 bearing neurons, 72 heading neurons, 16 inhibitory neurons and 40 that hold the expected
  score. A thought lasts 250 ms. The heading neurons settle on one direction and the antenna turns there.
- **Learning.** The antenna listens for 2.5 seconds. The score is how much stronger its signal is than
  a fixed antenna's beside it. Dopamine is the score minus the expected score, and it strengthens or
  weakens the synapses that made the choice (reward-modulated Hebbian learning).
- **Restlessness.** Random pushes make the brain try other headings. They shrink for directions it knows
  well, and return everywhere when scores stay far below what it expects, as after a move.

## Results

Signal gained over the fixed antenna, in dB, averaged over 20 random rooms with about 40 planes an hour.
Hard looks are those where the calculated direction is typically 3 dB or more below the best one.

| | All looks | Hard looks (11%) |
|---|---|---|
| Brain after 20 to 24 hours | 4.6 | 3.9 |
| Calculated direction, with a perfect compass | 4.5 | 0.7 |
| Best direction | 5.3 | |
| Untrained brain | -2.6 | -2.0 |
| Dopamine with a random sign | -2.4 | -2.0 |

- **Overall it's a tie.** The brain did better in 8 of the 20 rooms. It gains where reflections mislead
  the calculation and loses a little elsewhere, because its aim is less exact. In an open field it ends
  0.2 dB behind.
- **Rooms on the page.** In one run each, over hours 9 and 10, it led by 1.1 dB with the south window and
  0.2 dB with the east window. The learning settings were tuned on these two and four random rooms, not on
  the 20 above.
- **Learning time.** It comes within 0.5 dB of the calculated direction in about 4 hours with 40 planes an
  hour, 9 hours with 6, and 30 hours with 1.5.
- **After a move** to another room, turned another way, it takes about 6 hours.

## What is assumed

- From published sources: planes send up to 6.2 messages a second at 51 to 57 dBm
  ([ITU-R M.2413](https://www.itu.int/dms_pub/itu-r/opb/rep/R-REP-M.2413-2017-PDF-E.pdf)). A 48 cm Yagi
  for 1090 MHz has a beam of 39 to 46 degrees
  ([datasheet](https://www.k-po.com/files/uploads/product-downloads/136922/SY-1090-6-SY-1090-10-Datasheet.pdf)),
  so a shorter one is taken as 50 degrees and 9 dBi.
- Guesses: how much walls weaken and reflect, how much clutter scatters, and how the building outside
  behaves. How often the brain can win depends on these, so a real room could differ.
- Left out: elevation, furniture and people moving, lost messages, and motor wear.

## Files

`room.blood` is the radio side, `brain.blood` the network and its learning rule, `sky.blood` the planes and
the device, `web.blood` what the page calls, `main.blood` the command line, and `viewer/index.html` the page.

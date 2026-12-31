# Shortwave explorer

A wall map that listens to ham radio. Its brain of 200 spiking neurons chooses which shortwave band to
try, and predicts which parts of the world it will hear there. The simulation is written in
[Blood](https://github.com/anomalyco/blood) and runs live in a web page through WebAssembly. It is a
package of its own, separate from the food seeker and the antenna.

## Run it

Needs Blood 0.0.28, Clang 16+, `wasm-ld` and Python 3. Run these in this folder.

```sh
./build.sh                       # then open build/shortwave-explorer.html
blood test --release
blood build explorer.main -o explorer
./explorer learner 1 60 0 67     # kind, explorers, days, place, sunspots
```

## How it works

- **World.** 147 towns in 32 regions stand for the operators around them. Every 15 minutes each town may
  be on each band, depending on the local time, and is heard if its signal is strong enough to decode.
- **Brain.** 12 clock neurons and 32 echo neurons (which regions were just heard) drive 30 band neurons,
  5 per band, that compete until one band wins. 72 neurons fire where a time of day meets a band, and
  together with the echoes they drive 32 region neurons. A region neuron's firing rate is how sure the
  brain is of hearing that region. 14 neurons hold the expected score, and 8 inhibit. A thought lasts 300 ms.
- **Score.** Each region heard scores its distance in units of 5000 km, less if it was heard within the
  last hour or so.
- **Learning the band.** Dopamine is the score minus the expected score. It strengthens or weakens the
  synapses that made the choice (reward-modulated Hebbian learning).
- **Learning the regions.** Each region neuron finds out whether its region was heard, and its synapses
  shift to make it more right. This is error-driven, not dopamine.
- A synapse can be positive or negative here, which real neurons would need two for.

## Results

Score over days 41 to 60 from 1 January, as a share of the ideal, which knows the exact chances. Averages of 6
explorers whose seeds weren't used for tuning. Settings were tuned on the US West Coast and England.

| | US West Coast | US East Coast | England | Sydney |
|---|---|---|---|---|
| Brain | 96% | 95% | 95% | 88% |
| Forecast from average conditions | 98% | 98% | 96% | 95% |
| Rule of thumb: 20 m by day, 40 m at night | 92% | 96% | 95% | 79% |
| Random band | 75% | 75% | 77% | 72% |

- **It nearly matches the forecast, without beating it.** The forecast is a strong rival: it uses the same
  formulas as the simulated world, and misses only the weather, household noise and antenna.
- **It follows the seasons.** Over a full year on the US West Coast (2 explorers) the brain scored 96%, the forecast 97%
  and the rule of thumb 83%. From May to August the rule falls to 71% and the brain stays at 96%.
- **Regions.** On the US West Coast it foresees 85% of the regions it hears, and 75% of the regions it
  expects are heard. Its predictions improve on each region's average by 27%, where knowing the exact
  chances would give 42%.
- **Learning time.** About 90% of the ideal within 5 days and 96% after 10 to 15.
- **After a move** from the US West Coast to England it drops to 84% and is back to about 90% within 25
  days, but not yet at the 95% of a brain that started there.
- **Without learning** it scores like a random choice. With the sign of dopamine scrambled it scores the same or worse.

## What is assumed

- **Highest usable frequency:** the MINIMUF method, with the sunspot term of
  [MINIMUF-85](https://apps.dtic.mil/sti/tr/pdf/ADA178305.pdf). That report gives a typical error of 4 MHz. How the layer
  charges and drains through the day was written from memory of the original program and not checked
  against its listing.
- **Losses above that frequency, at ground reflections and otherwise unexplained:**
  [ITU-R P.533-7](https://www.itu.int/dms_pubrec/itu-r/rec/p/R-REC-P.533-7-200102-S!!PDF-E.pdf).
- **Daylight absorption:** the older formula used in programs such as VOACAP, also from memory.
- **Noise:** residential level of ITU-R P.372, as quoted in [this review](https://arxiv.org/pdf/2609.05811).
  FT8 decodes down to about [-21 dB](https://en.wikipedia.org/wiki/FT8).
- **Sun:** 67 sunspots, [NASA's December 2026 forecast](https://www.nasa.gov/wp-content/uploads/2026/12/dec2026ssn-prd.txt)
  for January 2027. It isn't converted to the older scale these formulas were made for.
- **Guesses:** how busy each band and hour is, how much conditions vary from day to day, how often storms
  come and what they do, loss near the poles, the noise in the house, and the wire's directions.
- Left out: signals going the long way round, sporadic E, and how a real receiver behaves.
- It hasn't been compared with real reception records.

## Files

`places.blood` lists the towns, `radio.blood` is the signal model, `brain.blood` the network and its learning
rules, `listener.blood` the world, the device and its rivals, `web.blood` what the page calls, `main.blood`
the command line, and `viewer/index.html` the page. The page's map outline comes from Natural Earth by way of
[world-atlas](https://github.com/topojson/world-atlas).

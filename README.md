# Spiking food seeker

A creature with 30 spiking neurons learns to steer toward food. The simulation is written in
[Blood](https://github.com/anomalyco/blood) and runs live in a web page through WebAssembly.

## Run it

Needs Blood 0.0.28, Clang 16+, `wasm-ld` and Python 3.

```sh
./build.sh                       # then open build/food-seeker.html
blood test --release
blood build spike.main -o spike
./spike learner 12 20            # kind, creatures, rounds
```

## How it works

- **Body.** Two antennae smell the food. Two motors push it, and the faster side turns it away from
  that side. This link from motors to movement is fixed.
- **Network.** 20 smell neurons (10 left, 10 right) connect to 10 motor neurons (5 left, 5 right)
  through 200 synapses that start out nearly equal. The two motor sides inhibit each other.
- **Learning.** Reward-modulated STDP. A smell spike just before a motor spike marks the synapse for
  about half a second. Dopamine then strengthens or weakens the marked synapses. Dopamine is how much
  faster the smell is growing than expected, plus a burst on eating. A neuron's synapses compete, so
  one grows at the expense of the others.
- **What it finds.** Left smell must drive the right motor and right smell the left one.

## Results

Food found per simulated minute, averaged over 12 creatures.

| Kind | Minute 1 | Minutes 11 to 20 |
|---|---|---|
| `untrained`: learning off | 1.4 | 1.1 |
| `scrambled`: dopamine with a random sign | 1.4 | 2.3 |
| `food-only`: dopamine only on eating | 1.2 | 1.7 |
| `learner` | 2.9 | 16.8 |
| `wired`: crossed by hand, no learning | 16.3 | 17.0 |

`swapped` exchanges the antennae halfway through. After 10 rounds the score falls from 17 to about 0,
and it is back to 16 ten rounds later.

## Files

`brain.blood` is the network and its learning rule, `world.blood` the creature and its food,
`web.blood` what the page calls, `main.blood` the command line, and `viewer/index.html` the page.

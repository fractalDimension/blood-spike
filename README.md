# Spiking food seeker

A creature with a layered brain of spiking neurons learns to steer toward food. The simulation is written in
[Blood](https://github.com/anomalyco/blood) and runs live in a web page through WebAssembly.

## Run it

Needs Blood 0.0.28, Clang 16+, `wasm-ld` and Python 3.

```sh
./build.sh                       # then open build/food-seeker.html
blood test --release
blood build spike.main -o spike
./spike learner 12 20 2          # kind, creatures, rounds, hidden layers
```

## How it works

- **Body.** Two antennae smell the food. Two motors push it, and the faster side turns it away from
  that side. This link from motors to movement is fixed.
- **Network.** 20 smell neurons (10 left, 10 right), then zero, one or two hidden layers (16 and 12
  neurons), then 10 motor neurons (5 left, 5 right). Each layer connects to all of the next. The
  largest brain has 58 neurons and 632 synapses. The two motor sides inhibit each other, and so do
  the neurons within a hidden layer.
- **Learning.** Reward-modulated STDP in every layer. A spike just before the next neuron's spike
  marks the synapse for about half a second. Dopamine then strengthens or weakens the marked
  synapses. Dopamine is how much faster the smell is growing than expected, plus a burst on eating.
  Every layer hears the same dopamine; there is no backpropagation.
- **Hidden layers.** Synapses onto hidden neurons also learn from spike timing alone, and compete
  both for their source and for their target. That makes hidden neurons specialise in one smell side.
- **What it finds.** Left smell must end up driving the right motor and right smell the left one.

## Results

Food found per simulated minute over minutes 11 to 20, averaged over 12 creatures.

| Kind | No hidden layer | One | Two |
|---|---|---|---|
| `untrained`: learning off | 1.1 | 1.0 | 0.9 |
| `scrambled`: dopamine with a random sign | 1.3 | 1.2 | 1.6 |
| `frozen`: synapses onto hidden neurons don't learn | same as learner | 1.1 | 0.9 |
| `learner` | 16.4 | 17.6 | 18.3 |
| `wired`: by hand, no learning | 17.1 | 17.6 | 18.3 |

This task doesn't need hidden layers: the simplest brain does nearly as well. The `frozen` row shows
that when there are hidden layers, they have to learn too.

`swapped` exchanges the antennae halfway through. The score falls to about 0. With 30 rounds, it is
back near its old level about 11 rounds after the swap with no hidden layer, and about 8 or 9 with one or two.
`food-only` rewards only eating.

## Files

`brain.blood` is the network and its learning rule, `world.blood` the creature and its food,
`web.blood` what the page calls, `main.blood` the command line, and `viewer/index.html` the page.

## Also here

[`antenna/`](antenna/README.md): a 200-neuron brain that learns where to point an antenna to hear passing planes.

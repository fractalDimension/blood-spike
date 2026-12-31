# Spiking food seeker

A creature with a layered brain of spiking neurons learns to find food, to handle hunger and poison,
and to remember where a smell came from. The simulation is written in [Blood](https://github.com/anomalyco/blood) and runs live in a
web page through WebAssembly.

## Run it

Needs Blood 0.0.28, Clang 16+, `wasm-ld` and Python 3.

```sh
./build.sh                         # then open build/food-seeker.html
blood test --release
blood build spike.main -o spike
./spike hunger learner 12 30 1     # task, kind, creatures, rounds, hidden layers
```

## Tasks

- **`food`**: food is always good.
- **`hunger`**: food is good when hungry, but for 5 seconds after a meal the creature is full and
  eating makes it sick. Poison is always bad. So the same food smell has to turn it one way when
  hungry and the other way when full.
- **`memory`**: a smell comes from the left or right for 0.6 seconds and disappears. The creature is
  held still for 2 seconds and senses nothing. Then it is let go, and has 5 seconds to go to the side
  the smell came from. Nothing outside its brain says which side that was.

## How it works

- **Body.** Two antennae smell food and poison. Two motors push it, and the faster side turns it away
  from that side. This link from motors to movement is fixed.
- **Network.** Sense neurons, then zero, one or two hidden layers, then 10 motor neurons (5 left,
  5 right). Each layer connects to all of the next. `food` has 20 sense neurons for left and right
  smell. `hunger` has 48: left and right food, left and right poison, hungry, and full. The two motor
  sides inhibit each other, and so do the neurons within a hidden layer.
- **Loops.** In `memory`, the 24 neurons of the hidden layer also connect back onto each other, through
  slower synapses. Those learn too. Neurons that fire together join up, so a smell sets off a group
  that keeps itself firing after the smell has gone.
- **Learning.** Reward-modulated STDP in every layer. A spike just before the next neuron's spike
  marks the synapse for about half a second. Dopamine then strengthens or weakens the marked
  synapses. Dopamine is how much better things are getting than expected (closer to food when hungry,
  further from it when full, further from nearby poison), plus a burst for a good meal and a dip for
  a bad one. In `memory` it comes only at the end of a trial, and depends on whether the trial went
  better than usual. Every layer hears the same dopamine; there is no backpropagation.
- **Competition.** Synapses compete both for their source and for their target. That makes hidden
  neurons specialise and keeps the creature from drifting into circles. Synapses onto the first
  hidden layer also learn from spike timing alone, and in `food` so do those onto the second.

## Results

Score per simulated minute over the last 10 minutes, averaged over 12 creatures. `food` ran for 20
minutes and counts food found. `hunger` ran for 30 and counts good meals minus bad ones.

| Kind | food, 0 hidden | 1 | 2 | hunger, 0 hidden | 1 | 2 |
|---|---|---|---|---|---|---|
| `untrained`: learning off | 1.0 | 1.1 | 0.8 | -0.9 | -0.4 | -0.1 |
| `scrambled`: dopamine with a random sign | 3.1 | 3.6 | 3.4 | -0.8 | 0.0 | 0.0 |
| `frozen`: synapses onto hidden neurons don't learn | as learner | 1.7 | 0.9 | as learner | 0.4 | 0.0 |
| `learner` | 16.8 | 17.6 | 18.3 | 0.8 | 2.3 | 1.7 |
| `wired`: by hand, no learning | 17.0 | 17.9 | 18.4 | -3.2 | 4.2 | 4.1 |

- `food` doesn't need a hidden layer. `hunger` does: without one, no neuron can combine a smell with
  hunger. The hand wiring for that case always goes for food, so it overeats.
- Learners master the hunger switch but only partly learn to avoid poison, which is most of the gap to
  the hand wiring. Single creatures vary a lot.
- One hidden layer learns `hunger` better than two. With two, the dopamine signal has to credit
  neurons that are further from the motors.

`swapped` exchanges the antennae halfway through. In `food` the score falls to 0 and is back near its
old level about 11 minutes later with no hidden layer, and about 8 or 9 with one or two.
`meals-only` gives dopamine only on eating.

`memory` ran for 20 minutes with one hidden layer. The score is the percentage of trials that were
right, over the last 10 minutes, for 12 creatures that weren't used for tuning. A creature that
doesn't reach either side in time counts as wrong, so guessing scores a little under 50.

| Kind | Right |
|---|---|
| `untrained` | 50% |
| `scrambled` | 47% |
| `no-loops`: learns, but has no loops | 46% |
| `learner` | 99% |
| `cut`: loops cut after 10 minutes of learning | 47%, from 99% |
| `wired` | 100% |

## Files

`brain.blood` is the network and its learning rule, `task.blood` the tasks and their brains,
`world.blood` the creature and its surroundings, `trial.blood` the memory task, `web.blood` what the page calls, `main.blood` the
command line, and `viewer/index.html` the page.

## Also here

[`antenna/`](antenna/README.md): a 200-neuron brain that learns where to point an antenna to hear passing planes.

[`shortwave/`](shortwave/README.md): a 200-neuron brain that learns which shortwave band to listen to, and which parts of the world it will hear.

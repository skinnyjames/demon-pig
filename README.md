# demon-pig maps

This is the repo for a production-grade maps project developed on linux that aims to be used on a pinephone

The project is being livestreamed from start to finish using [hokusai-pocket](https://github.com/skinnyjames/hokusai-pocket).

Feel free to follow along and join future streams.

## Goals

To make a maps app with address search that can give turn by turn directions

## Streams

* Chapter 1: https://www.youtube.com/watch?v=xiKuCj628Lg
  * Setup project and dependencies
  * Create a map
  * Plug into geoffrey geocoder and plot points
  * Rebuild the hokusai-pocket binary with mruby-dbus and get GeoClue location
  * Plug into valhalla routing server to get route coordinates and plot a route on the map

## Run it too!

You'll need to be on x86-64 linux with systemd and have the [prerequisites](https://skinnyjames.github.io/hokusai-pocket/getting_started.html#building-from-source) to build hokusai-pocket

1. `hokusai-pocket @rebuild`
2. `./bin/hokusai-pocket install`
3. `./bin/hokusai-pocket run:target=app.rb`


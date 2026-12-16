// seeded-random.js - takes the place of Math.random inside the bundle (build-assets.sh, esbuild --define and --inject).
// The quantizer of the library starts its clusters at random places, so one logo gave slightly different colours every
// time. With a fixed start (Park-Miller generator) the same picture always gives the same suggestions.
const START = 48271;
const MODULUS = 2147483647;
let state = START;

export function ptlRandom() {
   state = (state * 48271) % MODULUS;
   return (state - 1) / (MODULUS - 1);
}

export function restartRandom() {
   state = START;
}

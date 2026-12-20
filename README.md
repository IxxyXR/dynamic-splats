# Dynamic Splats

Flux is a browser experiment in procedural Gaussian splatting, animated surfaces and view-dependent colour. It uses PlayCanvas 2.25.0 and WebGPU. No captured splat data is required.

## Live demo

[Open Flux on GitHub Pages](https://ixxyxr.github.io/dynamic-splats/). Each push to main triggers a production build and deployment through GitHub Actions.

## Run locally

Use Node.js 22.12+ and a WebGPU-capable browser such as Chrome or Edge. From the directory where you want both checkouts, run

```sh
git clone --depth 1 --branch v2.25.0 https://github.com/playcanvas/engine.git engine
git clone https://github.com/IxxyXR/dynamic-splats.git
cd dynamic-splats
npm ci
npm run dev
```

Open http://localhost:5177. Vite imports the tagged PlayCanvas source directly from the sibling engine directory. No engine build is needed. For static hosting, run `npm run build` and serve the contents of `dist` at the site root over HTTPS.

With the dev server running and Chrome installed, run `npm test` for a headless check of warp controls.

## Explore

1. **Prism CD** opens with an animated saddle and automatic orbit. Drag to take over the camera and scroll to zoom. Switching shapes keeps the current animation state and amount. Drag Warp amount to hold a shape, then press Warp to resume oscillation.
2. **Shape & noise** offers ripple, cylinder, sphere, saddle and twist. Coherent displacement bends the local surface. Random scatter moves individual splats. Set noise speed to zero to freeze displacement, or set the amount to zero to remove it.
3. **SH** rotates the optical frame independently. Freeze warp and SH, set noise to zero and orbit the camera to isolate the view-dependent colour. Set SH strength to zero to compare with the base colour.
4. **Iridescent shoal** animates colour on a stationary ribbon. **Braided torus** demonstrates procedural motion without spherical harmonics.

## Rendering

The app uploads seeds once for up to one million splats. WGSL generates attributes in the PlayCanvas work buffer pass before GPU sorting. The FPS readout measures frame cadence.

The disc shader evaluates sectoral spherical harmonics of degrees 2, 4, 8 and 16 in a local frame derived from the deformed surface. Its rainbow is an artistic approximation of diffraction. The shoal uses rotated zonal harmonics through degree three. Both evaluate the functions analytically without storing per-splat coefficient arrays.

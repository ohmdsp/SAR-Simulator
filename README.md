# SAR-Simulator

MATLAB code for simulating a spotlight-mode synthetic aperture radar (SAR)
collection of point targets, monostatic or bistatic, and forming the image.
It can be used to work through the simulations in the textbook
*Spotlight-Mode Synthetic Aperture Radar: A Signal Processing Approach*
by Jakowatz et al.

![Phase history and image of the two circle targets](two_circles.png)

![Point targets shaped like a fighter jet, and their images](jet.png)

## Quick start

These run without prompts and need only base MATLAB (they also run in Octave):

```matlab
two_circle_examples   % monostatic, FFT, layover, moving target, bistatic
jet_example           % fighter jet, with and without Taylor weighting
```

The scripts leave the images in the workspace. To view one:

```matlab
imagesc(g, g, 20*log10(abs(mono)/max(abs(mono(:)))), [-50 0]); axis xy image; colormap gray
```

- `sar_collect.m` makes the phase history. The transmitter and receiver paths can differ.
- `sar_backproject.m` forms the image by convolution backprojection, monostatic or bistatic.
- `make_jet_targets.m` writes `tgtfile_jet.txt`. Edit it to change the jet.

## Interactive simulator

**Step 0:** Build the mex file with `mex gcbp_sub.c`. In MATLAB R2018a or later,
use the separate complex API, `mex -R2017b gcbp_sub.c`.

**Step 1:** Pick a config file, `config.txt`, `config_circle.txt`, or `config_jet.txt`.
Change the paths in it to match your computer. The lines are explained in
`config_explain.txt`.

**Step 2:** Edit the target file if you like. Each line is one point:
`real imag x y z dx dy dz`, where the first two are the complex amplitude,
`x y z` is the position (m), and `dx dy dz` is the motion per pulse (m).

**Step 3:** Edit the platform path at the top of `sar_simulator.m` if you like,
then run it and follow the prompts. `pathgen_curved.m` makes a curved path.

This version forms monostatic images. Use `sar_backproject.m` for bistatic.

## License

MIT

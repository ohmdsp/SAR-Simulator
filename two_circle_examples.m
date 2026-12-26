%TWO_CIRCLE_EXAMPLES  Spotlight SAR examples with the two circle targets.
%   Runs without prompts in MATLAB or Octave. After D. Ohm's SAR-Simulator
%   and Jakowatz et al., Spotlight-Mode Synthetic Aperture Radar.

p.fo = 10e9;  p.B = 4.015e8;  p.fdot = 1e12;  p.fs = 1e6;
p.d = 150;    p.noise = 0.001; p.c = 3e8;
prf = 163.5;  np = 400;  vx = 500;
tgt = load('tgtfile_circle.txt');

% ---- Straight-line path, 30 km range, 30 degree grazing angle -----------
s  = (0:np-1).'/prf;
Tx = [-613 + vx*s, -25980*ones(np,1), 15000*ones(np,1)];
g  = -51.2:0.2:51;  [X, Y] = meshgrid(g, g);
f  = -2:0.02:2;     [Xf, Yf] = meshgrid(f, f);

dth = 2*atan(vx*(np-1)/prf/2/norm([25980 15000]));
fprintf('Aperture angle       %.2f degrees\n', dth*180/pi);
fprintf('Slant range res      %.3f m\n', p.c/(2*400e6));
fprintf('Ground range res     %.3f m\n', p.c/(2*400e6)/cosd(30));
fprintf('Cross-range res      %.3f m\n', p.c/p.fo/(2*dth));

% ---- 1. Monostatic image ------------------------------------------------
ph   = sar_collect(Tx, Tx, tgt, p);
mono = sar_backproject(ph, Tx, Tx, X, Y, 0, p);
one  = [1 0 0 0 0 0 0 0];
q    = p;  q.noise = 0;
psf  = sar_backproject(sar_collect(Tx, Tx, one, q), Tx, Tx, Xf, Yf, 0, q);

% ---- 2. No polar reformatting, just a 2-D FFT ----------------------------
fft2d = fftshift(fft2(ph.', 1024, 1024));

% ---- 3. Layover: raise the inner circle by 10 m --------------------------
hi = tgt;  in = abs(hypot(tgt(:,3), tgt(:,4)) - 10) < 0.1;  hi(in,5) = 10;
lay = sar_backproject(sar_collect(Tx, Tx, hi, p), Tx, Tx, X, Y, 0, p);

% ---- 4. Moving target: the point at (10, 0) moves away at 0.3 m/s --------
mv = tgt;  m = tgt(:,3) == 10 & tgt(:,4) == 0;  mv(m,7) = 0.3/prf;
mov = sar_backproject(sar_collect(Tx, Tx, mv, p), Tx, Tx, X, Y, 0, p);

% ---- 5. Bistatic: receiver path rotated 60 degrees around the scene ------
a  = 60*pi/180;  Rx = Tx*[cos(a) sin(a) 0; -sin(a) cos(a) 0; 0 0 1];
bi   = sar_backproject(sar_collect(Tx, Rx, tgt, p), Tx, Rx, X, Y, 0, p);
bpsf = sar_backproject(sar_collect(Tx, Rx, one, q), Tx, Rx, Xf, Yf, 0, q);

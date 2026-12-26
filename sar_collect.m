function [ph, U, p] = sar_collect(Tx, Rx, tgt, p)
%SAR_COLLECT  Deramped spotlight phase history for point targets.
%   ph = sar_collect(Tx, Rx, tgt, p) returns one column per pulse.
%   Tx, Rx  pulses-by-3 antenna positions (m). Use Tx = Rx for monostatic.
%   tgt     one target per row: [real imag x y z dx dy dz], where dx dy dz
%           is the motion per pulse (m). Same layout as the tgtfile files.
%   p       fo (Hz), B (Hz), fdot (Hz/s), fs (Hz), d (m), noise, c (m/s)
%   U       spatial frequency of each sample, (2/c)*2*pi*f (rad/m)
T  = p.B/p.fdot - 2*p.d/p.c;                 % pulse interval valid for all targets
n  = fix(p.fs*T);
t  = ((0:n-1).' - n/2)/p.fs;                 % time from the scene center return
np = size(Tx,1);  ph = zeros(n, np);
ro = vecnorm_(Tx) + vecnorm_(Rx);            % two-way range to scene center
for k = 1:size(tgt,1)
    pos = tgt(k,3:5) + (0:np-1).'*tgt(k,6:8);
    tau = (vecnorm_(Tx - pos) + vecnorm_(Rx - pos) - ro).'/p.c;
    ph  = ph + (tgt(k,1) + 1i*tgt(k,2)) * ...
        exp(-1i*2*pi*(p.fo + p.fdot*t).*tau + 1i*pi*p.fdot*tau.^2);
end
ph = ph + p.noise*(randn(n,np) + 1i*randn(n,np));
U  = 4*pi/p.c*(p.fo + p.fdot*t);
end

function r = vecnorm_(x)
r = sqrt(sum(x.^2, 2));
end

%JET_EXAMPLE  Spotlight SAR image of the fighter jet point targets.
%   Same radar and flight path as two_circle_examples.m. Run
%   make_jet_targets.m first to change the jet.

p.fo = 10e9;  p.B = 4.015e8;  p.fdot = 1e12;  p.fs = 1e6;
p.d = 150;    p.noise = 0.001; p.c = 3e8;
np = 400;     s = (0:np-1).'/163.5;
Tx = [-613 + 500*s, -25980*ones(np,1), 15000*ones(np,1)];
jet = load('tgtfile_jet.txt');
[Xj, Yj] = meshgrid(-12:0.06:12, -12:0.06:12);

ph  = sar_collect(Tx, Tx, jet, p);
raw = sar_backproject(ph, Tx, Tx, Xj, Yj, 0, p);             % no weighting

% Taylor weighting, -35 dB sidelobes, nbar = 5
[n, m] = size(ph);  nb = 5;
A  = acosh(10^(35/20))/pi;  s2 = nb^2/(A^2 + (nb-0.5)^2);
F = zeros(1, nb-1);
for k = 1:nb-1
    j = 1:nb-1;  o = j(j ~= k);
    F(k) = (-1)^(k+1)*prod(1 - k^2./(s2*(A^2 + (j-0.5).^2)))/(2*prod(1 - k^2./o.^2));
end
wt  = @(n) 1 + 2*cos(2*pi*((0:n-1).' - (n-1)/2)/n*(1:nb-1))*F.';
wtd = sar_backproject(ph.*(wt(n)*wt(m).'), Tx, Tx, Xj, Yj, 0, p);

function img = sar_backproject(ph, Tx, Rx, x, y, z, p)
%SAR_BACKPROJECT  Convolution backprojection onto the points x, y, z.
%   Works for monostatic (Tx = Rx) and bistatic collections, because each
%   pixel uses its own transmitter-to-pixel-to-receiver range.
[n, np] = size(ph);
t   = ((0:n-1).' - n/2)/p.fs;
nc  = 16*2^nextpow2(n);                      % oversampled range profile
du  = p.c*p.fs/(2*p.fdot*nc);                % range sample spacing (m)
u   = ((0:nc-1).' - nc/2)*du;
rvp = exp(-1i*4*pi*p.fdot*u.^2/p.c^2);       % deskew
ph  = ph.*(1 + p.fdot*t/p.fo);               % |U| filter
z   = z + zeros(size(x));  img = zeros(size(x));
for k = 1:np
    buf = zeros(nc,1);
    buf(1:n/2) = ph(n/2+1:n,k);  buf(nc-n/2+1:nc) = ph(1:n/2,k);
    q  = fftshift(ifft(buf)).*rvp;
    ro = norm(Tx(k,:)) + norm(Rx(k,:));
    r  = sqrt((Tx(k,1)-x).^2 + (Tx(k,2)-y).^2 + (Tx(k,3)-z).^2) + ...
         sqrt((Rx(k,1)-x).^2 + (Rx(k,2)-y).^2 + (Rx(k,3)-z).^2);
    v  = (r - ro)/2;
    s  = v/du + nc/2 + 1;  i0 = floor(s);  w = s - i0;   % linear interpolation
    ok = i0 >= 1 & i0 < nc;  i0(~ok) = 1;
    img = img + ok.*((1-w).*reshape(q(i0),size(x)) + w.*reshape(q(i0+1),size(x))) ...
          .*exp(1i*4*pi*p.fo*v/p.c);
end
img = img/np;
end

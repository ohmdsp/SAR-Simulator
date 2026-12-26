%MAKE_JET_TARGETS  Write tgtfile_jet.txt, a generic parked twin-tail fighter.
%   The jet is about 15 m long with a 10 m wingspan. Points are spaced about
%   0.5 m apart along its edges, with stronger points at the inlets, cockpit,
%   and nozzles. It is a made-up shape, not a model of a real aircraft.
%   File layout per line: real imag x y z dx dy dz

heading = 35;            % nose direction, degrees from +x
step    = 0.5;           % spacing along the edges (m)

% Edges of the left half: x forward, y left, z up (m), and amplitude
E = {[7.5 0 1.8; 5 0.7 1.8; 2.5 1 1.8; 1.5 1.6 1.8],            1.0   % nose, forebody
     [1.5 1.6 1.8; -2.5 5 1.7; -4 5 1.7; -4 1.7 1.8],           1.0   % wing
     [-4 1.7 1.8; -4.8 1.7 1.8],                                1.0   % aft body
     [-4.8 1.7 1.8; -6.8 3.6 1.7; -7.8 3.6 1.7; -7.2 1.4 1.8],  1.0   % horizontal tail
     [-4.2 1.4 2.2; -6.2 2.0 4.6; -7 2.0 4.6; -6.6 1.4 2.2],    1.0}; % vertical tail
strong = [1.7 1.3 1.5 3; -7.3 0.6 1.8 3];                      % inlet, nozzle

T = zeros(0,4);
for k = 1:size(E,1)
    v = E{k,1};
    for m = 1:size(v,1)-1
        n = max(1, round(norm(v(m+1,:) - v(m,:))/step));
        w = (0:n-1).'/n;                         % leaves out the shared corner
        T = [T; (1-w)*v(m,:) + w*v(m+1,:), E{k,2}*ones(n,1)]; %#ok<AGROW>
    end
end
T = [T; strong];
R = T;  R(:,2) = -R(:,2);  R = R(T(:,2) > 0, :);  % mirror for the right half
T = [T; R; 4.5 0 2.6 2; 3.8 0 2.8 2; 3.1 0 2.6 2];              % cockpit

% Turn to the heading, and give each point its own phase
a  = heading*pi/180;  k = (1:size(T,1)).';
xy = T(:,1:2)*[cos(a) sin(a); -sin(a) cos(a)];
ph = 2*pi*mod(k.^2*(sqrt(5)-1)/2, 1);
out = [T(:,4).*cos(ph), T(:,4).*sin(ph), xy, T(:,3), zeros(numel(k),3)];
fid = fopen('tgtfile_jet.txt', 'w');
fprintf(fid, '%8.4f %8.4f %8.3f %8.3f %6.3f %g %g %g\n', out.');
fclose(fid);
fprintf('Wrote %d points to tgtfile_jet.txt\n', size(out,1));

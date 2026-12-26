function [pathg] = pathgen_curved(vx,vy,vz,prf,tmax,x0,y0,z0)
% Filename:         pathgen.m
% Author:           ohmdsp
% This function creates an ascii file containing triplets of points (x,y,z)
% describing a curved path for transmitter positions or receiver positions
% in 3-dimensional space. The number of triplets generated depends on the 
% input parameters. This program is used to create a transmitter path 
% and/or a receiver path for use by the bistatic synthetic target 
% generator program phgen.m. 
% 
% Constant velocity motion is assumed!
%
% vx = x-velocity of platform (m/sec).
% vy = y-velocity of platform (m/sec).
% vz = z-velocity of platform (m/sec).
% prf = pulse (xmit or receive) repitition frequency (Hz).
% tmax = maximum time extent of path (sec).
% x0 = initial x-position of path (m).
% y0 = initial y-position of path (m).
% z0 = initial z-position of path (m).

%==========================================================================
%==========================================================================

zdev = input('Enter maximum vertical(z) deviation from straight path at center of aperture (in meters), (use 0 for straight path):');
       
nmax = fix(prf*tmax);   % maximum number of pulses transmitted/recieved
xmax = vx*tmax;         % distance in x,y,z dimensions platform transmitted/recieved
ymax = vy*tmax;         
zmax = vz*tmax;
dt = 1.0/prf;           % Period of pulses (time between pulses)

t0 = 0;		            % start time
t1 = tmax/2;	        % aperture mid time
t2 = tmax;		        % end time
z1 = z0+vz*t1+zdev;	    % z at aperture mid point
z2 = z0+vz*t2;		    % z at aperture end time

disp(['The total number of path triplets (x,y,z) to be computed is ', int2str(nmax)])
disp(['The total distances (in meters) traveled in x,y,z are [', int2str([xmax,ymax,zmax]),']'])

td0=(t0-t1)*(t0-t2);
td1=(t1-t0)*(t1-t2);
td2=(t2-t0)*(t2-t1);

count = zeros(1,nmax);
x = zeros(1,nmax);
y = zeros(1,nmax);
z = zeros(1,nmax);
bnk = zeros(1,nmax);
for i = 1:nmax
    count(i) = i;
    t = dt*(i-1);
    x(i) = x0+vx.*t;
    y(i) = y0+vy.*t;
    tt0 = (t-t1)*(t-t2)/td0;
    tt1 = (t-t0)*(t-t2)/td1;
    tt2 = (t-t0)*(t-t1)/td2;
    z(i) = z0*tt0+z1*tt1+z2*tt2; 
    bnk(i) = 0.0;  
end  
pathg = [count' x',y',z' bnk'];

%-Draw Geometry
sx = [0 x0./1000];sy = [0 y0./1000];sz = [0 z0./1000];
ex = [0 x(end)./1000];ey = [0 y(end)./1000];ez = [0 z(end)./1000];
plot3(sx',sy',sz','k');hold on;
plot3(ex,ey,ez,'k')
plot3(x./1000,y./1000,z./1000,'bo');box on;grid on
xlabel('x-dir (km)');ylabel('y-dir (km)');zlabel('Elevation (km)')
plot3(0,0,0,'ko');
hold off

%-Save path file
choice = input('Do you want to save this flight path? (1--YES,0--NO): ');
if choice ==1
    disp('Choose a directory to save path file');
    pathname = uigetdir;
    file_name = input('Input file name for saved path file (ascii - use single quotes):  ');
    file_name_ascii = [pathname '/' file_name '.txt'];
    save(file_name_ascii,'pathg','-ascii');  
else
end






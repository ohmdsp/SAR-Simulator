% Script - SAR Simulator
% Filename:         sar_simulator.m
% Author:           ohmdsp
% This script is used to initialize and call the functions for simulating a
% synthetic aperture radar collection. Simulations are based on theory 
% presented in the book SPotlight-Mode Synthetic Aperture Radar: A SIgnal 
% Processing Approach by Jakowatz, et al.    
%==========================================================================
%==========================================================================
close all;clc

% Input values for radar platform path generator. Adjust collector position
% and velocity parameters as desired. The prf and collect duration can also
% be adjusted. Uncomment npass and elevsp to setup volumetric collection.
npass = 1;  %input(['Input the number of passes for this volumetric collection: ']);
elevsp = 1; %input(['Input elevation spacing between passes: '])

vx = 500;           % x-velocity of platform (m/sec)
vy = 0;             % y-velocity of platform (m/sec)
vz = 0;             % z-velocity of platform (m/sec)
prf = 163.5;        % pulse (xmit or recieve) repitition frequency (Hz).
tmax = 2.45;         % maximum time extent of path (sec)
x0 = -613;          % initial x-position of path (m) 
y0 = -25980;        % initial y-position of path (m)
z0 = 15000;         % initial z-position of path (m)

for i = 1:npass
    z0 = z0 + (i-1)*elevsp;
    [pathg] = pathgen(vx,vy,vz,prf,tmax,x0,y0,z0);          % Path Generator 
    %[pathg] = pathgen_curved(vx,vy,vz,prf,tmax,x0,y0,z0);  % Curved Path Generator
    disp(' ');
    
    %-Phase History Generator
    [phd, num_samples, num_pulses] = phgen;                
end

%-Convolution Back Projection image formation routine
for i = 1:npass
   image = gcbp_work(num_samples, num_pulses);      
end

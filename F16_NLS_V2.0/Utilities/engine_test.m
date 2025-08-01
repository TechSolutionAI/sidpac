function [thrust,Fx,Fy,Fz,Mx,My,Mz,xp] = engine_test(pow,alt,mach,c,ix,xmin,xmax,npts)
%
%  ENGINE_TEST  Interrogates the engine model for a nonlinear aircraft simulation.  
%
%  Usage: [thrust,Fx,Fy,Fz,Mx,My,Mz,xp] = engine_test(pow,alt,mach,c,ix,xmin,xmax,npts);
%
%  Description:
%
%    Interrogates the engine model for a nonlinear aircraft 
%    simulation with name specified in the input data structure c.  
%    The computed forces and moments are plotted versus
%    an input variable selected by index ix.  The input variable
%    varies over the range [xmin,xmax].    
%
%  Input:
%    
%     pow = engine power level, percent.
%     alt = altitude, ft.
%    mach = Mach number.
%       c = c.c(1) through c.c(9) = inertia constants.
%           c.mass  = aircraft mass, slugs.
%           c.xcg   = longitudinal CG location,
%                     distance normalized by the MAC.
%           c.xcgr  = reference longitudinal CG location,
%                     distance normalized by the MAC.
%           c.heng  = angular momentum for rotating mass
%                     of the propulsion system.
%           c.sarea = wing reference area, ft2.
%           c.bspan = wing span, ft.
%           c.cbar  = wing MAC, ft.
%           c.lim   = array of hard limits for the controls.
%
%      ix = running variable index:
%           = 1  for  pow
%           = 2  for  alt
%           = 3  for  mach
%
%    xmin = minimum value of the variable selected by ix.
%    xmax = maximum value of the variable selected by ix.
%    npts = number of data points in the interval [xmin,xmax] (optional, default = 100).  
%
%  Output:
%
%    thrust = engine thrust, lbf.
%        Fx = x body-axis component of thrust, lbf.
%        Fy = y body-axis component of thrust, lbf.
%        Fz = z body-axis component of thrust, lbf.
%        Mx = rolling moment due to thrust, lbf.
%        My = pitching moment due to thrust, lbf.
%        Mz = yawing moment due to thrust, lbf.
%        xp = input variable with values in the range [xmin, xmax].  
%

%
%    Calls:
%      ac_setup.m
%      ac_engine.m
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%      09 Jan 2007 - Created and debugged, EAM.
%
%  Copyright (C) Eugene A. Morelli
%
%  This software and/or technical data carry no warranty 
%  of any kind, either expressed, implied, or statutory. 
%
%  Please email bug reports or suggestions for improvements to:
%
%      e.a.morelli@nasa.gov
%
if nargin < 8 || isempty(npts)
  npts=100;
else
  npts=max(1,min(npts,10000));
end
%
%  Initialize the aircraft model.
%
eval([c.ac,'_setup;']);
if xmax < xmin
  error('Value of xmax must be greater than xmin')
end
%
%  The x vector contains the values for the 
%  variable that is changing.
%
dx=(xmax-xmin)/(npts-1);
xp=[xmin:dx:xmax]';
%
%  Assemble the inputs for the aerodynamic model.
%
x=ones(npts,1)*[pow,alt,mach];
%
%  Assign the changing values to the correct input.
%
x(:,ix)=xp;
%
%  Compute the outputs.
%
thrust=zeros(npts,1);
Fx=zeros(npts,1);
Fy=zeros(npts,1);
Fz=zeros(npts,1);
Mx=zeros(npts,1);
My=zeros(npts,1);
Mz=zeros(npts,1);
for j=1:npts,
  [thrust(j),Fx(j),Fy(j),Fz(j),Mx(j),My(j),Mz(j)]...
    =eval([c.ac,'_engine(x(j,1),x(j,2),x(j,3));']);
end
%
%  Plot the results.
%
xlab={'pow  (percent)';'alt  (ft)';'mach  '};
subplot(3,1,1),plot(x(:,ix),Fx),grid on,ylabel('Fx'),
subplot(3,1,2),plot(x(:,ix),Fy),grid on,ylabel('Fy'),
subplot(3,1,3),plot(x(:,ix),Fz),grid on,ylabel('Fz'),
xlabel(xlab{ix}),
fprintf('\n\n Force plots \n\n\n'),
fprintf(' Press any key to continue ... '),pause,
subplot(3,1,1),plot(x(:,ix),Mx),grid on,ylabel('Mx'),
subplot(3,1,2),plot(x(:,ix),My),grid on,ylabel('My'),
subplot(3,1,3),plot(x(:,ix),Mz),grid on,ylabel('Mz'),
xlabel(xlab{ix}),
fprintf('\n\n\n Moment plots \n\n'),
return

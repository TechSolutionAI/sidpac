function [CX,CY,CZ,C1,Cm,Cn,CD,CL,xp] = aero_test(x,u,c,ix,xmin,xmax,npts,lplot)
%
%  AERO_TEST  Interrogates the aerodynamic model for a nonlinear aircraft simulation.  
%
%  Usage: [CX,CY,CZ,C1,Cm,Cn,CD,CL,xp] = aero_test(x,u,c,ix,xmin,xmax,npts,lplot);
%
%  Description:
%
%    Interrogates the aerodynamic model for a nonlinear aircraft 
%    simulation with name specified in the input data structure c.  
%    The computed force and moment coefficients are plotted versus
%    an input variable selected by index ix.  The input variable
%    varies over the range [xmin,xmax].  
%
%  Input:
%    
%      x = state vector.
%          State vector elements are:
%            x(1)  = true airspeed, vt  (ft/s) 
%            x(2)  = sideslip angle, beta  (rad)
%            x(3)  = angle of attack, alpha  (rad) 
%            x(4)  = roll rate, p (rad/s)
%            x(5)  = pitch rate, q (rad/s)
%            x(6)  = yaw rate, r  (rad/s)
%            x(7)  = roll angle, phi  (rad)
%            x(8)  = pitch angle, the  (rad)
%            x(9)  = yaw angle, psi  (rad)
%            x(10) = xe  (ft)
%            x(11) = ye  (ft)
%            x(12) = h   (ft)  
%            x(13) = pow (percent, 0 <= pow <= 100)
%
%      u = control vector.
%          Control vector elements are:
%            u(1) = throttle input, thtl  (fraction of full power, 0 <= thtl <= 1.0)
%            u(2) = stabilator input, stab  (deg)
%            u(3) = aileron input, ail  (deg)
%            u(4) = rudder input, rdr  (deg)
%                   and so on if there are more controls
%
%      c = c.c(1) through c.c(9) = inertia constants.
%            c.mass  = aircraft mass, slugs.
%            c.xcg   = longitudinal CG location,
%                      distance normalized by the MAC.
%            c.xcgr  = reference longitudinal CG location,
%                      distance normalized by the MAC.
%            c.heng  = angular momentum for rotating mass
%                      of the propulsion system.
%            c.sarea = wing reference area, ft2.
%            c.bspan = wing span, ft.
%            c.cbar  = wing MAC, ft.
%            c.lim   = array of hard limits for the controls.
%
%     ix = running variable index:
%          = 1  for  vt
%          = 2  for  beta
%          = 3  for  alpha
%          = 4  for  p
%          = 5  for  q
%          = 6  for  r
%          = 7  for  mach
%          = 8  for  u(1)
%          = 9  for  u(2)
%          = 10 for  u(3)
%          = 11 for  u(4)
%          and so on if there are more controls
%
%   xmin = minimum value of the variable selected by ix.
%   xmax = maximum value of the variable selected by ix.
%   npts = number of data points in the interval [xmin,xmax] (optional, default = 100).  
%  lplot = plot flag (optional):
%          = 0 for no plots 
%          = 1 for plots (default)
%
%  Output:
%
%     CX = body axis x force coefficient.
%     CY = body axis y force coefficient.
%     CZ = body axis z force coefficient.
%     C1 = rolling moment coefficient.
%     Cm = pitching moment coefficient.
%     Cn = yawing moment coefficient.
%     CD = drag force coefficient.
%     CL = lift force coefficient.
%     xp = input variable with values in the range [xmin, xmax].  
%

%
%    Calls:
%      ac_setup.m
%      atm.m
%      ac_aero.m
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 Jan 2007 - Created and debugged, EAM.
%      23 Feb 2007 - Corrected state numbering error, EAM.
%      03 May 2009 - Added plot option, EAM.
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
if nargin < 8 || isempty(lplot)
  lplot=1;
end
if nargin < 7 || isempty(npts)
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
%  The xp vector contains the values for the 
%  variable that is changing.
%
dx=(xmax-xmin)/(npts-1);
xp=[xmin:dx:xmax]';
%
%  Assemble the inputs for the aerodynamic model.
%
vt=x(1);
beta=x(2);
alpha=x(3);
p=x(4);
q=x(5);
r=x(6);
alt=x(12);
[mach,qbar,rho,sos] = atm(vt,alt);
xu=ones(npts,1)*[vt,beta,alpha,p,q,r,mach,u'];
%
%  Assign the changing values to the correct input.
%
xu(:,ix)=xp;
%
%  Need alpha and beta in degrees for the ac_aero.m code. 
%
xu(:,2)=xu(:,2)*180/pi;
xu(:,3)=xu(:,3)*180/pi;
%
%  Compute the outputs.
%
CX=zeros(npts,1);
CY=zeros(npts,1);
CZ=zeros(npts,1);
C1=zeros(npts,1);
Cm=zeros(npts,1);
Cn=zeros(npts,1);
CL=zeros(npts,1);
CD=zeros(npts,1);
for j=1:npts,
  [CX(j),CY(j),CZ(j),C1(j),Cm(j),Cn(j),CD(j),CL(j)]...
    =eval([c.ac,'_aero(xu(j,1),xu(j,3),xu(j,2),xu(j,4),xu(j,5),xu(j,6),xu(j,7),xu(j,[7+1:7+nc])'',c);']);
end
%
%  Plot the results.
%
if lplot==1
  xlab={'vt  (ft/s)';'beta  (deg)';'alpha  (deg)';'p  (rad/s)';'q  (rad/s)';'r  (rad/s)';'mach  ';'thtl  ';'stab  (deg)';'ail  (deg)';'rdr  (deg)'};
  subplot(3,1,1),plot(xu(:,ix),CD),grid on,ylabel('CD'),
  subplot(3,1,2),plot(xu(:,ix),CL),grid on,ylabel('CL'),
  subplot(3,1,3),plot(xu(:,ix),Cm),grid on,ylabel('Cm'),
  xlabel(xlab{ix}),
  fprintf('\n\n Longitudinal plots \n\n\n'),
  fprintf(' Press any key to continue ... '),pause,
  subplot(3,1,1),plot(xu(:,ix),CY),grid on,ylabel('CY'),
  subplot(3,1,2),plot(xu(:,ix),C1),grid on,ylabel('C1'),
  subplot(3,1,3),plot(xu(:,ix),Cn),grid on,ylabel('Cn'),
  xlabel(xlab{ix}),
  fprintf('\n\n\n Lateral plots \n\n'),
end
return

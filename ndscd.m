function p = ndscd(A,B,c,lonflg)
%
%  NDSCD  Computes nondimensional stability and control derivatives from linear system matrices.
%
%  Usage: p = ndscd(A,B,c,lonflg);
%
%  Description:
%
%    Computes nondimensional stability and control derivatives 
%    from linear dynamic state space matrices for either 
%    second-order short-period approximation longitudinal dynamics 
%    or fourth-order lateral dynamics. 
%
%  Inputs:
%
%       A = stability matrix
%       B = control matrix
%       c = c.c(1) through c.c(9) = inertia constants.
%           c.c vector elements are:
%             c(1) = ((iyy-izz)*izz - ixz^2)/gam    ;    gam=ixx*izz-ixz^2
%             c(2) = (ixx-iyy+izz)*ixz/gam
%             c(3) = izz/gam
%             c(4) = ixz/gam
%             c(5) = (izz-ixx)/iyy
%             c(6) = ixz/iyy
%             c(7) = 1.0/iyy
%             c(8) = (ixx*(ixx-iyy) + ixz^2)/gam
%             c(9) = ixx/gam
%           c.mass  = aircraft mass, slugs.
%           c.xcg   = longitudinal c.g. location,
%                     distance normalized by the m.a.c.
%           c.xcgr  = reference longitudinal c.g. location,
%                     distance normalized by the m.a.c.
%           c.heng  = angular momentum for rotating mass
%                     of the propulsion system.
%           c.sarea = wing reference area, ft2.
%           c.bspan = wing span, ft.
%           c.cbar  = wing m.a.c., ft.
%           c.lim   = array of hard limits for the controls.
%           c.ac    = name of the aircraft.
%           c.xfree = vector indicating free states for trim:
%                     = 1 for free state
%                     = 0 for fixed state
%           c.xinit = initial state vector for trim, 
%                     including fixed state values.
%           c.ufree = vector indicating free controls for trim:
%                     = 1 for free control
%                     = 0 for fixed control
%           c.uinit = initial control vector for trim, 
%                     including fixed control values.
%           c.gam   = flight path angle at trim, deg.
%           c.trate = turn rate at trim, deg/s.
%           c.x0    = initial state vector.
%           c.u0    = initial control vector.
%  lonflg = dynamics flag (optional):
%           = 1 for longitudinal (default).
%           = 0 for lateral. 
%
%  Output:
%
%       p = nondimensional stability and control derivative vector:
%           = [CLa, CLq, CLde, Cma, Cmq, Cmde] for lonflg=1
%           = [CYb, CYp, CYr, CYda, CYdr, ... 
%              C1b, C1p, C1r, C1da, C1dr, ...
%              Cnb, Cnp, Cnr, Cnda, Cndr] for lonflg=0
%

%
%    Calls:
%      atm.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      30 Oct 2012 - Created and debugged, EAM.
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
if nargin<4 || isempty(lonflg)
  lonflg=1;
end
if lonflg~=0 && lonflg~=1
  lonflg=1;
end
%
%  Atmosphere characteristics.
%
[mach,qbar,rho,sos,temp] = atm(c.x0(1),c.x0(12));
%
%  Second-order short-period approximation longitudinal dynamics
%  nondimensional stability and control derivative calculations.
%
if lonflg==1
  p=zeros(6,1);
%
%  Lift force derivatives.
%
  k1=qbar*c.sarea/(c.mass*c.x0(1));
  k2=k1*c.cbar/(2*c.x0(1));
  p(1)=-A(1,1)/k1;
  p(2)=(1-A(1,2))/k2;
  p(3)=-B(1)/k1;
%
%  Pitching moment derivatives.
%
  k3=qbar*c.sarea*c.cbar*c.c(7);
  k4=k3*c.cbar/(2*c.x0(1));
  p(4)=A(2,1)/k3;
  p(5)=A(2,2)/k4;
  p(6)=B(2)/k3;
%
%  Show the results.
%
  fprintf('\n\nShort-period nondimensional derivatives: \n\n');
%
  fprintf(' CLa  = %9.4f \n', p(1));
  fprintf(' CLq  = %9.4f \n', p(2));
  fprintf(' CLde = %9.4f \n', p(3));
%
  fprintf('\n Cma  = %9.4f \n', p(4));
  fprintf(' Cmq  = %9.4f \n', p(5));
  fprintf(' Cmde = %9.4f \n\n', p(6));
end
%
%  Fourth-order lateral dynamics 
%  nondimensional stability and control derivative calculations.
%
if lonflg==0
  p=zeros(15,1);
  k1=qbar*c.sarea/(c.mass*c.x0(1));
  k2=k1*c.bspan/(2*c.x0(1));
  p(1)=A(1,1)/k1;
  p(2)=(A(1,2)-sin(c.x0(3)))/k2;
  p(3)=(A(1,3)+cos(c.x0(3)))/k2;
  p(4)=B(1,1)/k1;
  p(5)=B(1,2)/k1;
%
  k3=qbar*c.sarea*c.bspan;
  k4=k3*c.bspan/(2*c.x0(1));
  Ixz=c.c(6)/c.c(7);
  gam=Ixz/c.c(4);
  Izz=c.c(3)*gam;
  Ixx=c.c(9)*gam;
%
%  Not accounting for coupling - incorrect method.  
%
%   p(6)=Ixx*A(2,1)/k3;
%   p(7)=Ixx*A(2,2)/k4;
%   p(8)=Ixx*A(2,3)/k4;
%   p(9)=Ixx*B(2,1)/k3;
%   p(10)=Ixx*B(2,2)/k3;
%
%  Accounting for coupling - correct method.  
%
  p(6)=(Ixx*A(2,1)-Ixz*A(3,1))/k3;
  p(7)=(Ixx*A(2,2)-Ixz*A(3,2))/k4;
  p(8)=(Ixx*A(2,3)-Ixz*A(3,3))/k4;
  p(9)=(Ixx*B(2,1)-Ixz*B(3,1))/k3;
  p(10)=(Ixx*B(2,2)-Ixz*B(3,2))/k3;
%
%  Not accounting for coupling - incorrect method.  
%
%   p(11)=Izz*A(3,1)/k3;
%   p(12)=Izz*A(3,2)/k4;
%   p(13)=Izz*A(3,3)/k4;
%   p(14)=Izz*B(3,1)/k3;
%   p(15)=Izz*B(3,2)/k3;
%
%  Accounting for coupling - correct method.  
%
  p(11)=(Izz*A(3,1)-Ixz*A(2,1))/k3;
  p(12)=(Izz*A(3,2)-Ixz*A(2,2))/k4;
  p(13)=(Izz*A(3,3)-Ixz*A(2,3))/k4;
  p(14)=(Izz*B(3,1)-Ixz*B(2,1))/k3;
  p(15)=(Izz*B(3,2)-Ixz*B(2,2))/k3;
%
%  Show the results.
%
  fprintf('\n\nLateral nondimensional derivatives: \n\n');
%
  fprintf(' CYb  = %9.4f \n', p(1));
  fprintf(' CYp  = %9.4f \n', p(2));
  fprintf(' CYr  = %9.4f \n', p(3));
  fprintf(' CYda = %9.4f \n', p(4));
  fprintf(' CYdr = %9.4f \n', p(5));
%
  fprintf('\n C1b  = %9.4f \n', p(6));
  fprintf(' C1p  = %9.4f \n', p(7));
  fprintf(' C1r  = %9.4f \n', p(8));
  fprintf(' C1da = %9.4f \n', p(9));
  fprintf(' C1dr = %9.4f \n', p(10));
%
  fprintf('\n Cnb  = %9.4f \n', p(11));
  fprintf(' Cnp  = %9.4f \n', p(12));
  fprintf(' Cnr  = %9.4f \n', p(13));
  fprintf(' Cnda = %9.4f \n', p(14));
  fprintf(' Cndr = %9.4f \n\n', p(15));
end
return

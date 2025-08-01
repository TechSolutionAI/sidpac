function trm = trim_eqs(p,c)
%
%  TRIM_EQS  Computes values of the trim equations.
%
%  Usage:  trm = trim_eqs(p,c);
%
%  Description:
%
%    Computes the values of the trim equations, 
%    which include selected nonlinear state equation 
%    derivatives, along with rate of climb (ROC) and 
%    coordinated level turn constraints.  
%
%  Inputs:
%
%    p = parameter vector with elements comprised of the missing
%        information from the state and control vectors.
%
%    c = c.c(1) through c.c(9) = inertia constants.
%        c.mass  = aircraft mass, slugs.
%        c.xcg   = longitudinal CG location,
%                  distance normalized by the MAC.
%        c.xcgr  = reference longitudinal CG location,
%                  distance normalized by the MAC.
%        c.heng  = angular momentum for rotating mass
%                  of the propulsion system.
%        c.sarea = wing reference area, ft2.
%        c.bspan = wing span, ft.
%        c.cbar  = wing MAC, ft.
%        c.lim   = array of hard limits for the controls.
%        c.ac    = name of the aircraft.
%        c.xfree = vector indicating free states for trim:
%                  = 1 for free state
%                  = 0 for fixed state
%        c.xinit = initial state vector for trim, 
%                  including fixed state values.
%        c.ufree = vector indicating free controls for trim:
%                  = 1 for free control
%                  = 0 for fixed control
%        c.uinit = initial control vector for trim, 
%                  including fixed control values.
%        c.gam   = flight path angle at trim, deg.
%        c.trate = turn rate at trim, deg/s.
%
%  Outputs:
%
%     trm = vector of trim equation values:
%             trm(1)  = xd(1)
%             trm(2)  = xd(2)
%             trm(3)  = xd(3)
%             trm(4)  = xd(4)
%             trm(5)  = xd(5)
%             trm(6)  = xd(6)
%             trm(7)  = xd(7)
%             trm(8)  = xd(8)
%             trm(9)  = xd(10) turn constraint solved for zero.
%             trm(10) = ROC contraint solved for zero.
%

%
%    Calls:
%      ac_deq.m
%      ac_tgear.m, e.g. f16_tgear.m or f4_tgear.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Nov 2006 - Created and debugged, EAM.
%      21 Feb 2013 - Upgraded the turn constraint equations, EAM.
%      29 Jul 2015 - Added option to remove ROC constraint, EAM.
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
g=32.174;
d2r=pi/180;
trm=zeros(8,1);
%
%  Assign elements of the x and u vectors for trimming.
%
x=c.xinit;
ns=length(x);
u=c.uinit;
nc=length(u);
np=0;
for i=1:ns,
  if c.xfree(i)==1
    np=np+1;
    x(i)=p(np);
  end
end
for i=1:nc,
  if c.ufree(i)==1
    np=np+1;
    u(i)=p(np);
  end
end
%
%  Set engine power state equal to the power command  (bypass engine lag).
%
x(13)=eval([c.ac,'_tgear(u(1));']);
%
%  Compute state derivatives.
%
xd=ac_deq(u,x,c);
trm(1:6)=xd(1:6);
%
%  Turn constraint equations.  
%
%  Constraint including turn coordination:
%
% G=c.trate*d2r*x(1)/g;
% trm(7)=sin(x(7))-G*cos(x(2))*(sin(x(3))*tan(x(8))+cos(x(3))*cos(x(7)));
%
%  Constraints using rotational kinematic equations:
%
%  xd(7) = phi_dot = 0
%  xd(8) = the_dot = 0
%  xd(9) = psi_dot = c.trate*d2r
%
trm(7)=x(4) + tan(x(8))*(x(5)*sin(x(7)) + x(6)*cos(x(7)));
trm(8)=x(5)*cos(x(7)) - x(6)*sin(x(7));
trm(9)=c.trate*d2r - (x(5)*sin(x(7)) + x(6)*cos(x(7)))/cos(x(8));
%
%  ROC constraint equation.
%
%  Allow flight path angle to be chosen freely (without constraint)
%  if c.gamfree exists and c.gamfree=1.  This is useful for trim in gliding flight. 
%
if isfield(c,'gamfree') && c.gamfree==1
  trm(10)=0;
else
  a=cos(x(3))*cos(x(2));b=sin(x(7))*sin(x(2))+cos(x(7))*sin(x(3))*cos(x(2));
  sgam=sin(c.gam*d2r);
  trm(10)=sgam - a*sin(x(8)) + b*cos(x(8));
end
%
%  More complicated but equivalent expression from Stevens and Lewis. 
%
% s2gam=sgam*sgam;
% trm(10)=tan(x(8))-(a*b+sgam*sqrt(a^2.-s2gam+b^2.))/(a^2.-s2gam);
%
return

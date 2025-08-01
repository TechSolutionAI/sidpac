function [y,x] = ac_sim(u,t,x0,c)
%
%  AC_SIM  Batch nonlinear aircraft simulation. 
%
%  Usage: [y,x] = ac_sim(u,t,x0,c);
%
%  Description:
%
%    Computes the state and output vector time histories 
%    for nonlinear simulation of an aircraft named ac.  
%
%  Input:
%    
%    u = input vector = [ thtl  (0 <= thtl <= 1.0)
%                         stab  (deg)
%                          ail  (deg)
%                          rdr  (deg) ];  (possibly additional controls)
%    t = time vector. 
%   x0 = state vector initial condition.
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
%        c.ac    = name of the aircraft, e.g. 'f16'.
%
%  Output:
%
%     y = output vector time history = [x, ax (g), ay (g), az (g), 
%                                       pdot (rps2), qdot (rps2), rdot (rps2), thrust (lbf)].
%     x = state vector = [    vt (ft/s)
%                           beta (rad)
%                          alpha (rad)
%                           prad (rad/s)
%                           qrad (rad/s)
%                           rrad (rad/s)
%                            phi (rad)
%                            the (rad)
%                            psi (rad)
%                            xe  (ft)
%                            ye  (ft)
%                             h  (ft)  
%                            pow (percent, 0 <= pow <= 100) ];
%

%
%    Calls:
%      ac_setup.m, e.g. f16_setup.m or f4_setup.m
%      cvec.m
%      ac_deq.m
%      euler_limit.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      17 Jun 1995 - Created and debugged, EAM.
%      20 Nov 2006 - Modified to a generic form that works 
%                    for many different aircraft, EAM.
%      05 Sep 2008 - Added Euler angle limiting, EAM.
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

%
%  Check input dimensions.
%
[npts,ni]=size(u);
if npts~=length(t)
  error('Length of u and t not compatible')
end
if length(x0) < 13
  error('Missing x0 vector elements')
end
%
%  Aircraft name.
%
ac=c.ac;
%
%  Aircraft data.
%
eval([ac,'_setup;']);
%
%  Integration must be done here if 
%  accelerations and thrust are to be outputs.
%
accel=zeros(npts,6);
thrust=zeros(npts,1);
dt=t(2)-t(1);
n=length(x0);
x=zeros(npts,n);
[x0(7),x0(8),x0(9)]=euler_limit(x0(7),x0(8),x0(9));
x(1,:)=cvec(x0)';
%
%  Compute state vector time history.  
%
%  Integration time decreases by approximately
%  a factor of two from rk4 to rk2, and ab3 is 
%  faster than rk2 by another factor of 2.  
%  However, the integration accuracy degrades
%  significantly using ab3 in many cases.  
%
%  iopt = integration method flag:
%         = 0 for ab3
%         = 1 for rk2
%         = 2 for rk4
%
iopt=1;
if iopt==0
%
%  Numerical integration - 3rd order Adams-Bashforth.
%
%  First two steps are second order Runge-Kutta
%  to start the third order Adams-Bashforth method.  
%
  xd1=zeros(n,1);
  xd2=zeros(n,1);
  xdp=zeros(n,3);
  for i=1:2,
    xi=x(i,:)';
    ui=u(i,:)';
    [xd1,acceli,thrusti]=ac_deq(ui,xi,c);
    accel(i,:)=acceli';
    thrust(i)=thrusti;
    if i==1
      xdp=xd1*ones(1,3);
    else
      xdp(:,[2:3])=xdp(:,[1:2]);
      xdp(:,1)=xd1;
    end
    xint=xi + dt*xd1/2;
    uint=(u(i,:)' + u(i+1,:)')/2;
    xd2=ac_deq(uint,xint,c);
    xint=xi + dt*xd2;
    [xint(7),xint(8),xint(9)]=euler_limit(xint(7),xint(8),xint(9));
    x(i+1,:)=xint';
  end
%
%  Now switch to third order Adams-Bashforth.  
%
  k=[23/12,-16/12,5/12]';
  for i=3:npts-1,
    xint=x(i,:)';
    uint=u(i,:)';
    xdp(:,[2:3])=xdp(:,[1:2]);
    [xdp(:,1),acceli,thrusti]=ac_deq(uint,xint,c);
    accel(i,:)=acceli';
    thrust(i)=thrusti;
    xint=xint + dt*xdp*k;
    [xint(7),xint(8),xint(9)]=euler_limit(xint(7),xint(8),xint(9));
    x(i+1,:)=xint';
  end
elseif iopt==1
%
%  Numerical integration - 2nd order Runge-Kutta.
%
  xd1=zeros(n,1);
  xd2=zeros(n,1);
  for i=1:npts-1,
    xi=x(i,:)';
    ui=u(i,:)';
    [xd1,acceli,thrusti]=ac_deq(ui,xi,c);
    accel(i,:)=acceli';
    thrust(i)=thrusti;
    xint=xi + dt*xd1/2;
    uint=(u(i,:)' + u(i+1,:)')/2;
    [xd2,acceli,thrusti]=ac_deq(uint,xint,c);
    xint=xi + dt*xd2;
    [xint(7),xint(8),xint(9)]=euler_limit(xint(7),xint(8),xint(9));
    x(i+1,:)=xint';
  end
else
%
%  Numerical integration - 4th order Runge-Kutta.
%
  xd1=zeros(n,1);
  xd2=zeros(n,1);
  xd3=zeros(n,1);
  xd4=zeros(n,1);
  for i=1:npts-1,
    xi=x(i,:)';
    ui=u(i,:)';
    [xd1,acceli,thrusti]=ac_deq(ui,xi,c);
    accel(i,:)=acceli';
    thrust(i)=thrusti;
    xint=xi + dt*xd1/2;
    uint=(u(i,:)' + u(i+1,:)')/2;
    xd2=ac_deq(uint,xint,c);
    xint=xi + dt*xd2/2;
    xd3=ac_deq(uint,xint,c);
    xint=xi + dt*xd3;
    uint=u(i+1,:)';
    xd4=ac_deq(uint,xint,c);
    xint=xi + dt*(xd1+2*xd2+2*xd3+xd4)/6;
    [xint(7),xint(8),xint(9)]=euler_limit(xint(7),xint(8),xint(9));
    x(i+1,:)=xint';
  end
end
[xd1,acceln,thrustn]=ac_deq(u(npts,:)',x(npts,:)',c);
accel(npts,:)=acceln';
thrust(npts)=thrustn;
%
%  Assemble the outputs.
%
y=[x,accel,thrust];
return

function [xd,accel,thrust,qbar,mach] = ac_deq(u,x,c)
%
%  AC_DEQ  Computes state derivatives for the nonlinear equations of motion.  
%
%  Usage: [xd,accel,thrust,qbar,mach] = ac_deq(u,x,c);
%
%  Description:
%
%    Computes the state derivatives for  
%    aircraft nonlinear equations of motion.
%
%  Input:
%    
%    u = input vector = [ thtl  (0 <= thtl <= 1.0)
%                         stab  (deg)
%                          ail  (deg)
%                          rdr  (deg) ];  (possibly additional controls)
%
%    x = state vector = [    vt (ft/s)
%                          beta (rad)
%                         alpha (rad)
%                          prad (rad/s)
%                          qrad (rad/s)
%                          rrad (rad/s)
%                           phi (rad)
%                           the (rad)
%                           psi (rad)
%                           xe  (ft)
%                           ye  (ft)
%                            h  (ft)  
%                           pow (percent, 0 <= pow <= 100) ];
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
%
%  Output:
%
%      xd = state vector time derivative.
%   accel = vector of acceleration outputs = [ax (g), ay (g), az (g), 
%                                             pdot (rps2), qdot (rps2), rdot (rps2)]'.
%  thrust = thrust (lbf).
%    qbar = dynamic pressure (psf).
%    mach = Mach number.
%

%
%    Calls:
%      atm.m
%      euler2q.m
%      ac_engine.m, e.g. f16_engine.m
%      ac_aero.m,   e.g. f16_aero.m 
%      ac_tgear.m,  e.g. f16_tgear.m 
%      ac_pdot.m,   e.g. f16_pdot.m 
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 May 1995 - Created and debugged, EAM.
%      17 Jul 2001 - Added independent variable limits, EAM.
%      18 Jul 2001 - Added accelerometer, Mach, and qbar outputs, EAM.
%      21 Jul 2001 - Added correction for theta singularity in kinematic equation, FRG.
%      20 Nov 2006 - Modified to a generic form that works 
%                    for many different aircraft, EAM.
%      05 Dec 2006 - Modified to include arbitrary thrust direction and line of action, EAM.
%      31 Aug 2008 - Incorporated quaternions to avoid gimbal lock, EAM.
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
xd=zeros(length(x),1);
accel=zeros(6,1);
%
%  Angular momentum for rotating mass 
%  of the propulsion system.
%
heng=c.heng;
%
%  Aircraft wing reference geometry.
%
sarea=c.sarea;
bspan=c.bspan;
cbar=c.cbar;
%
%  Aircraft name.
%
ac=c.ac;
%
%  Assign constants.
%
r2d=180/pi;
g=32.174;
%
%  Assign state and control variables.
%
vt=x(1);
beta=x(2);
betad=x(2)*r2d;
alpha=x(3);
alphad=x(3)*r2d;
prad=x(4); qrad=x(5); rrad=x(6);
phi=x(7);  the=x(8);  psi=x(9);
alt=x(12);
pow=x(13);
thtl=u(1);
%
%  Compute air data.
%
[mach,qbar]=atm(vt,alt);
%
%  Compute engine thrust components and moments due to thrust.
%
[thrust,Fx,Fy,Fz,Mx,My,Mz]=eval([ac,'_engine(pow,alt,mach);']);
%
%  Compute aerodynamic force and moment coefficients.
%
[CX,CY,CZ,C1,Cm,Cn]=eval([ac,'_aero(vt,alphad,betad,prad,qrad,rrad,mach,u,c);']);
%
%  Compute quantities used often in the state equations. 
%
cb=cos(beta);
ub=vt*cos(alpha)*cb;
vb=vt*sin(beta);
wb=vt*sin(alpha)*cb;
qs=qbar*sarea; qsb=qs*bspan;
%
%  Use Euler angles for the transformation matrix.  
%
% sph=sin(phi);  cph=cos(phi);
% sth=sin(the);  cth=cos(the);
% sps=sin(psi);  cps=cos(psi);
% bte=[cth*cps,sph*cps*sth-cph*sps,cph*sth*cps+sph*sps;...
%      cth*sps,sph*sps*sth+cph*cps,cph*sth*sps-sph*cps;...
%      -sth,sph*cth,cph*cth];
%
%  Use quaternions for the transformation matrix.
%
q=euler2q(phi,the,psi);
q0=q(1); qx=q(2); qy=q(3); qz=q(4);
bte=[qx*qx+q0*q0-qy*qy-qz*qz, 2*(qx*qy-qz*q0),         2*(qx*qz+qy*q0);...
     2*(qx*qy+qz*q0),         qy*qy+q0*q0-qx*qx-qz*qz, 2*(qy*qz-qx*q0);...
     2*(qx*qz-qy*q0),         2*(qy*qz+qx*q0)          (qz*qz+q0*q0-qx*qx-qy*qy)];
%
%  Translational acceleration.
%
accel(1)=(qs*CX + Fx)/(c.mass*g);
accel(2)=(qs*CY + Fy)/(c.mass*g);
accel(3)=(qs*CZ + Fz)/(c.mass*g);
%
%  Force equations.
%
udot=rrad*vb - qrad*wb + g*bte(3,1) + g*accel(1);
vdot=prad*wb - rrad*ub + g*bte(3,2) + g*accel(2);
wdot=qrad*ub - prad*vb + g*bte(3,3) + g*accel(3);
%
%  vt equation.
%
xd(1)=(ub*udot + vb*vdot + wb*wdot)/vt;
%
%  beta equation.
%
xd(2)=(vt*vdot - vb*xd(1))/(cb*vt*vt);
%
%  alpha equation.
%
xd(3)=(wdot*ub - wb*udot)/(ub*ub + wb*wb);
%
%  Moment equations.
%
%  p equation.
%
xd(4)=(c.c(2)*prad + c.c(1)*rrad - c.c(4)*heng)*qrad + qsb*(c.c(3)*C1 + c.c(4)*Cn) ...
      + c.c(3)*Mx + c.c(4)*Mz;
%
%  q equation.
%
xd(5)=(c.c(5)*prad + c.c(7)*heng)*rrad + c.c(6)*(rrad*rrad - prad*prad) + qs*cbar*c.c(7)*Cm ...
      + c.c(7)*My;
%
%  r equation.
%
xd(6)=(c.c(8)*prad - c.c(2)*rrad - c.c(9)*heng)*qrad + qsb*(c.c(4)*C1 + c.c(9)*Cn) ...
      + c.c(4)*Mx + c.c(9)*Mz;
%
%  psi equation.
%
% xd(9)=(sin(phi)*qrad + cos(phi)*rrad)/cos(the);
%
%  Rotational kinematic equations using quaternions.
%
%  Use quaternions to compute the derivative of heading angle, 
%  then use that result to compute the derivative of roll angle.  
%
qd=0.5*[-qx, -qy, -qz;...
         q0, -qz,  qy;...
         qz,  q0, -qx;...
        -qy,  qx,  q0]*[prad;qrad;rrad];
q0d=qd(1); qxd=qd(2); qyd=qd(3); qzd=qd(4);
%
%  psi equation.
%
%  Compute the heading angle derivative using quaternions.
%
xd(9)=2*(qxd*qy*( - qx*qx - qy*qy - qz*qz + q0*q0)...
         + qyd*qx*( qx*qx + qy*qy - qz*qz + q0*q0)...
         + qzd*q0*( qx*qx - qy*qy + qz*qz + q0*q0)...
         + q0d*qz*( qx*qx - qy*qy - qz*qz - q0*q0)...
         + 2*(qx*qy*qz*qzd - qx*qy*q0*q0d - qz*q0*qx*qxd + qz*q0*qy*qyd))/...
      (qx*qx*(qx*qx + 2*(qy*qy - qz*qz + q0*q0))...
       + qy*qy*(qy*qy + 2*(qz*qz - q0*q0))...
       + qz*qz*(qz*qz + 2*q0*q0)...
       + q0*q0*q0*q0 + 8*qy*qz*qx*q0);
%
%  phi equation.
%
xd(7)=prad + sin(the)*xd(9);
%
% xd(7)=-2*(qyd*qz*( qx*qx - qy*qy - qz*qz - q0*q0)...
%           + qzd*qy*( qx*qx + qy*qy + qz*qz - q0*q0)...
%           + qxd*q0*(-qx*qx + qy*qy - qz*qz - q0*q0)...
%           + q0d*qx*( qx*qx + qy*qy - qz*qz + q0*q0)...
%           + 2*(-qy*qz*qx*qxd + qy*qz*q0*q0d - qx*q0*qy*qyd + qx*q0*qz*qzd))/...
%           (qx*qx*(qx*qx + 2*(qy*qy - qz*qz + q0*q0))...
%            + qy*qy*(qy*qy + 2*(qz*qz - q0*q0))...
%            + qz*qz*(qz*qz + 2*q0*q0)...
%            + q0*q0*q0*q0...
%            + 8*qy*qz*qx*q0);
%
%  the equation.
%
xd(8)=qrad*cos(phi)-rrad*sin(phi);
%
% xd(8)=-2*(qz*qxd + qx*qzd - q0*qyd - qy*q0d)/...
%       sqrt(1 - 4*qx*qx*qz*qz + 8*qy*qz*qx*q0 - 4*qy*qy*q0*q0);
%
%  Navigation equations.
%
%  The third row of the bte transformation matrix
%  is multiplied by -1, to give altitude derivative, 
%  rather than z position derivative. 
%
bte(3,:)=-bte(3,:);
xd(10:12)=bte*[ub,vb,wb]';
%
%  Power level equation.
%
cpow=eval([c.ac,'_tgear(thtl);']);
xd(13)=eval([c.ac,'_pdot(pow,cpow);']);
%
%  Angular acceleration.
%
accel(4)=xd(4);
accel(5)=xd(5);
accel(6)=xd(6);
return

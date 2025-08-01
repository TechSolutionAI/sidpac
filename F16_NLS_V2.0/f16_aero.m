function [CX,CY,CZ,C1,Cm,Cn,CD,CL] = f16_aero(vt,alpha,beta,p,q,r,mach,u,c)
%
%  F16_AERO  Computes non-dimensional aerodynamic coefficients for the F-16 aircraft.
%
%  Usage: [CX,CY,CZ,C1,Cm,Cn,CD,CL] = f16_aero(vt,alpha,beta,p,q,r,mach,u,c);
%
%  Description:
%
%    Computes non-dimensional aerodynamic force and moment coefficients 
%    for the F-16 aircraft, with option for aerodynamic increments. 
%
%  Input:
%    
%     vt  = airspeed, ft/s.
%   alpha = angle of attack, deg.
%    beta = sideslip angle, deg.
%       p = roll rate, rad/s.
%       q = pitch rate, rad/s.
%       r = yaw rate, rad/s.
%    mach = Mach number.
%       u = control vector:
%           u(1) = thtl = throttle position, fraction of full throttle.
%           u(2) = stab = stabilator deflection, deg.
%           u(3) = ail  = aileron deflection, deg.
%           u(4) = rdr  = rudder deflection, deg.
%       c = c.c(1) through c.c(9) = inertia constants.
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
%           c.lai   = aerodynamic increment flag (optional):
%                     = 0 to exclude aerodynamic increments (default)
%                     = 1 to include linear model errors and bias errors
%                     = 2 to include nonlinear model errors and bias errors
%
%  Output:
%
%    CX = body axis x force coefficient.
%    CY = body axis y force coefficient.
%    CZ = body axis z force coefficient.
%    C1 = rolling moment coefficient.
%    Cm = pitching moment coefficient.
%    Cn = yawing moment coefficient.
%    CD = drag force coefficient.
%    CL = lift force coefficient.
%

%
%    Calls:
%      int1.m
%      int2.m
%      f16_aero_inc.m
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%      05 Jun 1995 - Created and debugged, EAM.
%      02 Aug 2006 - Changed elevator to stabilator, EAM.
%      24 Nov 2006 - Modified for use with generic codes, EAM.
%      14 Feb 2013 - Modified to use SIDPAC interpolation routines, EAM.
%      02 Jul 2015 - Added alpha/beta limiting to avoid simulation 
%                    instability in stalls and spins, EAM.
%      29 Jul 2015 - Separated damping and CG position terms, EAM.
%      21 Sep 2017 - Added option for aerodynamic increments, EAM.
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
global CXO CZO CMO CLO CNO DDER
global DLDA DLDR DNDA DNDR
%
d2r=pi/180;
xcg=c.xcg;
xcgr=c.xcgr;
cbar=c.cbar;
c2v=cbar/(2*vt);
bspan=c.bspan;
b2v=bspan/(2*vt);
sa=sin(alpha*d2r);
ca=cos(alpha*d2r);
%
%  Limit alpha and beta to avoid simulation 
%  instability in stalls and spins.
%
alpha=max(-10,min(alpha,45));
beta=max(-30,min(beta,30));
%
%  Controls.
%
stab=u(2);
ail=u(3);
rdr=u(4);
dstab=stab/25.0;dail=ail/20.0;drdr=rdr/30.0;
%
%  Aerodynamic forces.
%
CXt=int2(alpha,stab,[-10:5:45]',[-24:12:24]',CXO);
CY=-0.02*beta+0.021*dail+0.086*drdr;
CZt=int1(alpha,[-10:5:45]',CZO);
CZ=CZt*(1.-(beta*d2r)^2)-0.19*dstab;
%
%  Aerodynamic moments.
%
C1t=int2(alpha,abs(beta),[-10:5:45]',[0:5:30]',CLO)*sign(beta);
dC1da=int2(alpha,beta,[-10:5:45]',[-30:10:30]',DLDA);
dC1dr=int2(alpha,beta,[-10:5:45]',[-30:10:30]',DLDR);
C1=C1t + dC1da*dail + dC1dr*drdr;
Cmt=int2(alpha,stab,[-10:5:45]',[-24:12:24]',CMO);
Cnt=int2(alpha,abs(beta),[-10:5:45]',[0:5:30]',CNO)*sign(beta);
dCnda=int2(alpha,beta,[-10:5:45]',[-30:10:30]',DNDA);
dCndr=int2(alpha,beta,[-10:5:45]',[-30:10:30]',DNDR);
Cn=Cnt + dCnda*dail + dCndr*drdr;
%
%  Add damping derivative contributions.  
%
d=int1(alpha,[-10:5:45]',DDER);
CX=CXt + c2v*q*d(1);
CY=CY + b2v*(d(3)*p + d(2)*r);
CZ=CZ + c2v*q*d(4);
C1=C1 + b2v*(d(6)*p + d(5)*r);
Cm=Cmt + c2v*q*d(7);
Cn=Cn + b2v*(d(9)*p + d(8)*r);
%
%  CG position terms. 
%
Cm=Cm + CZ*(xcgr-xcg);
Cn=Cn - CY*(xcgr-xcg)*cbar/bspan;
%
%  Add aerodynamic increments only 
%  when the lai field exists in c. 
%
if isfield(c,'lai')
  [dCX,dCY,dCZ,dC1,dCm,dCn,dCD,dCL]=f16_aero_inc(vt,alpha,beta,p,q,r,mach,u,c);
  CX=CX+dCX;
  CY=CY+dCY;
  CZ=CZ+dCZ;
  C1=C1+dC1;
  Cm=Cm+dCm;
  Cn=Cn+dCn;
end
%
%  Convert body-axis force coefficients to lift and drag.
%
CD=-CX*ca - CZ*sa;
CL=-CZ*ca + CX*sa;
%
%  Add flight increments for CD and CL.
%
if isfield(c,'lai')
  if c.lai > 0
    CD=CD+dCD;
    CL=CL+dCL;
    CX=-CD*ca+CL*sa;
    CZ=-CL*ca-CD*sa;
  end
end
return

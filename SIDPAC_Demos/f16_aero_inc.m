function [dCX,dCY,dCZ,dC1,dCm,dCn,dCD,dCL] = f16_aero_inc(vt,alpha,beta,p,q,r,mach,u,c)
%
%  F16_AERO_INC  Computes increments in the non-dimensional aerodynamic coefficients for the F-16 aircraft.
%
%  Usage: [dCX,dCY,dCZ,dC1,dCm,dCn,dCD,dCL] = f16_aero_inc(vt,alpha,beta,p,q,r,mach,u,c);
%
%  Description:
%
%    Computes increments in the non-dimensional 
%    aerodynamic force and moment coefficients for the F-16 aircraft.
%
%
%  Input:
%    
%      vt = airspeed, ft/s.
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
%           c.lai   = aerodynamic increment flag (optional):
%                     = 0 to exclude aerodynamic increments (default)
%                     = 1 to include linear model errors and bias errors
%                     = 2 to include nonlinear model errors and bias errors
%
%  Output:
%
%    dCX = flight change for body axis x force coefficient.
%    dCY = flight change for body axis y force coefficient.
%    dCZ = flight change for body axis z force coefficient.
%    dC1 = flight change for rolling moment coefficient.
%    dCm = flight change for pitching moment coefficient.
%    dCn = flight change for yawing moment coefficient.
%    dCD = flight change for drag force coefficient.
%    dCL = flight change for lift force coefficient.
%

%
%    Calls:
%      None
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%     21 Feb 2010 - Created and debugged, EAM.
%     11 Apr 2010 - Separated static and dynamic model terms, EAM.
%     26 Dec 2017 - Corrected bias implementation, EAM.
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
d2r=pi/180;
cbar=c.cbar;
c2v=cbar/(2*vt);
bspan=c.bspan;
b2v=bspan/(2*vt);
sa=sin(alpha*d2r);
ca=cos(alpha*d2r);
%
%  Controls.
%
stab=u(2);
ail=u(3);
rdr=u(4);
%
%  Bias errors. 
%
%  Aerodynamic forces.
%
CXb=0;
CYb=0;
CZb=0.05;
%
CDb=0;
CLb=0;
%
%  Aerodynamic moments.
%
C1b=0;
Cmb=0.01;
Cnb=0;
%
%  If this is the initial trim calculation (c.x0 does not exist), 
%  or c.lai does not exist, then use only the bias errors. 
%
if ~isfield(c,'x0') || ~isfield(c,'lai')
%
%  Bias errors only. 
%
%  Aerodynamic forces.
%
  dCX=CXb;
  dCY=CYb;
  dCZ=CZb;
%
  dCD=CDb;
  dCL=CLb;
%
%  Aerodynamic moments.
%
  dC1=C1b;
  dCm=Cmb;
  dCn=Cnb;
else
%
%  Linear model errors and bias errors. 
%
  if c.lai==1
%
%  Aerodynamic forces.
%
    dCX=CXb;
    dCY=CYb;
    dCZ=CZb - 0.7*(alpha*d2r-c.x0(3));
%
    dCD=CDb;
    dCL=CLb;
%
%  Aerodynamic moments.
%
    dC1=C1b;
    dCm=Cmb - 0.1*(alpha*d2r-c.x0(3)) + 0.2*(stab-c.u0(2))*d2r;
    dCn=Cnb;
%
%  Nonlinear model errors and bias errors. 
%
  elseif c.lai==2
%
%  Aerodynamic forces.
%
    dCX=CXb;
    dCY=CYb;
    dCZ=CZb - 0.4*(alpha*d2r-c.x0(3)) + 30*(alpha*d2r-c.x0(3))*(alpha*d2r-c.x0(3));
%
    dCD=CDb;
    dCL=CLb;
%
%  Aerodynamic moments.
%
    dC1=C1b;
    dCm=Cmb - 15*(alpha*d2r-c.x0(3))*(stab-c.u0(2))*d2r + 180*q*c2v*(stab-c.u0(2))*d2r;
    dCn=Cnb;
  else
%
%  Bias errors only. 
%
%  Aerodynamic forces.
%
    dCX=CXb;
    dCY=CYb;
    dCZ=CZb;
%
    dCD=CDb;
    dCL=CLb;
%
%  Aerodynamic moments.
%
    dC1=C1b;
    dCm=Cmb;
    dCn=Cnb;
  end
end
return

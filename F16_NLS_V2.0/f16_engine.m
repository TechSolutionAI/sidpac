function [thrust,Fx,Fy,Fz,Mx,My,Mz] = f16_engine(pow,alt,mach)
%
%  F16_ENGINE  Computes engine thrust forces and moments for the F-16 aircraft.  
%
%  Usage: [thrust,Fx,Fy,Fz,Mx,My,Mz] = f16_engine(pow,alt,mach);
%
%  Description:
%
%    Computes engine thrust forces and moments 
%    for the F-16 aircraft.
%
%  Input:
%    
%      pow = engine power level, percent.
%      alt = altitude, ft.
%     mach = Mach number.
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
%

%
%    Calls:
%      int2.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      17 Jun 1995 - Created and debugged, EAM.
%      17 Jul 2001 - Added Mach and altitude index limits, EAM.
%      05 Dec 2006 - Added thrust force and moment component outputs, EAM.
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
global IDP MLP MXP
%
%  Limits for table look-ups.  
%
pow=max([0,min([pow,100])]);
alt=max([0,min([alt,50000])]);
mach=max([0,min([mach,1])]);
%
%  Mil power interpolation.
%
mvec=[0.0:0.2:1.0]';
altvec=[0:10000:50000]';
tmil=int2(alt,mach,altvec,mvec,MLP);
if pow < 50.0
  tidl=int2(alt,mach,altvec,mvec,IDP);
  thrust=tidl + (tmil-tidl)*pow*0.02;
else
  tmax=int2(alt,mach,altvec,mvec,MXP);
  thrust=tmil + (tmax-tmil)*(pow-50)*0.02;
end
%
%  Compute thrust components and moments due to thrust.
%
Fx=thrust;
Fy=0;
Fz=0;
Mx=0;
My=0;
Mz=0;
return

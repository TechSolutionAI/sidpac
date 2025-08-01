function [vt,qbar,rho,sos,temp] = airspeed(mach,alt)
%
%  AIRSPEED  Computes true airspeed using properties of the 1976 standard atmosphere.  
%
%  Usage: [vt,qbar,rho,sos,temp] = airspeed(mach,alt);
%
%  Description:
%
%    Computes airspeed and associated quantities 
%    using properties of the 1976 standard atmosphere.
%    This function is similar to atm.m, except that the 
%    mach number is input, rather than true airspeed.  
%
%  Input:
%    
%    mach = Mach number.
%     alt = altitude, ft.
%
%  Output:
%
%      vt = true airspeed, ft/s.
%    qbar = dynamic pressure, psf.
%     rho = air density, slugs/ft3.
%     sos = speed of sound, ft/s.
%    temp = air temperature, deg R.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      08 Jan 2007 - Created and debugged, EAM.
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
ro=0.002377;
mach=cvec(mach);
alt=cvec(alt);
npts=length(mach);
tfac=ones(npts,1) - alt*0.703e-5;
temp=390*ones(npts,1);
indx=find(alt < 35000);
if ~isempty(indx)
  temp(indx)=519.*tfac(indx);
end
rho=ro*(tfac.^4.14);
sos=sqrt(1.4*1716.3*temp);
vt=mach*sos;
qbar=0.5*rho.*vt.*vt;
return

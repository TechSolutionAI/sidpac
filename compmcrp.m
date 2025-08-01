function [C1rp,Cmrp,Cnrp] = compmcrp(fdata,rploc,lmean,lrfo)
%
%  COMPMCRP  Computes non-dimensional moment coefficients about a specified reference point.
%
%  Usage: [C1rp,Cmrp,Cnrp] = compmcrp(fdata,rploc,lmean,lrfo);
%
%  Description:
%
%    Computes non-dimensional aerodynamic moment 
%    coefficients about a specified reference point.    
%
%  Input:
%    
%    fdata = flight data array in standard configuration.
%    rploc = [X, Y, Z] position of the moment reference point, in.
%    lmean = flag to use mean center of gravity position:
%            = 1 to use mean CG 
%            = 0 to use time-varying CG (default)
%     lrfo = flag indicating the orientation of the reference frame 
%            used to specify the locations of the CG and the RP:
%            = 0 for  +X = aft,  +Y = right,  +Z = up  [FS BL WL] (default)
%            = 1 for  +X = fwd,  +Y = right,  +Z = down
%
%  Output:
%
%     C1rp = rolling moment coefficient about the RP
%     Cmrp = pitching moment coefficient about the RP
%     Cnrp = yawing moment coefficient about the RP
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      09 Feb 2006 - Created and debugged, EAM.
%      15 Nov 2007 - Updated inputs to be consistent with accel_cor.m, EAM.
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
[npts,n]=size(fdata);
if nargin < 3
  lmean=0;
end
if lmean==1
  xcg=mean(fdata(:,45))*ones(npts,1);
  ycg=mean(fdata(:,46))*ones(npts,1);
  zcg=mean(fdata(:,47))*ones(npts,1);
else
  xcg=fdata(:,45);
  ycg=fdata(:,46);
  zcg=fdata(:,47);
end
%
%  Moment arm from CG to RP, converted to feet. 
%
rx=(rploc(1)*ones(npts,1)-xcg)/12;
ry=(rploc(2)*ones(npts,1)-ycg)/12;
rz=(rploc(3)*ones(npts,1)-zcg)/12;
%
%  Use [FS BL WL] orientation by default.
%
if nargin < 4
  lrfo=0;
end
%
%  Convert to fwd/right/down if lrfo=0.
%
r=[rx,ry,rz];
if lrfo == 0
  r=r*diag([-1 1 -1]);
end
%
%  Force and moment coefficients about the CG.
%
fc=fdata(:,[61:63]);
mc=fdata(:,[64:66]);
%
%  Compute moment coefficients about the RP.
%
invb=1/fdata(1,78);
invc=1/fdata(1,79);
mcrp=mc - cross(r,fc,2) * diag([invb,invc,invb]);
C1rp=mcrp(:,1);
Cmrp=mcrp(:,2);
Cnrp=mcrp(:,3);
return
